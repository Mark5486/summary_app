import 'dart:async';
import 'dart:convert';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:camera/camera.dart' as camera;

import '../../errors/exceptions.dart';
import 'text_recognition_service.dart';

@JS('besbasaOcr.recognize')
external JSPromise<JSAny> _recognize(JSString dataUrl, JSObject options);

class TextRecognitionServiceImpl implements TextRecognitionService {
  static const String _languages = 'ara+eng';

  static const String _workerPath = 'tesseract/worker.min.js';

  static const String _corePath = 'tesseract/core/';

  static const String _langPath = 'assets/assets/tessdata';

  static const Duration _recognitionTimeout = Duration(seconds: 110);

  @override
  Future<String> recognizeText(
    camera.XFile image, {
    bool mirrored = false,
  }) async {
    try {
      final bytes = await image.readAsBytes();

      final dataUrl = 'data:${_mimeType(bytes)};base64,${base64Encode(bytes)}';

      final result = await _recognize(
        dataUrl.toJS,
        _options(mirrored: mirrored),
      ).toDart.timeout(_recognitionTimeout);

      final text = (result as JSObject)
          .getProperty<JSString>('text'.toJS)
          .toDart
          .trim();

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
    }
  }

  JSObject _options({required bool mirrored}) {
    return JSObject()
      ..setProperty('workerPath'.toJS, _absolute(_workerPath).toJS)
      ..setProperty('corePath'.toJS, _absolute(_corePath).toJS)
      ..setProperty('langPath'.toJS, _absolute(_langPath).toJS)
      ..setProperty('languages'.toJS, _languages.toJS)
      ..setProperty('mirror'.toJS, mirrored.toJS);
  }

  String _absolute(String path) {
    final document = globalContext.getProperty<JSObject>('document'.toJS);
    final baseUri = document.getProperty<JSString>('baseURI'.toJS).toDart;

    return Uri.parse(baseUri).resolve(path).toString();
  }

  String _mimeType(List<int> bytes) {
    final isPng = bytes.length > 4 && bytes[0] == 0x89 && bytes[1] == 0x50;

    return isPng ? 'image/png' : 'image/jpeg';
  }
}
