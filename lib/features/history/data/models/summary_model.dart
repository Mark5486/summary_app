import '../../../../core/summarizer/extractive_summarizer.dart';
import '../../../../core/utils/text_safety.dart';

class SummaryModel {
  final String id;
  final int createdAtMs;
  final String originalText;
  final List<String> points;
  final String explanation;
  final List<String> keywords;
  final int originalWordCount;
  final int summaryWordCount;
  final bool pinned;
  final List<String> tags;

  const SummaryModel({
    required this.id,
    required this.createdAtMs,
    required this.originalText,
    required this.points,
    required this.explanation,
    required this.keywords,
    required this.originalWordCount,
    required this.summaryWordCount,
    this.pinned = false,
    this.tags = const [],
  });

  static const int maxTags = 5;

  static const int maxTagChars = 24;

  static String? normalizeTag(String raw) {
    final tag = raw.trim();
    if (tag.isEmpty) return null;
    return TextSafety.truncate(tag, maxTagChars, ellipsis: '');
  }

  SummaryModel copyWith({bool? pinned, List<String>? tags}) => SummaryModel(
    id: id,
    createdAtMs: createdAtMs,
    originalText: originalText,
    points: points,
    explanation: explanation,
    keywords: keywords,
    originalWordCount: originalWordCount,
    summaryWordCount: summaryWordCount,
    pinned: pinned ?? this.pinned,
    tags: tags ?? this.tags,
  );

  static int compareForDisplay(SummaryModel a, SummaryModel b) {
    if (a.pinned != b.pinned) return a.pinned ? -1 : 1;
    return b.createdAtMs.compareTo(a.createdAtMs);
  }

  static const int maxStoredChars = 300;

  static String _trimForStorage(String text) =>
      TextSafety.truncate(text, maxStoredChars);

  SummaryModel trimmedForStorage() => SummaryModel(
    id: id,
    createdAtMs: createdAtMs,
    originalText: _trimForStorage(originalText),
    points: points,
    explanation: explanation,
    keywords: keywords,
    originalWordCount: originalWordCount,
    summaryWordCount: summaryWordCount,
    pinned: pinned,
    tags: tags,
  );

  factory SummaryModel.fromSummary(
    String id,
    DateTime createdAt,
    String originalText,
    SummaryResult result,
  ) {
    return SummaryModel(
      id: id,
      createdAtMs: createdAt.millisecondsSinceEpoch,
      originalText: _trimForStorage(originalText),
      points: result.points,
      explanation: result.explanation,
      keywords: result.keywords,
      originalWordCount: result.originalWordCount,
      summaryWordCount: result.summaryWordCount,
    );
  }

  factory SummaryModel.fromJson(Map<String, dynamic> json) {
    return SummaryModel(
      id: json['id'] as String,
      createdAtMs: json['createdAtMs'] as int,
      originalText: json['originalText'] as String? ?? '',
      points: (json['points'] as List<dynamic>? ?? const [])
          .cast<String>()
          .toList(),
      explanation: json['explanation'] as String? ?? '',
      keywords: (json['keywords'] as List<dynamic>? ?? const [])
          .cast<String>()
          .toList(),
      originalWordCount: json['originalWordCount'] as int? ?? 0,
      summaryWordCount: json['summaryWordCount'] as int? ?? 0,
      pinned: json['pinned'] as bool? ?? false,
      tags: _sanitizeTags(json['tags']),
    );
  }

  static List<String> _sanitizeTags(Object? raw) {
    if (raw is! List<dynamic>) return const [];
    final tags = <String>[];
    for (final item in raw) {
      if (item is! String) continue;
      final tag = normalizeTag(item);
      if (tag == null || tags.contains(tag)) continue;
      tags.add(tag);
      if (tags.length >= maxTags) break;
    }
    return tags;
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'createdAtMs': createdAtMs,
    'originalText': originalText,
    'points': points,
    'explanation': explanation,
    'keywords': keywords,
    'originalWordCount': originalWordCount,
    'summaryWordCount': summaryWordCount,
    'pinned': pinned,
    'tags': tags,
  };

  bool matches(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return true;
    if (originalText.toLowerCase().contains(q)) return true;
    if (explanation.toLowerCase().contains(q)) return true;
    for (final p in points) {
      if (p.toLowerCase().contains(q)) return true;
    }
    for (final k in keywords) {
      if (k.toLowerCase().contains(q)) return true;
    }
    for (final t in tags) {
      if (t.toLowerCase().contains(q)) return true;
    }
    return false;
  }
}
