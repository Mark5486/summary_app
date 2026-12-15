import 'package:besbasa/core/accessibility/accessibility_cubit.dart';
import 'package:besbasa/core/accessibility/accessibility_state.dart';
import 'package:besbasa/core/constants/storage_keys.dart';
import 'package:besbasa/core/errors/failures.dart';
import 'package:besbasa/core/services/file_text_service.dart';
import 'package:besbasa/core/services/local_storage_service.dart';
import 'package:besbasa/core/services/summary_export_service.dart';
import 'package:besbasa/core/study/review_cards.dart';
import 'package:besbasa/core/summarizer/extractive_summarizer.dart';
import 'package:besbasa/core/theme/app_theme.dart';
import 'package:besbasa/core/utils/text_highlight.dart';
import 'package:besbasa/features/history/data/models/summary_model.dart';
import 'package:besbasa/features/history/domain/entities/history_entry.dart';
import 'package:besbasa/features/summarize/domain/usecases/summarize_usecases.dart';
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

class _FakeExport implements SummaryExportService {
  final bool? answer;
  final bool fail;
  String? lastName;
  String? lastText;

  _FakeExport({this.answer = true, this.fail = false});

  @override
  Future<bool?> saveTextFile(String fileName, String text) async {
    if (fail) throw Exception('boom');
    lastName = fileName;
    lastText = text;
    return answer;
  }
}

const _article =
    'نهر النيل هو أطول نهر في العالم ويمر عبر عدة دول قبل أن يصل إلى البحر '
    'المتوسط في الشمال. تعتمد مصر على مياه النيل في الزراعة والشرب بشكل شبه '
    'كامل عبر التاريخ الطويل. السد العالي في أسوان يحمي مصر من الفيضانات '
    'ويخزن المياه للزراعة الصيفية كل سنة. الدلتا شمال مصر هي أخصب أراضي '
    'الزراعة بسبب طمي النيل العريق عبر آلاف السنين. يعيش على ضفاف النيل '
    'معظم سكان مصر منذ آلاف السنين وحتى اليوم الحالي. ';

