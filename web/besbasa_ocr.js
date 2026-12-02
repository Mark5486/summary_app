(function () {
  var ANALYSIS_WIDTH = 640;
  var BLOCK = 8;
  var TARGET_PITCH = 50;
  var MAX_SCALE = 4;
  var MAX_OUTPUT_WIDTH = 2000;
  var MAX_OUTPUT_PIXELS = 2200000;
  var MAX_SOURCE_SIDE = 2400;
  var BUDGET_MS = 35000;
  var INIT_TIMEOUT_MS = 60000;
  var MIN_OUTPUT_WIDTH = 1200;
  var ACCEPT_CONFIDENCE = 85;
  var RETRY_CONFIDENCE = 60;
  var DARK_LEVEL = 110;
  var workerPromise = null;
  var currentPsm = null;

  function loadImage(dataUrl) {
    return new Promise(function (resolve, reject) {
      var image = new Image();
      image.onload = function () { resolve(image); };
      image.onerror = function () { reject(new Error('image decode failed')); };
      image.src = dataUrl;
    });
  }

  function makeCanvas(width, height) {
    var canvas = document.createElement('canvas');
    canvas.width = Math.max(1, Math.round(width));
    canvas.height = Math.max(1, Math.round(height));
    return canvas;
  }

  function grayCanvas(image, sx, sy, sw, sh, width, height, mirror, invert) {
    var canvas = makeCanvas(width, height);
    var context = canvas.getContext('2d', { willReadFrequently: true });
    context.imageSmoothingEnabled = true;
    context.imageSmoothingQuality = 'high';
    context.filter = invert ? 'grayscale(1) invert(1)' : 'grayscale(1)';
    if (mirror) {
      context.translate(canvas.width, 0);
      context.scale(-1, 1);
    }
    context.drawImage(image, sx, sy, sw, sh, 0, 0, canvas.width, canvas.height);
    context.setTransform(1, 0, 0, 1, 0, 0);
    context.filter = 'none';
    return canvas;
  }

  function findTextRegion(image) {
    var scale = Math.min(1, ANALYSIS_WIDTH / image.width);
    var width = Math.round(image.width * scale);
    var height = Math.round(image.height * scale);
    var canvas = grayCanvas(image, 0, 0, image.width, image.height, width, height, false);
    var data = canvas.getContext('2d').getImageData(0, 0, width, height).data;
    var cols = Math.floor(width / BLOCK);
    var rows = Math.floor(height / BLOCK);
    if (cols < 4 || rows < 4) return null;
    var range = new Float32Array(cols * rows);
    var peak = 0;
    for (var by = 0; by < rows; by++) {
      for (var bx = 0; bx < cols; bx++) {
        var lo = 255;
        var hi = 0;
        for (var y = 0; y < BLOCK; y++) {
          for (var x = 0; x < BLOCK; x++) {
            var v = data[((by * BLOCK + y) * width + bx * BLOCK + x) * 4];
            if (v < lo) lo = v;
            if (v > hi) hi = v;
          }
        }
        var r = hi - lo;
        range[by * cols + bx] = r;
        if (r > peak) peak = r;
      }
    }
    var sorted = Array.prototype.slice.call(range).sort(function (a, b) { return a - b; });
    var p98 = sorted[Math.floor(sorted.length * 0.98)];
    var threshold = Math.max(50, p98 * 0.45);
    var on = new Uint8Array(cols * rows);
    var count = 0;
    for (var i = 0; i < on.length; i++) {
      if (range[i] >= threshold) { on[i] = 1; count++; }
    }
    if (count < 6) return null;
    var grown = new Uint8Array(on.length);
    for (var gy = 0; gy < rows; gy++) {
      for (var gx = 0; gx < cols; gx++) {
        if (!on[gy * cols + gx]) continue;
        for (var dy = -2; dy <= 2; dy++) {
          for (var dx = -2; dx <= 2; dx++) {
            var ny = gy + dy;
            var nx = gx + dx;
            if (ny >= 0 && ny < rows && nx >= 0 && nx < cols) grown[ny * cols + nx] = 1;
          }
        }
      }
    }
    var label = new Int32Array(on.length);
    var best = null;
    var next = 0;
    for (var s = 0; s < grown.length; s++) {
      if (!grown[s] || label[s]) continue;
      next++;
      var stack = [s];
      label[s] = next;
      var weight = 0;
      var x0 = cols, y0 = rows, x1 = -1, y1 = -1;
      while (stack.length) {
        var cell = stack.pop();
        var cy = Math.floor(cell / cols);
        var cx = cell % cols;
        if (on[cell]) {
          weight++;
          if (cx < x0) x0 = cx;
          if (cx > x1) x1 = cx;
          if (cy < y0) y0 = cy;
          if (cy > y1) y1 = cy;
        }
        var around = [[1, 0], [-1, 0], [0, 1], [0, -1]];
        for (var k = 0; k < 4; k++) {
          var qx = cx + around[k][0];
          var qy = cy + around[k][1];
          if (qx < 0 || qy < 0 || qx >= cols || qy >= rows) continue;
          var q = qy * cols + qx;
          if (grown[q] && !label[q]) { label[q] = next; stack.push(q); }
        }
      }
      if (!best || weight > best.weight) best = { weight: weight, x0: x0, y0: y0, x1: x1, y1: y1 };
    }
    if (!best) return null;
    var margin = 2;
    var left = Math.max(0, best.x0 - margin) * BLOCK / scale;
    var top = Math.max(0, best.y0 - margin) * BLOCK / scale;
    var right = Math.min(cols, best.x1 + 1 + margin) * BLOCK / scale;
    var bottom = Math.min(rows, best.y1 + 1 + margin) * BLOCK / scale;
    var w = Math.min(image.width, right) - left;
    var h = Math.min(image.height, bottom) - top;
    if (w < image.width * 0.12 || h < image.height * 0.06) return null;
    return { x: left, y: top, w: w, h: h };
  }

  function meanLevel(canvas) {
    var data = canvas.getContext('2d').getImageData(0, 0, canvas.width, canvas.height).data;
    var total = 0;
    var step = 4 * 7;
    var count = 0;
    for (var i = 0; i < data.length; i += step) { total += data[i]; count++; }
    return total / count;
  }

  function estimatePitch(canvas) {
    var width = canvas.width;
    var height = canvas.height;
    var data = canvas.getContext('2d').getImageData(0, 0, width, height).data;
    var profile = new Float64Array(height);
    var mean = 0;
    for (var y = 0; y < height; y++) {
      var lo = 255;
      var hi = 0;
      for (var x = 0; x < width; x += 2) {
        var v = data[(y * width + x) * 4];
        if (v < lo) lo = v;
        if (v > hi) hi = v;
      }
      var dark = 0;
      var cut = (lo + hi) / 2;
      for (var x2 = 0; x2 < width; x2 += 2) {
        if (data[(y * width + x2) * 4] < cut && hi - lo > 40) dark++;
      }
      profile[y] = dark;
      mean += dark;
    }
    mean /= height;
    for (var i = 0; i < height; i++) profile[i] -= mean;
    var maxLag = Math.floor(height / 2);
    var bestLag = 0;
    var bestScore = 0;
    var zero = 0;
    for (var j = 0; j < height; j++) zero += profile[j] * profile[j];
    if (zero <= 0) return 0;
    for (var lag = 6; lag <= maxLag; lag++) {
      var sum = 0;
      for (var t = 0; t + lag < height; t++) sum += profile[t] * profile[t + lag];
      var score = sum / zero;
      if (score > bestScore) { bestScore = score; bestLag = lag; }
    }
    return bestScore > 0.15 ? bestLag : 0;
  }

  function binarize(context, width, height, ratio, radiusDivisor) {
    var frame = context.getImageData(0, 0, width, height);
    var data = frame.data;
    var stride = width + 1;
    var sums = new Float64Array(stride * (height + 1));
    for (var y = 0; y < height; y++) {
      var row = 0;
      for (var x = 0; x < width; x++) {
        row += data[(y * width + x) * 4];
        sums[(y + 1) * stride + x + 1] = sums[y * stride + x + 1] + row;
      }
    }
    var radius = Math.max(8, Math.round(width / radiusDivisor));
    for (var j = 0; j < height; j++) {
      var y0 = Math.max(0, j - radius);
      var y1 = Math.min(height, j + radius + 1);
      for (var i = 0; i < width; i++) {
        var x0 = Math.max(0, i - radius);
        var x1 = Math.min(width, i + radius + 1);
        var total = sums[y1 * stride + x1] - sums[y0 * stride + x1] -
          sums[y1 * stride + x0] + sums[y0 * stride + x0];
        var mean = total / ((x1 - x0) * (y1 - y0));
        var k = (j * width + i) * 4;
        var value = data[k] < mean * ratio ? 0 : 255;
        data[k] = value;
        data[k + 1] = value;
        data[k + 2] = value;
      }
    }
    context.putImageData(frame, 0, 0);
  }

  function flatten(context, width, height, radiusDivisor) {
    var frame = context.getImageData(0, 0, width, height);
    var data = frame.data;
    var stride = width + 1;
    var sums = new Float64Array(stride * (height + 1));
    for (var y = 0; y < height; y++) {
      var row = 0;
      for (var x = 0; x < width; x++) {
        row += data[(y * width + x) * 4];
        sums[(y + 1) * stride + x + 1] = sums[y * stride + x + 1] + row;
      }
    }
    var radius = Math.max(8, Math.round(width / radiusDivisor));
    for (var j = 0; j < height; j++) {
      var y0 = Math.max(0, j - radius);
      var y1 = Math.min(height, j + radius + 1);
      for (var i = 0; i < width; i++) {
        var x0 = Math.max(0, i - radius);
        var x1 = Math.min(width, i + radius + 1);
        var total = sums[y1 * stride + x1] - sums[y0 * stride + x1] -
          sums[y1 * stride + x0] + sums[y0 * stride + x0];
        var mean = total / ((x1 - x0) * (y1 - y0));
        var k = (j * width + i) * 4;
        var value = Math.max(0, Math.min(255, (data[k] / Math.max(mean, 1)) * 235));
        data[k] = value;
        data[k + 1] = value;
        data[k + 2] = value;
      }
    }
    context.putImageData(frame, 0, 0);
  }

  function prepare(image, region, mirror, mode) {
    var native = grayCanvas(image, region.x, region.y, region.w, region.h,
      region.w, region.h, mirror, false);
    var invert = meanLevel(native) < DARK_LEVEL;
    if (invert) {
      native = grayCanvas(image, region.x, region.y, region.w, region.h,
        region.w, region.h, mirror, true);
    }
    var pitch = estimatePitch(native);
    var scale = pitch > 0 ? TARGET_PITCH / pitch : MIN_OUTPUT_WIDTH / region.w;
    scale = Math.max(1, Math.min(MAX_SCALE, scale));
    if (region.w * scale > MAX_OUTPUT_WIDTH) scale = MAX_OUTPUT_WIDTH / region.w;
    var pixelScale = Math.sqrt(MAX_OUTPUT_PIXELS / (region.w * region.h));
    if (scale > pixelScale) scale = pixelScale;
    if (region.w * scale < MIN_OUTPUT_WIDTH && pitch === 0) scale = MIN_OUTPUT_WIDTH / region.w;
    var pad = Math.round(30 * Math.max(1, Math.min(scale, 2)));
    var out = grayCanvas(image, region.x, region.y, region.w, region.h,
      region.w * scale, region.h * scale, mirror, invert);
    var padded = makeCanvas(out.width + pad * 2, out.height + pad * 2);
    var context = padded.getContext('2d', { willReadFrequently: true });
    context.fillStyle = '#fff';
    context.fillRect(0, 0, padded.width, padded.height);
    context.drawImage(out, pad, pad);
    if (mode === 'bin') binarize(context, padded.width, padded.height, 0.9, 16);
    else if (mode === 'flat') flatten(context, padded.width, padded.height, 16);
    return { canvas: padded, scale: scale, pitch: pitch };
  }

  function withTimeout(promise, ms, message) {
    return new Promise(function (resolve, reject) {
      var timer = setTimeout(function () { reject(new Error(message)); }, ms);
      promise.then(function (value) { clearTimeout(timer); resolve(value); },
        function (error) { clearTimeout(timer); reject(error); });
    });
  }

  function dropWorker() {
    var pending = workerPromise;
    workerPromise = null;
    currentPsm = null;
    if (pending) {
      pending.then(function (worker) { return worker.terminate(); }).catch(function () {});
    }
  }

  function getWorker(options) {
    if (!workerPromise) {
      var created = Tesseract.createWorker(options.languages, 1, {
        workerPath: options.workerPath,
        corePath: options.corePath,
        langPath: options.langPath,
        gzip: false
      });
      workerPromise = created;
      created.catch(function () {
        if (workerPromise === created) workerPromise = null;
      });
    }
    return withTimeout(workerPromise, INIT_TIMEOUT_MS, 'ocr init timeout').catch(function (error) {
      dropWorker();
      throw error;
    });
  }

  function warmup(options) {
    return getWorker(options).then(function () { return true; });
  }

  async function run(worker, canvas, psm, remaining) {
    if (currentPsm !== psm) {
      await worker.setParameters({ tessedit_pageseg_mode: psm });
      currentPsm = psm;
    }
    var result;
    try {
      result = await withTimeout(worker.recognize(canvas), remaining, 'ocr timeout');
    } catch (error) {
      dropWorker();
      throw error;
    }
    return result.data;
  }

  var VARIANTS = [
    { mode: 'flat', psm: '6' },
    { mode: 'bin', psm: '3' },
    { mode: 'bin', psm: '6' }
  ];

  async function bestOf(worker, image, region, mirror, options, state) {
    var list = options.mode ? [{ mode: options.mode, psm: options.psm || '3' }] : VARIANTS;
    for (var i = 0; i < list.length; i++) {
      var left = state.deadline - Date.now();
      if (state.best && left < state.longest * 1.3) break;
      if (left < 1500) break;
      var started = Date.now();
      var data;
      try {
        data = await run(worker, prepare(image, region, mirror, list[i].mode).canvas, list[i].psm, left);
      } catch (error) {
        if (state.best) { state.partial = true; break; }
        throw error;
      }
      state.longest = Math.max(state.longest, Date.now() - started);
      if (!state.best || data.confidence > state.best.confidence) state.best = data;
      if (state.best.confidence >= ACCEPT_CONFIDENCE) break;
    }
  }

  async function shrink(dataUrl) {
    var image = await loadImage(dataUrl);
    var longest = Math.max(image.width, image.height);
    if (longest <= MAX_SOURCE_SIDE) return image;
    var k = MAX_SOURCE_SIDE / longest;
    var canvas = makeCanvas(image.width * k, image.height * k);
    canvas.getContext('2d').drawImage(image, 0, 0, canvas.width, canvas.height);
    return canvas;
  }

  async function recognize(dataUrl, options) {
    var worker = await getWorker(options);
    var state = { best: null, longest: 0, partial: false, deadline: Date.now() + BUDGET_MS };
    var image = await shrink(dataUrl);
    var region = findTextRegion(image) || { x: 0, y: 0, w: image.width, h: image.height };
    await bestOf(worker, image, region, options.mirror, options, state);
    if (state.best && state.best.confidence < RETRY_CONFIDENCE && !state.partial) {
      var first = state.best;
      state.best = null;
      try {
        await bestOf(await getWorker(options), image, region, !options.mirror, options, state);
      } catch (error) {
        state.best = null;
      }
      if (!state.best || first.confidence >= state.best.confidence) state.best = first;
    }
    if (!state.best) throw new Error('ocr timeout');
    return { text: state.best.text, confidence: state.best.confidence, region: region, partial: state.partial };
  }

  function autoWarm() {
    var base = document.baseURI;
    var url = function (path) { return new URL(path, base).toString(); };
    warmup({
      workerPath: url('tesseract/worker.min.js'),
      corePath: url('tesseract/core/'),
      langPath: url('assets/assets/tessdata'),
      languages: 'ara+eng'
    }).catch(function () {});
  }

  window.addEventListener('load', function () { setTimeout(autoWarm, 1500); });

  window.besbasaOcr = { recognize: recognize, warmup: warmup, findTextRegion: findTextRegion, loadImage: loadImage, prepare: prepare };
})();
