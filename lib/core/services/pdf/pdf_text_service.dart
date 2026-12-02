import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:pdfrx/pdfrx.dart'
    show PdfDocument, PdfImage, pdfrxFlutterInitialize;

import '../../errors/exceptions.dart';
import '../../utils/text_safety.dart';
import 'pdf_text_cleaning.dart';

class PdfExtractResult {
  final String text;
  final int pageCount;

  final int pagesRead;
  final bool pageLimitReached;
  final bool charLimitReached;

  const PdfExtractResult({
    required this.text,
    required this.pageCount,
    required this.pagesRead,
    required this.pageLimitReached,
    required this.charLimitReached,
  });
}

class PdfTextService {
  PdfTextService._();

  static const int maxPages = 50;
  static const int maxChars = 200000;
  static const int maxFileSizeBytes = 20 * 1024 * 1024;

  static const int ocrMaxPages = 10;

  static const double ocrRenderScale = 2.0;

  static const double ocrMaxRenderSide = 2048;

  static bool _initialized = false;

  static Future<void> ensureInitialized() async {
    if (_initialized) return;
    await pdfrxFlutterInitialize();
    _initialized = true;
  }

  static Future<PdfExtractResult> extract(
    Uint8List bytes, {
    void Function(int done, int total)? onProgress,
  }) async {
    await ensureInitialized();
    final doc = await PdfDocument.openData(bytes, sourceName: 'document.pdf');
    try {
      final pageCount = doc.pages.length;
      final total = math.min(pageCount, maxPages);
      final buffer = StringBuffer();

      var pagesRead = 0;
      for (var i = 0; i < total; i++) {
        final raw = await doc.pages[i].loadText();
        if (raw != null && raw.fullText.isNotEmpty) {
          buffer.writeln(raw.fullText);
        }
        pagesRead++;
        onProgress?.call(i + 1, total);

        await Future<void>.delayed(Duration.zero);
        if (buffer.length >= maxChars) break;
      }

      final cleaned = PdfTextCleaner.clean(buffer.toString());
      final charLimitReached = cleaned.length > maxChars;

      return PdfExtractResult(
        text: charLimitReached
            ? TextSafety.truncate(cleaned, maxChars, ellipsis: '')
            : cleaned,
        pageCount: pageCount,
        pagesRead: pagesRead,
        pageLimitReached: pageCount > maxPages,
        charLimitReached: charLimitReached,
      );
    } on BesbasaException {
      rethrow;
    } catch (e) {
      throw PdfOpenException(e.toString());
    } finally {
      await doc.dispose();
    }
  }

  static Future<void> renderEachPageToPng(
    Uint8List bytes, {
    required Future<void> Function(Uint8List png, int index, int total) onPage,
    int maxPages = ocrMaxPages,
    double scale = ocrRenderScale,
  }) async {
    await ensureInitialized();
    final doc = await PdfDocument.openData(bytes, sourceName: 'document.pdf');
    try {
      final total = math.min(doc.pages.length, maxPages);
      for (var i = 0; i < total; i++) {
        final page = doc.pages[i];
        final longestSide = math.max(page.width, page.height);
        if (longestSide <= 0) continue;
        final effectiveScale = longestSide * scale > ocrMaxRenderSide
            ? ocrMaxRenderSide / longestSide
            : scale;

        final Uint8List? png;
        try {
          final image = await page.render(
            fullWidth: (page.width * effectiveScale).round().toDouble(),
            fullHeight: (page.height * effectiveScale).round().toDouble(),
          );
          if (image == null) {
            png = null;
          } else {
            try {
              png = await _encodePng(image);
            } finally {
              image.dispose();
            }
          }
        } catch (e) {
          throw PdfOpenException(e.toString());
        }

        if (png != null) {
          await onPage(png, i, total);
        }
        await Future<void>.delayed(Duration.zero);
      }
    } finally {
      await doc.dispose();
    }
  }

  static Future<Uint8List?> _encodePng(PdfImage image) async {
    final rgba = kIsWeb ? image.pixels : _bgraToRgba(image.pixels);
    final buffer = await ui.ImmutableBuffer.fromUint8List(rgba);
    final descriptor = ui.ImageDescriptor.raw(
      buffer,
      width: image.width,
      height: image.height,
      pixelFormat: ui.PixelFormat.rgba8888,
    );
    try {
      final codec = await descriptor.instantiateCodec();
      try {
        final frame = await codec.getNextFrame();
        try {
          final data = await frame.image.toByteData(
            format: ui.ImageByteFormat.png,
          );
          return data?.buffer.asUint8List();
        } finally {
          frame.image.dispose();
        }
      } finally {
        codec.dispose();
      }
    } finally {
      descriptor.dispose();
      buffer.dispose();
    }
  }

  static Uint8List _bgraToRgba(Uint8List bgra) {
    final rgba = Uint8List(bgra.length);
    for (var i = 0; i + 3 < bgra.length; i += 4) {
      rgba[i] = bgra[i + 2];
      rgba[i + 1] = bgra[i + 1];
      rgba[i + 2] = bgra[i];
      rgba[i + 3] = bgra[i + 3];
    }
    return rgba;
  }
}
