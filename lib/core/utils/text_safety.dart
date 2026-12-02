abstract final class TextSafety {
  static String truncate(
    String text,
    int maxChars, {
    String ellipsis = '\u2026',
  }) {
    if (maxChars <= 0) return ellipsis;
    if (text.length <= maxChars) return text;
    var end = maxChars;
    if (end < text.length &&
        _isHighSurrogate(text.codeUnitAt(end - 1)) &&
        _isLowSurrogate(text.codeUnitAt(end))) {
      end -= 1;
    }
    return '${text.substring(0, end)}$ellipsis';
  }

  static bool _isHighSurrogate(int unit) => unit >= 0xD800 && unit <= 0xDBFF;

  static bool _isLowSurrogate(int unit) => unit >= 0xDC00 && unit <= 0xDFFF;
}