void main() {
  group('SummaryLength', () {
    final text = _article * 3;

    test('الطول بيتحكم في عدد النقاط', () {
      final short = ExtractiveSummarizer.summarize(
        text,
        length: SummaryLength.short,
      );
      final medium = ExtractiveSummarizer.summarize(text);
      final detailed = ExtractiveSummarizer.summarize(
        text,
        length: SummaryLength.detailed,
      );
      expect(short.points.length, lessThanOrEqualTo(medium.points.length));
      expect(medium.points.length, lessThanOrEqualTo(detailed.points.length));
      expect(short.points, isNotEmpty);
    });

    test('النقاط كلها جمل من النص الأصلي مش توليد', () {
      final result = ExtractiveSummarizer.summarize(
        text,
        length: SummaryLength.detailed,
      );
      for (final point in result.points) {
        final head = point.replaceAll('…', '').trim();
        expect(text.contains(head), isTrue);
      }
    });
  });

  group('TextHighlight', () {
    test('locatePoints بيلاقي النقطة في المصدر', () {
      const source = 'مقدمة قصيرة. السد العالي يحمي مصر من الفيضانات. ختام.';
      final spans = TextHighlight.locatePoints(source, [
        'السد العالي يحمي مصر من الفيضانات.',
      ]);
      expect(spans.length, 1);
      expect(
        source.substring(spans.first.start, spans.first.end),
        contains('السد'),
      );
    });

    test('النقاط القصيرة جدا بتتجاهل', () {
      expect(TextHighlight.locatePoints('abc abc abc', ['abc']), isEmpty);
    });

    test('locatePoints بيدمج المتداخل', () {
      const source = 'alpha beta gamma delta epsilon';
      final spans = TextHighlight.locatePoints(source, [
        'alpha beta gamma',
        'gamma delta epsilon',
      ]);
      expect(spans, [const HighlightSpan(0, source.length)]);
    });

    test('locateQuery وcountMatches مش حساسين لحالة الحروف', () {
      expect(TextHighlight.countMatches('Nile nile NILE', 'nile'), 3);
      expect(TextHighlight.countMatches('abc', '   '), 0);
      expect(TextHighlight.locateQuery('', 'x'), isEmpty);
    });
  });

  group('ReviewCardsGenerator', () {
    const result = SummaryResult(
      points: ['السد العالي يحمي مصر', 'جملة بلا كلمة مفتاحية'],
      explanation: 'شرح',
      keywords: ['السد'],
      originalWordCount: 50,
      summaryWordCount: 8,
    );

    test('كارت لكل نقطة والإجابة هي النقطة نفسها', () {
      final cards = ReviewCardsGenerator.generate(result, isArabic: true);
      expect(cards.length, 2);
      expect(cards.first.answer, result.points.first);
      expect(cards.first.question, contains('السد'));
      expect(cards.last.question, contains('2'));
    });

    test('الإنجليزي', () {
      final cards = ReviewCardsGenerator.generate(result, isArabic: false);
      expect(cards.last.question, 'Recall point 2 of the summary');
    });
  });

  group('ExportSummaryTextUseCase', () {
    test('بيرجع true لما الحفظ يتم', () async {
      final service = _FakeExport();
      final result = await ExportSummaryTextUseCase(service)('a.txt', 'نص');
      expect(result.getOrElse(() => false), isTrue);
      expect(service.lastName, 'a.txt');
      expect(service.lastText, 'نص');
    });

    test('الإلغاء بيرجع false', () async {
      final result = await ExportSummaryTextUseCase(_FakeExport(answer: null))(
        'a.txt',
        'نص',
      );
      expect(result.getOrElse(() => true), isFalse);
    });

    test('الاستثناء بيتحول لفشل', () async {
      final result = await ExportSummaryTextUseCase(_FakeExport(fail: true))(
        'a.txt',
        'نص',
      );
      expect(result.isLeft(), isTrue);
      result.fold((failure) => expect(failure, isA<Failure>()), (_) {});
    });
  });

  group('SummaryModel pin and tags', () {
    const base = SummaryModel(
      id: 'a',
      createdAtMs: 1,
      originalText: 'نص',
      points: ['نقطة'],
      explanation: 'شرح',
      keywords: ['كلمة'],
      originalWordCount: 10,
      summaryWordCount: 2,
    );

    test('JSON بيحافظ على التثبيت والوسوم', () {
      final restored = SummaryModel.fromJson(
        base.copyWith(pinned: true, tags: ['فيزياء']).toJson(),
      );
      expect(restored.pinned, isTrue);
      expect(restored.tags, ['فيزياء']);
    });

    test('JSON قديم من غير الحقول بيتحمل بقيم افتراضية', () {
      final json = base.toJson()
        ..remove('pinned')
        ..remove('tags');
      final restored = SummaryModel.fromJson(json);
      expect(restored.pinned, isFalse);
      expect(restored.tags, isEmpty);
    });

    test('trimmedForStorage بيحافظ على التثبيت والوسوم', () {
      final trimmed = base
          .copyWith(pinned: true, tags: ['x'])
          .trimmedForStorage();
      expect(trimmed.pinned, isTrue);
      expect(trimmed.tags, ['x']);
    });

    test('normalizeTag بيقص الطويل ويرفض الفاضي', () {
      expect(HistoryEntry.normalizeTag('   '), isNull);
      final long = HistoryEntry.normalizeTag('ا' * 60)!;
      expect(long.length, lessThanOrEqualTo(HistoryEntry.maxTagChars));
    });

    test('compareForDisplay بيقدّم المثبّت ثم الأحدث', () {
      final pinnedOld = base.copyWith(pinned: true);
      const newer = SummaryModel(
        id: 'b',
        createdAtMs: 99,
        originalText: 'x',
        points: [],
        explanation: '',
        keywords: [],
        originalWordCount: 1,
        summaryWordCount: 1,
      );
      final sorted = [newer, pinnedOld]..sort(HistoryEntry.compareForDisplay);
      expect(sorted.first.id, 'a');
    });
  });

  group('combineFileParts', () {
    const a = LoadedFilePart(
      name: 'a.txt',
      text: 'اول',
      isPdf: false,
      wordCount: 3,
    );
    const b = LoadedFilePart(
      name: 'b.pdf',
      text: 'تاني',
      isPdf: true,
      wordCount: 4,
      charLimitReached: true,
    );

    test('بيدمج النصوص والعدّادات والأسماء', () {
      final combined = FileTextServiceImpl.combineFileParts([
        a,
        b,
      ], skippedFiles: 2);
      expect(combined.text, contains('اول'));
      expect(combined.text, contains('تاني'));
      expect(combined.wordCount, 7);
      expect(combined.fileNames, ['a.txt', 'b.pdf']);
      expect(combined.skippedFiles, 2);
      expect(combined.charLimitReached, isTrue);
      expect(combined.isPdf, isFalse);
    });
  });

  group('AccessibilityCubit', () {
    test('القيم الافتراضية مطفية', () {
      final cubit = AccessibilityCubit(_FakeStorage());
      expect(cubit.state.largeText, isFalse);
      expect(cubit.state.highContrast, isFalse);
      expect(cubit.state.textScale, 1.0);
    });

    test('بيحفظ ويرجّع القيم', () async {
      final storage = _FakeStorage();
      final cubit = AccessibilityCubit(storage);
      await cubit.setLargeText(true);
      await cubit.setHighContrast(true);
      expect(storage.values[StorageKeys.largeText], isTrue);
      expect(storage.values[StorageKeys.highContrast], isTrue);
      expect(cubit.state.textScale, greaterThan(1.0));

      final fresh = AccessibilityCubit(storage);
      await fresh.ensureLoaded();
      expect(
        fresh.state,
        const AccessibilityState(largeText: true, highContrast: true),
      );
    });
  });

  group('ContrastTheme', () {
    test('مطفي بيرجع نفس الثيم', () {
      final base = ThemeData.light();
      expect(
        identical(ContrastTheme.apply(base, enabled: false), base),
        isTrue,
      );
    });

    test('الفاتح أسود على أبيض والغامق العكس', () {
      final light = ContrastTheme.apply(ThemeData.light(), enabled: true);
      final dark = ContrastTheme.apply(ThemeData.dark(), enabled: true);
      expect(light.colorScheme.onSurface, Colors.black);
      expect(light.colorScheme.surface, Colors.white);
      expect(dark.colorScheme.onSurface, Colors.white);
      expect(dark.colorScheme.surface, Colors.black);
    });
  });
}
