import 'dart:convert';

import 'package:besbasa/core/constants/storage_keys.dart';
import 'package:besbasa/core/services/file_text_service.dart';
import 'package:besbasa/core/services/local_storage_service.dart';
import 'package:besbasa/core/study/review_cards.dart';
import 'package:besbasa/core/summarizer/extractive_summarizer.dart';
import 'package:besbasa/core/utils/text_highlight.dart';
import 'package:besbasa/features/history/data/datasources/history_local_data_source.dart';
import 'package:besbasa/features/history/data/models/summary_model.dart';
import 'package:besbasa/features/history/domain/entities/history_entry.dart';
import 'package:besbasa/features/history/presentation/widgets/history_card.dart';
import 'package:besbasa/features/summarize/presentation/widgets/review_cards_dialog.dart';
import 'package:besbasa/l10n/gen/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeStorage implements LocalStorageService {
  final Map<String, Object?> values = {};

  @override
  String? getString(String key) => values[key] as String?;

  @override
  bool? getBool(String key) => values[key] as bool?;

  @override
  Future<void> setString(String key, String value) async {
    await Future<void>.delayed(const Duration(milliseconds: 1));
    values[key] = value;
  }

  @override
  Future<void> setBool(String key, bool value) async {
    values[key] = value;
  }

  @override
  Future<void> remove(String key) async {
    values.remove(key);
  }
}

SummaryModel _model(String id, int ms, {bool pinned = false}) => SummaryModel(
  id: id,
  createdAtMs: ms,
  originalText: 'text',
  points: const ['point'],
  explanation: 'explanation',
  keywords: const ['word'],
  originalWordCount: 10,
  summaryWordCount: 2,
  pinned: pinned,
);

Widget _app(Widget child, {Locale locale = const Locale('en')}) => MaterialApp(
  locale: locale,
  supportedLocales: AppLocalizations.supportedLocales,
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  home: Scaffold(body: SingleChildScrollView(child: child)),
);

const _longText =
    'Photosynthesis converts light energy into chemical energy inside plants. '
    'Chlorophyll absorbs sunlight and drives the reaction in every leaf. '
    'Water travels up from the roots through the stem to the leaves. '
    'Carbon dioxide enters through tiny pores called stomata on the leaf. '
    'Glucose produced by the reaction feeds the plant and stores energy. '
    'Oxygen is released into the air as a useful byproduct of the process. '
    'Plants in bright places usually grow faster than plants in the shade. '
    'Farmers study photosynthesis to improve crop yields every single season.';

