import 'dart:typed_data';

import 'package:besbasa/core/services/ocr/ocr_image_preprocessor.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

Uint8List _png(int width, int height) {
  final image = img.Image(width: width, height: height);
  for (var y = 0; y < height; y++) {
    for (var x = 0; x < width; x++) {
      image.setPixelRgb(x, y, (x * 7) % 256, (y * 5) % 256, 128);
    }
  }
  return Uint8List.fromList(img.encodePng(image));
}

void main() {
  const preprocessor = OcrImagePreprocessor();

  test('narrow images are upscaled to the minimum width', () {
    final out = img.decodePng(preprocessor.preprocess(_png(400, 200)))!;
    expect(out.width, OcrImagePreprocessor.minWidth);
  });

  test('wide images keep their width', () {
    final out = img.decodePng(preprocessor.preprocess(_png(2000, 1000)))!;
    expect(out.width, 2000);
  });

  test('huge photos are capped to the max side', () {
    final out = img.decodePng(preprocessor.preprocess(_png(3200, 1000)))!;
    expect(out.width, OcrImagePreprocessor.maxSide);
  });

  test('output is grayscale', () {
    final out = img.decodePng(preprocessor.preprocess(_png(600, 300)))!;
    for (var y = 0; y < out.height; y += 50) {
      for (var x = 0; x < out.width; x += 50) {
        final p = out.getPixel(x, y);
        expect(p.r, p.g);
        expect(p.g, p.b);
      }
    }
  });

  test('undecodable bytes are returned unchanged', () {
    final garbage = Uint8List.fromList([1, 2, 3, 4, 5]);
    expect(identical(preprocessor.preprocess(garbage), garbage), isTrue);
  });
}
