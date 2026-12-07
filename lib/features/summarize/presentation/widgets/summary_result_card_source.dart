part of 'summary_result_card.dart';

class _HighlightedSource extends StatelessWidget {
  final Summary summary;
  final int maxChars;

  const _HighlightedSource({required this.summary, required this.maxChars});

  @override
  Widget build(BuildContext context) {
    final source = TextSafety.truncate(
      summary.originalText,
      maxChars,
      ellipsis: '',
    );
    final spans = TextHighlight.locatePoints(source, summary.result.points);
    return HighlightedText(
      text: source,
      spans: spans,
      style: AppTextStyles.body(context),
    );
  }
}

abstract final class TextCopyHelper {
  static Future<void> copy(String text) async {
    await Clipboard.setData(ClipboardData(text: text));
  }
}
