import 'dart:async';

import 'package:flutter_tts/flutter_tts.dart';

abstract interface class TextToSpeechService {
  Future<bool> speak(String text, {required String language});

  Future<void> stop();
}

class TextToSpeechServiceImpl implements TextToSpeechService {
  TextToSpeechServiceImpl({FlutterTts? flutterTts})
    : _tts = flutterTts ?? FlutterTts();

  static const int _maxChunkChars = 3500;

  final FlutterTts _tts;

  int _generation = 0;

  @override
  Future<bool> speak(String text, {required String language}) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return false;

    final generation = ++_generation;

    final available = await _isAvailable(language);
    if (!available || generation != _generation) return false;

    await _tts.stop();
    await _tts.awaitSpeakCompletion(true);
    await _tts.setLanguage(language);

    for (final chunk in _chunks(trimmed)) {
      if (generation != _generation) break;
      await _tts.speak(chunk);
    }
    return true;
  }

  @override
  Future<void> stop() async {
    _generation++;
    await _tts.stop();
  }

  Future<bool> _isAvailable(String language) async {
    try {
      return (await _tts.isLanguageAvailable(language)) == true;
    } catch (_) {
      return true;
    }
  }

  List<String> _chunks(String text) {
    if (text.length <= _maxChunkChars) return [text];

    final chunks = <String>[];
    final current = StringBuffer();

    for (final line in text.split('\n')) {
      if (current.isNotEmpty &&
          current.length + line.length + 1 > _maxChunkChars) {
        chunks.add(current.toString());
        current.clear();
      }
      if (line.length > _maxChunkChars) {
        for (var i = 0; i < line.length; i += _maxChunkChars) {
          final end = i + _maxChunkChars;
          chunks.add(line.substring(i, end > line.length ? line.length : end));
        }
        continue;
      }
      if (current.isNotEmpty) current.write('\n');
      current.write(line);
    }

    if (current.isNotEmpty) chunks.add(current.toString());
    return chunks;
  }
}
