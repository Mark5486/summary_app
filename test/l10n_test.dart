import 'dart:convert';
import 'dart:io';

import 'package:besbasa/l10n/gen/app_localizations.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

Set<String> _keys(String name) {
  final decoded =
      jsonDecode(File('lib/l10n/$name').readAsStringSync())
          as Map<String, dynamic>;
  return decoded.keys.where((k) => !k.startsWith('@')).toSet();
}

void main() {
  test('Arabic and English ARB files define the same keys', () {
    expect(_keys('app_ar.arb'), _keys('app_en.arb'));
  });

  test('supported locales are Arabic and English', () {
    expect(
      AppLocalizations.supportedLocales.map((l) => l.languageCode).toSet(),
      {'ar', 'en'},
    );
  });

  test('plural messages', () {
    final ar = lookupAppLocalizations(const Locale('ar'));
    final en = lookupAppLocalizations(const Locale('en'));
    expect(ar.pdfExtracted(10, 1), 'تم استخراج 10 كلمة من صفحة واحدة');
    expect(ar.pdfExtracted(10, 3), 'تم استخراج 10 كلمة من 3 صفحة');
    expect(en.pdfExtracted(10, 1), 'Extracted 10 words from 1 page');
    expect(en.pdfExtracted(10, 3), 'Extracted 10 words from 3 pages');
    expect(ar.matchesFound(0), 'مفيش نتائج');
    expect(en.matchesFound(1), '1 match');
    expect(en.matchesFound(4), '4 matches');
    expect(en.cardCounter(2, 5), '2 of 5');
  });
}
