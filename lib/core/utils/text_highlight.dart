class HighlightSpan {
  final int start;
  final int end;

  const HighlightSpan(this.start, this.end);

  @override
  bool operator ==(Object other) =>
      other is HighlightSpan && other.start == start && other.end == end;

  @override
  int get hashCode => Object.hash(start, end);
}

abstract final class TextHighlight {
  static const int minNeedleChars = 8;

  static List<HighlightSpan> locatePoints(String source, List<String> points) {
    if (source.isEmpty || points.isEmpty) return const [];

    final fold = _canFold(source);
    final loweredSource = fold ? source.toLowerCase() : source;
    final spans = <HighlightSpan>[];

    for (final point in points) {
      var needle = point.trim();
      final ellipsisIndex = needle.indexOf('…');
      if (ellipsisIndex >= 0) {
        needle = needle.substring(0, ellipsisIndex).trimRight();
      }
      if (needle.length < minNeedleChars) continue;

      final loweredNeedle = fold ? needle.toLowerCase() : needle;
      var from = 0;
      while (true) {
        final index = loweredSource.indexOf(loweredNeedle, from);
        if (index < 0) break;
        final end = index + loweredNeedle.length;
        spans.add(HighlightSpan(index, end));
        from = end;
      }
    }

    return _mergeOverlapping(spans);
  }

  static List<HighlightSpan> locateQuery(String text, String query) {
    final trimmed = query.trim();
    if (text.isEmpty || trimmed.isEmpty) return const [];

    final fold = _canFold(text);
    final loweredText = fold ? text.toLowerCase() : text;
    final needle = fold ? trimmed.toLowerCase() : trimmed;
    final spans = <HighlightSpan>[];
    var from = 0;
    while (true) {
      final index = loweredText.indexOf(needle, from);
      if (index < 0) break;
      spans.add(HighlightSpan(index, index + needle.length));
      from = index + needle.length;
    }
    return spans;
  }

  static bool _canFold(String text) => text.toLowerCase().length == text.length;

  static int countMatches(String text, String query) =>
      locateQuery(text, query).length;

  static List<HighlightSpan> _mergeOverlapping(List<HighlightSpan> spans) {
    if (spans.isEmpty) return const [];
    final sorted = [...spans]..sort((a, b) => a.start.compareTo(b.start));
    final merged = <HighlightSpan>[sorted.first];
    for (var i = 1; i < sorted.length; i++) {
      final last = merged.last;
      final current = sorted[i];
      if (current.start < last.end) {
        if (current.end > last.end) {
          merged[merged.length - 1] = HighlightSpan(last.start, current.end);
        }
      } else {
        merged.add(current);
      }
    }
    return merged;
  }
}
