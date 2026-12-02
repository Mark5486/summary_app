import 'dart:async';
import 'dart:io';

import 'package:camera/camera.dart' as camera;
import 'package:flutter/foundation.dart';
import 'package:flutter_tesseract_ocr/flutter_tesseract_ocr.dart';

import '../../errors/exceptions.dart';
import 'ocr_image_preprocessor.dart';
import 'text_recognition_service.dart';

Uint8List _preprocessInIsolate(Uint8List bytes) =>
    const OcrImagePreprocessor().preprocess(bytes);

class TextRecognitionServiceImpl implements TextRecognitionService {
  static const String _languages = 'ara+eng';

  static const Duration _recognitionTimeout = Duration(seconds: 60);

  @override
  Future<String> recognizeText(
    camera.XFile image, {
    bool mirrored = false,
  }) async {
    File? tempFile;

    try {
      final path = await _prepare(image, (file) => tempFile = file);

      const args = <String, String>{
        'psm': '6',
        'preserve_interword_spaces': '1',
      };

      final raw = await FlutterTesseractOcr.extractText(
        path,
        language: _languages,
        args: args,
      ).timeout(_recognitionTimeout);

      final text = raw.trim();
      if (text.isEmpty) {
        throw const NoTextFoundException();
      }

      return text;
    } on NoTextFoundException {
      rethrow;
    } on TimeoutException {
      throw const RecognitionException('timeout');
    } catch (_) {
      throw const RecognitionException();
    } finally {
      await _deleteTemp(tempFile);
    }
  }

  Future<String> _prepare(
    camera.XFile image,
    void Function(File file) track,
  ) async {
    try {
      final bytes = await image.readAsBytes();
      final processed = await compute(_preprocessInIsolate, bytes);

      if (identical(processed, bytes)) return image.path;

      final temp = File('${image.path}.ocr.png');
      await temp.writeAsBytes(processed, flush: true);
      track(temp);

      return temp.path;
    } catch (_) {
      return image.path;
    }
  }

  Future<void> _deleteTemp(File? file) async {
    if (file == null) return;

    try {
      if (await file.exists()) await file.delete();
    } catch (_) {}
  }
}
