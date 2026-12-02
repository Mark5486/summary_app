import 'dart:typed_data';

import 'package:image/image.dart' as img;

class OcrImagePreprocessor {
  const OcrImagePreprocessor();

  static const int minWidth = 1500;

  static const int maxSide = 2800;

  static const num contrastBoost = 140;

  Uint8List preprocess(Uint8List imageBytes) {
    final decoded = img.decodeImage(imageBytes);

    if (decoded == null) return imageBytes;

    var processed = img.bakeOrientation(decoded);

    final longest = processed.width > processed.height
        ? processed.width
        : processed.height;

    if (longest > maxSide) {
      processed = processed.width >= processed.height
          ? img.copyResize(processed, width: maxSide)
          : img.copyResize(processed, height: maxSide);
    } else if (processed.width < minWidth) {
      processed = img.copyResize(processed, width: minWidth);
    }

    processed = img.grayscale(processed);
    processed = img.contrast(processed, contrast: contrastBoost);

    return Uint8List.fromList(img.encodePng(processed));
  }
}
