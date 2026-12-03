import 'package:besbasa/core/accessibility/accessibility_cubit.dart';
import 'package:besbasa/core/accessibility/accessibility_state.dart';
import 'package:besbasa/core/constants/storage_keys.dart';
import 'package:besbasa/core/services/local_storage_service.dart';
import 'package:besbasa/core/summarizer/extractive_summarizer.dart';
import 'package:besbasa/features/history/data/datasources/history_local_data_source.dart';
import 'package:besbasa/features/history/data/models/summary_model.dart';
import 'package:besbasa/features/summarize/domain/entities/summary.dart';
import 'package:besbasa/features/summarize/presentation/cubit/summarize_cubit.dart';
import 'package:besbasa/features/summarize/presentation/cubit/summarize_state.dart';
import 'package:besbasa/features/summarize/presentation/widgets/summary_result_card.dart';
import 'package:besbasa/l10n/gen/app_localizations.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockSummarizeCubit extends MockCubit<SummarizeState>
    implements SummarizeCubit {}

class _FakeStorage implements LocalStorageService {
  final Map<String, Object?> values = {};

  @override
  String? getString(String key) => values[key] as String?;

  @override
  bool? getBool(String key) => values[key] as bool?;

  @override
  Future<void> setString(String key, String value) async {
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

Summary _summary() => Summary(
  id: 'sid-1',
  createdAt: DateTime(2026, 11),
  originalText: 'النيل أطول نهر في العالم. السد العالي يحمي مصر من الفيضانات.',
  result: const SummaryResult(
    points: ['النيل أطول نهر في العالم.', 'السد العالي يحمي مصر من الفيضانات.'],
    explanation: 'الفكرة: النيل ومصر',
    keywords: ['النيل'],
    originalWordCount: 50,
    summaryWordCount: 8,
  ),
);

SummaryModel _model(String id, int ms, {bool pinned = false}) => SummaryModel(
  id: id,
  createdAtMs: ms,
  originalText: 'نص',
  points: const ['نقطة'],
  explanation: 'شرح',
  keywords: const ['كلمة'],
  originalWordCount: 10,
  summaryWordCount: 2,
  pinned: pinned,
);

void main() {
  setUpAll(() {
    registerFallbackValue(SummaryLength.medium);
  });

  group('HistoryLocalDataSource ترتيب المثبّت', () {
    test('المثبّت فوق حتى لو أقدم، والتثبيت يفضل بعد الحفظ والتحميل', () async {
      final dataSource = HistoryLocalDataSourceImpl(_FakeStorage());
      await dataSource.save(_model('old', 1000, pinned: true));
      await dataSource.save(_model('new', 2000));
      final loaded = await dataSource.loadAll();
      expect(loaded.map((m) => m.id), ['old', 'new']);
      expect(loaded.first.pinned, isTrue);
    });

    test('عند تجاوز الحد المثبّت مش بيتشال', () async {
      final dataSource = HistoryLocalDataSourceImpl(_FakeStorage());
      await dataSource.save(_model('keep', 1, pinned: true));
      for (var i = 0; i < 60; i++) {
        await dataSource.save(_model('id-$i', 1000 + i));
      }
      final loaded = await dataSource.loadAll();
      expect(loaded.length, 50);
      expect(loaded.any((m) => m.id == 'keep'), isTrue);
    });
  });

  group('AccessibilityState', () {
    test('textScale وcopyWith', () {
      const off = AccessibilityState();
      expect(off.textScale, 1.0);
      final on = off.copyWith(largeText: true);
      expect(on.textScale, 1.3);
      expect(on.highContrast, isFalse);
    });

    test('المفاتيح محفوظة بأسمائها', () async {
      final storage = _FakeStorage();
      await AccessibilityCubit(storage).setHighContrast(true);
      expect(storage.values[StorageKeys.highContrast], isTrue);
      expect(storage.values.containsKey(StorageKeys.largeText), isFalse);
    });
  });

  group('SummaryResultCard', () {
    Future<_MockSummarizeCubit> pump(WidgetTester tester) async {
      final cubit = _MockSummarizeCubit();
      whenListen(
        cubit,
        const Stream<SummarizeState>.empty(),
        initialState: const SummarizeState(),
      );
      when(() => cubit.exportSummaryText(any())).thenAnswer((_) async {});
      when(
        () => cubit.speakSummary(any(), language: any(named: 'language')),
      ).thenAnswer((_) async {});
      when(
        () => cubit.shareSummary(any(), subject: any(named: 'subject')),
      ).thenAnswer((_) async {});
      final summary = _summary();
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('ar'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: BlocProvider<SummarizeCubit>.value(
            value: cubit,
            child: Scaffold(
              body: SingleChildScrollView(
                child: SummaryResultCard(summary: summary),
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      return cubit;
    }

    testWidgets('البحث جوه الملخص بيفتح حقل ويقفله', (tester) async {
      await pump(tester);
      expect(find.byType(TextField), findsNothing);
      await tester.tap(find.byIcon(Icons.search));
      await tester.pump();
      expect(find.byType(TextField), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'النيل');
      await tester.pump();
      expect(find.byIcon(Icons.search_off), findsOneWidget);
      await tester.tap(find.byIcon(Icons.search_off));
      await tester.pump();
      expect(find.byType(TextField), findsNothing);
    });

    testWidgets('زرار التصدير بينادي الكيوبت بنص الملخص', (tester) async {
      final cubit = await pump(tester);
      await tester.tap(find.byIcon(Icons.download_outlined));
      await tester.pump();
      final captured =
          verify(() => cubit.exportSummaryText(captureAny())).captured.single
              as String;
      expect(captured, contains('النيل أطول نهر في العالم.'));
      expect(captured, contains('الفكرة: النيل ومصر'));
    });

    testWidgets('زرار القراءة بصوت عالي بينادي الكيوبت باللغة العربية', (
      tester,
    ) async {
      final cubit = await pump(tester);
      await tester.tap(find.byIcon(Icons.volume_up));
      await tester.pump();
      final captured =
          verify(
                () => cubit.speakSummary(captureAny(), language: 'ar'),
              ).captured.single
              as String;
      expect(captured, contains('النيل أطول نهر في العالم.'));
    });

    testWidgets('زرار المشاركة بينادي الكيوبت بنص الملخص', (tester) async {
      final cubit = await pump(tester);
      await tester.tap(find.byIcon(Icons.share_outlined));
      await tester.pump();
      verify(() => cubit.shareSummary(any(), subject: 'سامري اب')).called(1);
    });

    testWidgets('كروت المراجعة بتفتح دايالوج فيه الأسئلة', (tester) async {
      await pump(tester);
      await tester.tap(find.byIcon(Icons.school_outlined));
      await tester.pumpAndSettle();
      expect(find.byType(Dialog), findsOneWidget);
      expect(find.textContaining('النيل'), findsWidgets);
    });

    testWidgets('عرض الملخص في النص الأصلي', (tester) async {
      await pump(tester);
      await tester.tap(find.byIcon(Icons.visibility_outlined));
      await tester.pump();
      expect(find.byType(SelectableText), findsWidgets);
    });
  });
}
