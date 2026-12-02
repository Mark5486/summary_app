import 'dart:math' as math;

import '../errors/exceptions.dart';
import '../utils/text_safety.dart';
import 'sentence_splitter.dart';
import 'stopwords.dart';

class SummaryResult {
  final List<String> points;

  final String explanation;

  final List<String> keywords;

  final int originalWordCount;

  final int summaryWordCount;

  const SummaryResult({
    required this.points,
    required this.explanation,
    required this.keywords,
    required this.originalWordCount,
    required this.summaryWordCount,
  });

  double get compressionRatio {
    if (originalWordCount == 0) return 0;
    return 1 - (summaryWordCount / originalWordCount);
  }
}

enum SummaryLength { short, medium, detailed }

abstract final class ExtractiveSummarizer {
  static const int minWordCount = 30;

  static const int maxPoints = 5;

  static const int maxDetailedPoints = 8;

  static const int maxKeywords = 4;

  static const int _maxPointChars = 180;

  static const int _maxShortPointChars = 140;

  static const int _maxDetailedPointChars = 260;

  static SummaryResult summarize(
    String text, {
    SummaryLength length = SummaryLength.medium,
  }) {
    final sentences = SentenceSplitter.split(text);
    final originalWordCount = _countWords(text);

    if (sentences.isEmpty || originalWordCount < minWordCount) {
      throw const InputTooShortException();
    }

    final frequencies = <String, int>{};
    final displayForms = <String, String>{};
    for (final sentence in sentences) {
      for (var i = 0; i < sentence.words.length; i++) {
        final key = sentence.normalizedWords[i].toLowerCase();
        if (key.length < 2 || Stopwords.isStopword(key)) continue;
        frequencies[key] = (frequencies[key] ?? 0) + 1;
        displayForms.putIfAbsent(key, () => sentence.words[i]);
      }
    }

    if (frequencies.isEmpty) {
      throw const InputTooShortException();
    }

    final maxFrequency = frequencies.values.reduce((a, b) => a > b ? a : b);

    double wordWeight(String key) => (frequencies[key] ?? 0) / maxFrequency;

    final scored = <_ScoredSentence>[];
    final seenSentences = <String>{};
    for (final sentence in sentences) {
      if (sentence.words.isEmpty) continue;
      if (!seenSentences.add(sentence.normalizedWords.join(' '))) continue;

      var sum = 0.0;
      var meaningful = 0;
      for (var i = 0; i < sentence.words.length; i++) {
        final key = sentence.normalizedWords[i].toLowerCase();
        if (Stopwords.isStopword(key)) continue;
        sum += wordWeight(key);
        meaningful++;
      }

      if (meaningful == 0) continue;

      final lengthPenalty = math
          .sqrt(sentence.words.length)
          .clamp(1.0, double.infinity);
      var score = sum / lengthPenalty;

      if (sentence.index < 2) score *= 1.15;

      scored.add(_ScoredSentence(sentence, score));
    }

    if (scored.isEmpty) {
      throw const InputTooShortException();
    }

    final int targetPoints;
    switch (length) {
      case SummaryLength.short:
        targetPoints = sentences.length > 10 ? 3 : 2;
      case SummaryLength.medium:
        if (sentences.length > 24) {
          targetPoints = maxPoints;
        } else if (sentences.length > 10) {
          targetPoints = 4;
        } else {
          targetPoints = 3;
        }
      case SummaryLength.detailed:
        if (sentences.length > 24) {
          targetPoints = maxDetailedPoints;
        } else if (sentences.length > 10) {
          targetPoints = 6;
        } else {
          targetPoints = 4;
        }
    }
    final pointCount = scored.length < targetPoints
        ? scored.length
        : targetPoints;

    scored.sort((a, b) => b.score.compareTo(a.score));
    final top = scored.take(pointCount).toList()
      ..sort((a, b) => a.sentence.index.compareTo(b.sentence.index));

    final maxPointChars = switch (length) {
      SummaryLength.short => _maxShortPointChars,
      SummaryLength.medium => _maxPointChars,
      SummaryLength.detailed => _maxDetailedPointChars,
    };
    final points = top
        .map((s) => _trimToWordLimit(s.sentence.text, maxPointChars))
        .toList();

    final ranked = frequencies.keys.toList()
      ..sort((a, b) => frequencies[b]!.compareTo(frequencies[a]!));
    final keywords = ranked
        .take(maxKeywords)
        .map((key) => displayForms[key] ?? key)
        .toList(growable: false);

    final explanation = _buildExplanation(
      keywords,
      top.first.sentence.text,
      isArabic: _isArabicText(text),
    );

    final summaryWordCount = points.fold<int>(
      0,
      (total, point) => total + _countWords(point),
    );

    return SummaryResult(
      points: points,
      explanation: explanation,
      keywords: keywords,
      originalWordCount: originalWordCount,
      summaryWordCount: summaryWordCount,
    );
  }

  static String _buildExplanation(
    List<String> keywords,
    String firstPoint, {
    required bool isArabic,
  }) {
    final kw = keywords.take(3).join(isArabic ? ' و' : ', ');
    final shortPoint = _trimToWordLimit(firstPoint, 120);

    if (isArabic) {
      return 'الفكرة الأساسية بتدور حول: $kw\nوأهم جملة: $shortPoint';
    }
    return 'The main idea revolves around: $kw\nKey sentence: $shortPoint';
  }

  static bool _isArabicText(String text) {
    var arabic = 0;
    var latin = 0;
    for (final rune in text.runes) {
      if (rune >= 0x0600 && rune <= 0x06FF) {
        arabic++;
      } else if ((rune >= 0x41 && rune <= 0x5A) ||
          (rune >= 0x61 && rune <= 0x7A)) {
        latin++;
      }
    }
    return arabic >= latin;
  }

  static String _trimToWordLimit(String text, [int maxChars = _maxPointChars]) {
    final trimmed = text.trim();
    if (trimmed.length <= maxChars) return trimmed;
    final cut = TextSafety.truncate(trimmed, maxChars, ellipsis: '');
    final lastSpace = cut.lastIndexOf(' ');
    return lastSpace > 40
        ? '${cut.substring(0, lastSpace)}\u2026'
        : '$cut\u2026';
  }

  static final RegExp _whitespace = RegExp(r'\s+');

  static int _countWords(String text) {
    var count = 0;
    for (final word in text.split(_whitespace)) {
      if (word.trim().isNotEmpty) count++;
    }
    return count;
  }
}

class _ScoredSentence {
  final Sentence sentence;
  final double score;
  const _ScoredSentence(this.sentence, this.score);
}