void main() {
  group('TextHighlight', () {
    test('case-insensitive match keeps correct offsets', () {
      final spans = TextHighlight.locateQuery('Hello WORLD hello', 'hello');
      expect(spans, const [HighlightSpan(0, 5), HighlightSpan(12, 17)]);
    });

    test('text whose lowercase changes length does not shift offsets', () {
      const text = 'İİİ target word here';
      final spans = TextHighlight.locateQuery(text, 'target');
      expect(spans.length, 1);
      expect(text.substring(spans.first.start, spans.first.end), 'target');
    });

    test('locatePoints finds the same sentence under odd casing', () {
      const source = 'İİ Keep this sentence highlighted please. Tail.';
      final spans = TextHighlight.locatePoints(source, [
        'Keep this sentence highlighted please.',
      ]);
      expect(spans.length, 1);
      expect(
        source.substring(spans.first.start, spans.first.end),
        'Keep this sentence highlighted please.',
      );
    });
  });

  group('SummaryModel.fromJson', () {
    test('sanitizes tags: drops non strings, duplicates and extras', () {
      final model = SummaryModel.fromJson({
        'id': 'a',
        'createdAtMs': 1,
        'tags': [
          'one',
          1,
          'one',
          '  two ',
          '',
          'three',
          'four',
          'five',
          'six',
          'x' * 40,
        ],
      });
      expect(model.tags, ['one', 'two', 'three', 'four', 'five']);
    });

    test('tags field of the wrong type becomes empty', () {
      final model = SummaryModel.fromJson({
        'id': 'a',
        'createdAtMs': 1,
        'tags': 'oops',
      });
      expect(model.tags, isEmpty);
    });

    test('old stored entry without pin and tags loads as unpinned', () {
      final model = SummaryModel.fromJson({'id': 'a', 'createdAtMs': 1});
      expect(model.pinned, isFalse);
      expect(model.tags, isEmpty);
    });
  });

  group('HistoryLocalDataSourceImpl concurrency and migration', () {
    test('overlapping saves do not lose entries', () async {
      final storage = _FakeStorage();
      final source = HistoryLocalDataSourceImpl(storage);
      await Future.wait([
        for (var i = 0; i < 8; i++) source.save(_model('id$i', 1000 + i)),
      ]);
      final loaded = await source.loadAll();
      expect(loaded.map((e) => e.id).toSet(), {
        for (var i = 0; i < 8; i++) 'id$i',
      });
    });

    test('new entry survives when all 50 stored entries are pinned', () async {
      final storage = _FakeStorage();
      final source = HistoryLocalDataSourceImpl(storage);
      for (var i = 0; i < HistoryLocalDataSourceImpl.maxEntries; i++) {
        await source.save(_model('p$i', 1000 + i, pinned: true));
      }
      await source.save(_model('fresh', 5));
      final loaded = await source.loadAll();
      expect(loaded.length, HistoryLocalDataSourceImpl.maxEntries);
      expect(loaded.any((e) => e.id == 'fresh'), isTrue);
    });

    test('one malformed entry is skipped and raw copy is kept', () async {
      final storage = _FakeStorage();
      storage.values[StorageKeys.history] = jsonEncode([
        {
          'id': 'good',
          'createdAtMs': 10,
          'points': ['a'],
        },
        {'id': 5},
        'junk',
      ]);
      final source = HistoryLocalDataSourceImpl(storage);
      final loaded = await source.loadAll();
      expect(loaded.map((e) => e.id), ['good']);
      expect(storage.values[StorageKeys.historyCorrupt], isNotNull);
      expect(storage.values[StorageKeys.history], isNotNull);
    });
  });

  group('ExtractiveSummarizer length', () {
    test('short gives fewer points than medium on a short text', () {
      final short = ExtractiveSummarizer.summarize(
        _longText,
        length: SummaryLength.short,
      );
      final medium = ExtractiveSummarizer.summarize(_longText);
      final detailed = ExtractiveSummarizer.summarize(
        _longText,
        length: SummaryLength.detailed,
      );
      expect(short.points.length, 2);
      expect(medium.points.length, 3);
      expect(detailed.points.length, 4);
    });
  });

  group('combineFileParts', () {
    test('page limit from any part is kept', () {
      final result = _combine();
      expect(result.pageLimitReached, isTrue);
      expect(result.fileNames, ['a.pdf', 'b.txt']);
      expect(result.text, contains('first'));
      expect(result.text, contains('second'));
    });
  });

  group('HistoryCard UI', () {
    testWidgets('pin button calls back and shows pinned icon', (tester) async {
      var pinned = 0;
      await tester.pumpWidget(
        _app(HistoryCard(entry: _model('a', 1), onTogglePin: () => pinned++)),
      );
      expect(find.byIcon(Icons.push_pin_outlined), findsOneWidget);
      await tester.tap(find.byTooltip('Pin'));
      expect(pinned, 1);

      await tester.pumpWidget(
        _app(HistoryCard(entry: _model('a', 1, pinned: true))),
      );
      expect(find.byIcon(Icons.push_pin), findsOneWidget);
      expect(find.byTooltip('Unpin'), findsOneWidget);
    });

    testWidgets('adding a tag sends trimmed text and clears the field', (
      tester,
    ) async {
      final added = <String>[];
      await tester.pumpWidget(
        _app(HistoryCard(entry: _model('a', 1), onAddTag: added.add)),
      );
      await tester.tap(find.byType(ExpansionTile));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'school');
      await tester.tap(find.byTooltip('Add tag'));
      await tester.pump();
      expect(added, ['school']);
      expect(find.text('school'), findsNothing);

      await tester.enterText(find.byType(TextField), '   ');
      await tester.tap(find.byTooltip('Add tag'));
      await tester.pump();
      expect(added.length, 1);
    });

    testWidgets('tag input is capped at the tag length', (tester) async {
      await tester.pumpWidget(_app(HistoryCard(entry: _model('a', 1))));
      await tester.tap(find.byType(ExpansionTile));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'x' * 60);
      final field = tester.widget<TextField>(find.byType(TextField));
      expect(field.controller!.text.length, HistoryEntry.maxTagChars);
    });

    testWidgets('tag chips remove via callback and input hides at the cap', (
      tester,
    ) async {
      final removed = <String>[];
      final entry = _model('a', 1).copyWith(tags: ['t1', 't2']);
      await tester.pumpWidget(
        _app(HistoryCard(entry: entry, onRemoveTag: removed.add)),
      );
      await tester.tap(find.byType(ExpansionTile));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Remove tag').first);
      await tester.pump();
      expect(removed, ['t1']);

      final full = _model('a', 1).copyWith(tags: ['1', '2', '3', '4', '5']);
      await tester.pumpWidget(_app(HistoryCard(entry: full)));
      await tester.pumpAndSettle();
      expect(find.byType(TextField), findsNothing);
    });

    testWidgets('arabic locale shows arabic pin tooltip', (tester) async {
      await tester.pumpWidget(
        _app(HistoryCard(entry: _model('a', 1)), locale: const Locale('ar')),
      );
      expect(find.byTooltip('تثبيت'), findsOneWidget);
    });
  });

  group('ReviewCardsDialog', () {
    testWidgets('reveals answer, navigates, and fits large text', (
      tester,
    ) async {
      const cards = [
        ReviewCard(question: 'Q1', answer: 'A1'),
        ReviewCard(question: 'Q2', answer: 'A2'),
      ];
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('en'),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: const TextScaler.linear(2.0)),
            child: child!,
          ),
          home: Builder(
            builder: (context) => TextButton(
              onPressed: () => ReviewCardsDialog.show(context, cards),
              child: const Text('open'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      expect(find.text('Q1'), findsOneWidget);
      expect(find.text('A1'), findsNothing);
      await tester.tap(find.text('Q1'));
      await tester.pump();
      expect(find.text('A1'), findsOneWidget);
      await tester.tap(find.text('Next'));
      await tester.pump();
      expect(find.text('Q2'), findsOneWidget);
      expect(find.text('A1'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('empty card list does not throw', (tester) async {
      await tester.pumpWidget(_app(const ReviewCardsDialog(cards: [])));
      expect(tester.takeException(), isNull);
    });
  });
}

FileLoadResult _combine() => FileTextServiceImpl.combineFileParts(const [
  LoadedFilePart(
    name: 'a.pdf',
    text: 'first',
    isPdf: true,
    wordCount: 1,
    pageLimitReached: true,
  ),
  LoadedFilePart(name: 'b.txt', text: 'second', isPdf: false, wordCount: 1),
]);
