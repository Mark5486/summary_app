import '../../../../core/summarizer/extractive_summarizer.dart';
import '../../domain/entities/history_entry.dart';

class SummaryModel extends HistoryEntry {
  const SummaryModel({
    required super.id,
    required super.createdAtMs,
    required super.originalText,
    required super.points,
    required super.explanation,
    required super.keywords,
    required super.originalWordCount,
    required super.summaryWordCount,
    super.pinned,
    super.tags,
  });

  factory SummaryModel.fromEntity(HistoryEntry entry) {
    return SummaryModel(
      id: entry.id,
      createdAtMs: entry.createdAtMs,
      originalText: entry.originalText,
      points: entry.points,
      explanation: entry.explanation,
      keywords: entry.keywords,
      originalWordCount: entry.originalWordCount,
      summaryWordCount: entry.summaryWordCount,
      pinned: entry.pinned,
      tags: entry.tags,
    );
  }

  factory SummaryModel.fromSummary(
    String id,
    DateTime createdAt,
    String originalText,
    SummaryResult result,
  ) {
    return SummaryModel.fromEntity(
      HistoryEntry.fromSummary(id, createdAt, originalText, result),
    );
  }

  @override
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
      final tag = HistoryEntry.normalizeTag(item);
      if (tag == null || tags.contains(tag)) continue;
      tags.add(tag);
      if (tags.length >= HistoryEntry.maxTags) break;
    }
    return tags;
  }

  SummaryModel trimmedForStorage() => SummaryModel(
    id: id,
    createdAtMs: createdAtMs,
    originalText: HistoryEntry.trimForStorage(originalText),
    points: points,
    explanation: explanation,
    keywords: keywords,
    originalWordCount: originalWordCount,
    summaryWordCount: summaryWordCount,
    pinned: pinned,
    tags: tags,
  );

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
}
