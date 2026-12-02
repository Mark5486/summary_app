import 'package:flutter/material.dart';

import '../utils/text_highlight.dart';

class HighlightedText extends StatelessWidget {
  final String text;
  final List<HighlightSpan> spans;
  final TextStyle style;

  const HighlightedText({
    super.key,
    required this.text,
    required this.spans,
    required this.style,
  });

  @override
  Widget build(BuildContext context) {
    if (spans.isEmpty) {
      return SelectableText(text, style: style);
    }

    final highlightStyle = style.copyWith(
      backgroundColor: Theme.of(context).colorScheme.tertiaryContainer,
      color: Theme.of(context).colorScheme.onTertiaryContainer,
      fontWeight: FontWeight.w700,
    );

    final children = <TextSpan>[];
    var cursor = 0;
    for (final span in spans) {
      final start = span.start.clamp(0, text.length);
      final end = span.end.clamp(start, text.length);
      if (start > cursor) {
        children.add(TextSpan(text: text.substring(cursor, start)));
      }
      if (end > start) {
        children.add(
          TextSpan(text: text.substring(start, end), style: highlightStyle),
        );
      }
      cursor = end;
    }
    if (cursor < text.length) {
      children.add(TextSpan(text: text.substring(cursor)));
    }

    return SelectableText.rich(TextSpan(style: style, children: children));
  }
}
