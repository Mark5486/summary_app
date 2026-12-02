import 'package:besbasa/core/utils/text_safety.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('TextSafety.truncate', () {
    test('نص أقصر من الحد بيرجع زي ما هو', () {
      expect(TextSafety.truncate('نص قصير', 100), 'نص قصير');
    });

    test('القص بيضيف علامة الحذف', () {
      expect(TextSafety.truncate('abcdef', 3), 'abc…');
    });

    test('القص من غير علامة حذف بيرجع الحد بالظبط', () {
      expect(TextSafety.truncate('abcdef', 3, ellipsis: ''), 'abc');
    });

    test('مبيقسمش زوج surrogate في النص', () {
      const emoji = '🙂';
      const text = 'a$emoji$emoji';
      final cut = TextSafety.truncate(text, 3, ellipsis: '');

      expect(cut, 'a$emoji');
      expect(cut.runes.length, 2);
      expect(cut.codeUnits.length, 3);
    });

    test('حد صفر أو أقل بيرجع علامة الحذف بس', () {
      expect(TextSafety.truncate('نص', 0), '…');
      expect(TextSafety.truncate('نص', -1), '…');
    });
  });
}
