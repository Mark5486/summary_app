import 'package:besbasa/core/errors/failures.dart';
import 'package:besbasa/features/history/data/models/summary_model.dart';
import 'package:besbasa/features/history/domain/entities/history_entry.dart';
import 'package:besbasa/features/history/domain/usecases/history_usecases.dart';
import 'package:besbasa/features/history/presentation/cubit/history_cubit.dart';
import 'package:besbasa/features/history/presentation/cubit/history_state.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockGetHistory extends Mock implements GetHistoryUseCase {}

class _MockDeleteSummary extends Mock implements DeleteSummaryUseCase {}

class _MockClearHistory extends Mock implements ClearHistoryUseCase {}

class _MockSaveSummary extends Mock implements SaveSummaryUseCase {}

class _FakeModel extends Fake implements SummaryModel {}

SummaryModel _entry(String id, String text, {int ms = 1730000000000}) =>
    SummaryModel(
      id: id,
      createdAtMs: ms,
      originalText: text,
      points: ['نقطة واحدة عن النص'],
      explanation: 'شرح مبسط',
      keywords: const ['كلمة'],
      originalWordCount: 40,
      summaryWordCount: 6,
    );

void main() {
  late _MockGetHistory getHistory;
  late _MockDeleteSummary deleteSummary;
  late _MockClearHistory clearHistory;
  late _MockSaveSummary saveSummary;

  setUp(() {
    getHistory = _MockGetHistory();
    deleteSummary = _MockDeleteSummary();
    clearHistory = _MockClearHistory();
    saveSummary = _MockSaveSummary();
    registerFallbackValue(_FakeModel());
    when(
      () => saveSummary.call(any()),
    ).thenAnswer((_) async => const Right<Failure, void>(null));

    when(
      () => deleteSummary.call(any()),
    ).thenAnswer((_) async => const Right<Failure, void>(null));
    when(
      () => clearHistory.call(),
    ).thenAnswer((_) async => const Right<Failure, void>(null));
  });

  HistoryCubit buildCubit() => HistoryCubit(
    getHistoryUseCase: getHistory,
    deleteSummaryUseCase: deleteSummary,
    clearHistoryUseCase: clearHistory,
    saveSummaryUseCase: saveSummary,
  );

  group('HistoryCubit', () {
    test('الحالة الأولية فاضية', () {
      final cubit = buildCubit();
      expect(cubit.state.entries, isEmpty);
      expect(cubit.state.query, '');
      expect(cubit.state.filtered, isEmpty);
    });

    blocTest<HistoryCubit, HistoryState>(
      'load بيحمّل المدخلات مرتّبة الأحدث الأول',
      setUp: () {
        when(() => getHistory.call()).thenAnswer(
          (_) async => Right([
            _entry('new', 'ملخص جديد', ms: 1730000001000),
            _entry('old', 'ملخص قديم'),
          ]),
        );
      },
      build: buildCubit,
      act: (cubit) => cubit.load(),
      expect: () => [
        predicate<HistoryState>(
          (s) => s.entries.length == 2 && s.entries.first.id == 'new',
        ),
      ],
    );

    blocTest<HistoryCubit, HistoryState>(
      'search بيفلتر المدخلات بالكلمة',
      setUp: () {
        when(() => getHistory.call()).thenAnswer(
          (_) async => Right([
            _entry('a', 'نص عن النيل والزراعة'),
            _entry('b', 'نص عن الفضاء والكواكب'),
          ]),
        );
      },
      build: buildCubit,
      act: (cubit) async {
        await cubit.load();
        cubit.search('النيل');
      },
      expect: () => [
        predicate<HistoryState>((s) => s.entries.length == 2),
        predicate<HistoryState>(
          (s) => s.filtered.length == 1 && s.filtered.first.id == 'a',
        ),
      ],
    );

    blocTest<HistoryCubit, HistoryState>(
      'delete بيشيل من القايمة ويطلع توست',
      setUp: () {
        when(
          () => getHistory.call(),
        ).thenAnswer((_) async => Right([_entry('a', 'نص عن النيل')]));
      },
      build: buildCubit,
      act: (cubit) async {
        await cubit.load();
        await cubit.delete('a');
      },
      expect: () => [
        predicate<HistoryState>((s) => s.entries.length == 1),
        predicate<HistoryState>(
          (s) => s.entries.isEmpty && s.toast == 'deleted',
        ),
      ],
      verify: (_) {
        verify(() => deleteSummary.call('a')).called(1);
      },
    );

    blocTest<HistoryCubit, HistoryState>(
      'clearAll بيفضّي السجل والبحث',
      setUp: () {
        when(
          () => getHistory.call(),
        ).thenAnswer((_) async => Right([_entry('a', 'نص')]));
      },
      build: buildCubit,
      act: (cubit) async {
        await cubit.load();
        cubit.search('نص');
        await cubit.clearAll();
      },
      expect: () => [
        predicate<HistoryState>((s) => s.entries.length == 1),
        predicate<HistoryState>((s) => s.query == 'نص'),
        predicate<HistoryState>(
          (s) => s.entries.isEmpty && s.query.isEmpty && s.toast == 'deleted',
        ),
      ],
    );

    blocTest<HistoryCubit, HistoryState>(
      'load فاشل بيطلع رسالة تخزين مش سجل فاضي بسكوت',
      setUp: () {
        when(
          () => getHistory.call(),
        ).thenAnswer((_) async => const Left(StorageFailure('disk')));
      },
      build: buildCubit,
      act: (cubit) => cubit.load(),
      expect: () => [
        predicate<HistoryState>(
          (s) => s.entries.isEmpty && s.toast == 'storageFailed',
        ),
      ],
    );

    blocTest<HistoryCubit, HistoryState>(
      'consumeToast بيمسح التوست',
      build: buildCubit,
      act: (cubit) async {
        cubit
          ..emit(const HistoryState(toast: 'deleted'))
          ..consumeToast();
      },
      expect: () => [
        const HistoryState(toast: 'deleted'),
        const HistoryState(),
      ],
    );
  });

  group('HistoryCubit pin and tags', () {
    Future<HistoryCubit> loaded() async {
      when(() => getHistory.call()).thenAnswer(
        (_) async => Right([
          _entry('new', 'جديد', ms: 3000),
          _entry('old', 'قديم', ms: 1000),
        ]),
      );
      final cubit = buildCubit();
      await cubit.load();
      return cubit;
    }

    test('togglePin بيثبّت المدخل ويطلّعه فوق ويحفظه', () async {
      final cubit = await loaded();
      await cubit.togglePin('old');
      expect(cubit.state.entries.first.id, 'old');
      expect(cubit.state.entries.first.pinned, isTrue);
      verify(() => saveSummary.call(any())).called(1);
      await cubit.togglePin('old');
      expect(cubit.state.entries.first.id, 'new');
    });

    test('addTag بيضيف وسم مرة واحدة بس ويتجاهل الفاضي', () async {
      final cubit = await loaded();
      await cubit.addTag('new', '  فيزياء ');
      await cubit.addTag('new', 'فيزياء');
      await cubit.addTag('new', '   ');
      final tags = cubit.state.entries.firstWhere((e) => e.id == 'new').tags;
      expect(tags, ['فيزياء']);
    });

    test('addTag بيقف عند الحد الأقصى للوسوم', () async {
      final cubit = await loaded();
      for (var i = 0; i < HistoryEntry.maxTags + 2; i++) {
        await cubit.addTag('new', 'وسم$i');
      }
      final tags = cubit.state.entries.firstWhere((e) => e.id == 'new').tags;
      expect(tags.length, HistoryEntry.maxTags);
    });

    test('removeTag بيمسح الوسم', () async {
      final cubit = await loaded();
      await cubit.addTag('new', 'أحياء');
      await cubit.removeTag('new', 'أحياء');
      final tags = cubit.state.entries.firstWhere((e) => e.id == 'new').tags;
      expect(tags, isEmpty);
    });

    test('فشل الحفظ بيطلّع toast ومبيغيّرش الحالة', () async {
      final cubit = await loaded();
      when(
        () => saveSummary.call(any()),
      ).thenAnswer((_) async => const Left<Failure, void>(StorageFailure('x')));
      await cubit.togglePin('old');
      expect(cubit.state.toast, 'storageFailed');
      expect(cubit.state.entries.first.id, 'new');
    });

    test('البحث بيلاقي الوسم', () async {
      final cubit = await loaded();
      await cubit.addTag('old', 'كيمياء');
      cubit.search('كيمياء');
      expect(cubit.state.filtered.map((e) => e.id), ['old']);
    });
  });
}
