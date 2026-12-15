import '../../../../core/summarizer/extractive_summarizer.dart';
import '../../../../core/utils/text_safety.dart';

class HistoryEntry {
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

  const HistoryEntry({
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

  static const int maxStoredChars = 300;

  static String? normalizeTag(String raw) {
    final tag = raw.trim();
    if (tag.isEmpty) return null;
    return TextSafety.truncate(tag, maxTagChars, ellipsis: '');
  }

  static int compareForDisplay(HistoryEntry a, HistoryEntry b) {
    if (a.pinned != b.pinned) return a.pinned ? -1 : 1;
    return b.createdAtMs.compareTo(a.createdAtMs);
  }

  static String trimForStorage(String text) =>
      TextSafety.truncate(text, maxStoredChars);

  HistoryEntry copyWith({bool? pinned, List<String>? tags}) => HistoryEntry(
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

  factory HistoryEntry.fromSummary(
    String id,
    DateTime createdAt,
    String originalText,
    SummaryResult result,
  ) {
    return HistoryEntry(
      id: id,
      createdAtMs: createdAt.millisecondsSinceEpoch,
      originalText: trimForStorage(originalText),
      points: result.points,
      explanation: result.explanation,
      keywords: result.keywords,
      originalWordCount: result.originalWordCount,
      summaryWordCount: result.summaryWordCount,
    );
  }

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
