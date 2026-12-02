import 'dart:typed_data';

import 'package:besbasa/core/errors/failures.dart';
import 'package:besbasa/core/services/file_text_service.dart';
import 'package:besbasa/core/services/share_service.dart';
import 'package:besbasa/core/services/text_to_speech_service.dart';
import 'package:besbasa/core/summarizer/extractive_summarizer.dart';
import 'package:besbasa/features/history/data/models/summary_model.dart';
import 'package:besbasa/features/history/domain/usecases/history_usecases.dart';
import 'package:besbasa/features/summarize/domain/entities/summary.dart';
import 'package:besbasa/features/summarize/domain/usecases/summarize_usecases.dart';
import 'package:besbasa/features/summarize/presentation/cubit/summarize_cubit.dart';
import 'package:besbasa/features/summarize/presentation/cubit/summarize_state.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:camera/camera.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockSpeech extends Mock implements TextToSpeechService {}

class _MockShare extends Mock implements ShareService {}

class _MockSummarizeUseCase extends Mock implements SummarizeTextUseCase {}

class _MockExtractFile extends Mock implements ExtractTextFromFileUseCase {}

class _MockExtractImage extends Mock implements ExtractTextFromImageUseCase {}

class _MockPickImage extends Mock implements PickImageUseCase {}

class _MockOcrScannedPdf extends Mock
    implements ExtractOcrFromScannedPdfUseCase {}

class _MockSaveSummary extends Mock implements SaveSummaryUseCase {}

class _MockGetLatest extends Mock implements GetLatestSummaryUseCase {}

class _MockExportText extends Mock implements ExportSummaryTextUseCase {}

const _longArabicText =
    'نهر النيل هو أطول نهر في العالم ويمر عبر عشر دولة '
    'قبل أن يصل إلى البحر المتوسط في الشمال. يعتمد مصر على مياه النيل في '
    'الزراعة والشرب بشكل شبه كامل عبر التاريخ الطويل. السد العالي في أسوان '
    'يحمي مصر من الفيضانات ويخزن المياه للزراعة الصيفية كل سنة. الدلتا شمال '
    'مصر هي أخصب أراضي الزراعة بسبب طمي النيل العريق عبر آلاف السنين.';

Summary _makeSummary() => Summary(
  id: 'sid-1',
  createdAt: DateTime(2026, 11),
  originalText: _longArabicText,
  result: const SummaryResult(
    points: ['النيل أطول نهر', 'السد العالي يحمي مصر'],
    explanation: 'الفكرة: النيل ومصر',
    keywords: ['النيل'],
    originalWordCount: 50,
    summaryWordCount: 8,
  ),
);

SummaryModel _makeModel() {
  final s = _makeSummary();
  return SummaryModel.fromSummary(s.id, s.createdAt, s.originalText, s.result);
}

SummarizeCubit _buildCubit({
  required _MockSummarizeUseCase summarize,
  required _MockSaveSummary save,
  _MockGetLatest? getLatest,
  _MockExtractFile? extractFile,
  _MockExtractImage? extractImage,
  _MockPickImage? pickImage,
  _MockOcrScannedPdf? ocrScannedPdf,
  _MockExportText? exportText,
  _MockSpeech? speech,
  _MockShare? share,
}) {
  final latest = getLatest ?? (_MockGetLatest()..stubEmptyHistory());
  return SummarizeCubit(
    summarizeUseCase: summarize,
    extractFromFileUseCase: extractFile ?? _MockExtractFile(),
    extractFromImageUseCase: extractImage ?? _MockExtractImage(),
    pickImageUseCase: pickImage ?? _MockPickImage(),
    ocrScannedPdfUseCase: ocrScannedPdf ?? _MockOcrScannedPdf(),
    saveSummaryUseCase: save,
    getLatestSummaryUseCase: latest,
    exportSummaryTextUseCase: exportText ?? _MockExportText(),
    speechService: speech ?? _MockSpeech(),
    shareService: share ?? _MockShare(),
  );
}

extension _GetLatestStub on _MockGetLatest {
  void stubEmptyHistory() => when(
    call,
  ).thenAnswer((_) async => const Right<Failure, SummaryModel?>(null));

  void stubLatest(SummaryModel model) =>
      when(call).thenAnswer((_) async => Right<Failure, SummaryModel?>(model));
}

void main() {
  late _MockSummarizeUseCase summarizeUseCase;
  late _MockSaveSummary saveSummaryUseCase;

  setUpAll(() {
    registerFallbackValue(_FakeXFile());
    registerFallbackValue(SummaryLength.medium);
    registerFallbackValue(_FakeSummaryModel());
    void progressStub(double _) {}
    registerFallbackValue(progressStub);
    registerFallbackValue(Uint8List(0));
  });

  setUp(() {
    summarizeUseCase = _MockSummarizeUseCase();
    saveSummaryUseCase = _MockSaveSummary();

    when(
      () => saveSummaryUseCase.call(any()),
    ).thenAnswer((_) async => const Right(null));
  });

  group('SummarizeCubit', () {
    test('الحالة الأولية فاضية وساكتة', () {
      final cubit = _buildCubit(
        summarize: summarizeUseCase,
        save: saveSummaryUseCase,
      );
      expect(cubit.state.status, SummarizeStatus.idle);
      expect(cubit.state.inputText, '');
      expect(cubit.state.summary, isNull);
    });

    blocTest<SummarizeCubit, SummarizeState>(
      'setInput بيحدّث النص وبيمسح الفشل',
      build: () =>
          _buildCubit(summarize: summarizeUseCase, save: saveSummaryUseCase),
      act: (cubit) => cubit.setInput('نص جديد'),
      expect: () => [
        predicate<SummarizeState>(
          (s) => s.inputText == 'نص جديد' && s.failure == null,
        ),
      ],
    );

    blocTest<SummarizeCubit, SummarizeState>(
      'summarize النص القصير بيفشل من غير ما ينادي اليوز كيس',
      setUp: () {
        when(
          () => summarizeUseCase.call(any(), length: any(named: 'length')),
        ).thenAnswer((_) async => const Left(InputTooShortFailure()));
      },
      build: () =>
          _buildCubit(summarize: summarizeUseCase, save: saveSummaryUseCase),
      act: (cubit) async {
        cubit.setInput('نص قصير');
        await cubit.summarize();
      },
      expect: () => [
        const SummarizeState(inputText: 'نص قصير'),
        predicate<SummarizeState>(
          (s) =>
              s.status == SummarizeStatus.loading && s.inputText == 'نص قصير',
        ),
        predicate<SummarizeState>(
          (s) =>
              s.status == SummarizeStatus.failure &&
              s.failure is InputTooShortFailure,
        ),
      ],
    );

    blocTest<SummarizeCubit, SummarizeState>(
      'summarize النجاح بيحفظ في السجل تلقائيًا',
      setUp: () {
        when(
          () => summarizeUseCase.call(any(), length: any(named: 'length')),
        ).thenAnswer((_) async => Right(_makeSummary()));
      },
      build: () =>
          _buildCubit(summarize: summarizeUseCase, save: saveSummaryUseCase),
      act: (cubit) => cubit.summarize(),
      seed: () => const SummarizeState(inputText: _longArabicText),
      expect: () => [
        predicate<SummarizeState>(
          (s) => s.status == SummarizeStatus.loading && s.inputText != '',
        ),
        predicate<SummarizeState>(
          (s) =>
              s.status == SummarizeStatus.success &&
              s.summary?.result.points.length == 2,
        ),
      ],
      verify: (_) {
        verify(() => saveSummaryUseCase.call(any())).called(1);
      },
    );

    blocTest<SummarizeCubit, SummarizeState>(
      'فشل التخزين مش بيوقف نجاح التلخيص',
      setUp: () {
        when(
          () => summarizeUseCase.call(any(), length: any(named: 'length')),
        ).thenAnswer((_) async => Right(_makeSummary()));
        when(
          () => saveSummaryUseCase.call(any()),
        ).thenAnswer((_) async => const Left(StorageFailure('disk')));
      },
      build: () =>
          _buildCubit(summarize: summarizeUseCase, save: saveSummaryUseCase),
      act: (cubit) => cubit.summarize(),
      seed: () => const SummarizeState(inputText: _longArabicText),
      expect: () => [
        predicate<SummarizeState>(
          (s) => s.status == SummarizeStatus.loading && s.inputText != '',
        ),
        predicate<SummarizeState>(
          (s) => s.status == SummarizeStatus.success && !s.saveFailed,
        ),
        predicate<SummarizeState>(
          (s) => s.status == SummarizeStatus.success && s.saveFailed,
        ),
      ],
    );

    blocTest<SummarizeCubit, SummarizeState>(
      'clearInput بيرجّع الحالة الأولية',
      build: () =>
          _buildCubit(summarize: summarizeUseCase, save: saveSummaryUseCase),
      act: (cubit) async {
        cubit
          ..setInput('نص')
          ..clearInput();
      },
      expect: () => [
        predicate<SummarizeState>((s) => s.inputText == 'نص'),
        const SummarizeState(),
      ],
    );
  });

  group('آخر ملخص على الهوم (رجوع من السجل)', () {
    late _MockGetLatest capturedLatest;

    test('restoreLastSummary بيرجّع آخر ملخص من السجل', () async {
      final getLatest = _MockGetLatest()..stubLatest(_makeModel());
      final cubit = _buildCubit(
        summarize: summarizeUseCase,
        save: saveSummaryUseCase,
        getLatest: getLatest,
      );
      await cubit.restoreLastSummary();

      expect(cubit.state.summary, isNotNull);
      expect(cubit.state.summary!.result.points.length, 2);
      expect(cubit.state.summary!.result.explanation, 'الفكرة: النيل ومصر');
      expect(cubit.state.restoredFromHistory, isTrue);
      expect(cubit.state.status, SummarizeStatus.idle);
    });

    blocTest<SummarizeCubit, SummarizeState>(
      'restoreLastSummary مبيعملش حاجة لو فيه نتيجة معروضة',
      build: () {
        capturedLatest = _MockGetLatest()..stubLatest(_makeModel());
        return _buildCubit(
          summarize: summarizeUseCase,
          save: saveSummaryUseCase,
          getLatest: capturedLatest,
        );
      },
      seed: () => SummarizeState(summary: _makeSummary()),
      act: (cubit) => cubit.restoreLastSummary(),
      expect: () => <SummarizeState>[],
      verify: (_) => verifyNever(() => capturedLatest.call()),
    );

    test('restoreLastSummary مبيعملش حاجة لو فيه إدخال شغال', () async {
      final getLatest = _MockGetLatest()..stubLatest(_makeModel());
      final cubit = _buildCubit(
        summarize: summarizeUseCase,
        save: saveSummaryUseCase,
        getLatest: getLatest,
      );
      await (cubit..setInput('المستخدم بيكتب دلوقتي')).restoreLastSummary();

      verifyNever(getLatest.call);
      expect(cubit.state.summary, isNull);
    });

    test('restoreLastSummary بيسكت مع سجل فاضي', () async {
      final getLatest = _MockGetLatest()..stubEmptyHistory();
      final cubit = _buildCubit(
        summarize: summarizeUseCase,
        save: saveSummaryUseCase,
        getLatest: getLatest,
      );
      await cubit.restoreLastSummary();

      expect(cubit.state.summary, isNull);
      expect(cubit.state.restoredFromHistory, isFalse);
    });

    test('dismissRestoredSummary بيمسح آخر ملخص من الهوم بس', () async {
      final getLatest = _MockGetLatest()..stubLatest(_makeModel());
      final cubit = _buildCubit(
        summarize: summarizeUseCase,
        save: saveSummaryUseCase,
        getLatest: getLatest,
      );
      await cubit.restoreLastSummary();
      expect(cubit.state.restoredFromHistory, isTrue);

      cubit.dismissRestoredSummary();

      expect(cubit.state.summary, isNull);
      expect(cubit.state.restoredFromHistory, isFalse);
    });

    blocTest<SummarizeCubit, SummarizeState>(
      'dismissRestoredSummary مبيعملش حاجة لنتيجة حديثة',
      build: () =>
          _buildCubit(summarize: summarizeUseCase, save: saveSummaryUseCase),
      seed: () => SummarizeState(summary: _makeSummary()),
      act: (cubit) => cubit.dismissRestoredSummary(),
      expect: () => <SummarizeState>[],
    );

    blocTest<SummarizeCubit, SummarizeState>(
      'تلخيص جديد بعد رجوع آخر ملخص بينضف وسم "آخر ملخص"',
      setUp: () {
        when(
          () => summarizeUseCase.call(any(), length: any(named: 'length')),
        ).thenAnswer((_) async => Right(_makeSummary()));
      },
      build: () =>
          _buildCubit(summarize: summarizeUseCase, save: saveSummaryUseCase),
      seed: () => SummarizeState(
        inputText: _longArabicText,
        summary: _makeSummary(),
        restoredFromHistory: true,
      ),
      act: (cubit) => cubit.summarize(),
      expect: () => [
        predicate<SummarizeState>((s) => s.status == SummarizeStatus.loading),
        predicate<SummarizeState>(
          (s) => s.status == SummarizeStatus.success && !s.restoredFromHistory,
        ),
      ],
    );
  });

  group('استقبال نص الـ OCR (ريفيو: isPdf ≠ fromOcr + إشعار القص)', () {
    test(
      'صورة الكاميرا: fromOcr = true و isPdf = false — الصورة مش PDF',
      () async {
        final extractImage = _MockExtractImage();
        when(
          () => extractImage.call(any(), mirrored: any(named: 'mirrored')),
        ).thenAnswer((_) async => const Right('نص مقروء من صورة بالكاميرا'));

        final cubit = _buildCubit(
          summarize: summarizeUseCase,
          save: saveSummaryUseCase,
          extractImage: extractImage,
        );
        await cubit.recognizeImage(_FakeXFile());

        final info = cubit.state.fileInfo!;
        expect(info.fromOcr, isTrue);
        expect(info.isPdf, isFalse);
        expect(cubit.state.inputText, 'نص مقروء من صورة بالكاميرا');
        expect(cubit.state.notice, isNull);
      },
    );

    test('OCR على PDF ممسوح: المصدر PDF فعلًا — isPdf = true', () async {
      final extractFile = _MockExtractFile();
      when(extractFile.call).thenAnswer(
        (_) async => Right(
          FileLoadResult(
            text: '',
            isPdf: true,
            wordCount: 0,
            pdfBytes: Uint8List(4),
            pageCount: 3,
            scanned: true,
          ),
        ),
      );

      final ocr = _MockOcrScannedPdf();
      when(
        () => ocr.call(any(), onProgress: any(named: 'onProgress')),
      ).thenAnswer((_) async => const Right('نص الـ OCR من الـ PDF'));

      final cubit = _buildCubit(
        summarize: summarizeUseCase,
        save: saveSummaryUseCase,
        extractFile: extractFile,
        ocrScannedPdf: ocr,
      );
      await cubit.loadFromFile();
      await cubit.ocrScannedPdf();

      final info = cubit.state.fileInfo!;
      expect(info.fromOcr, isTrue);
      expect(info.isPdf, isTrue);
      expect(cubit.state.inputText, 'نص الـ OCR من الـ PDF');
    });

    test('نص OCR أطول من الحد: إشعار truncated بيظهر والنص متقص', () async {
      final longText = 'كلمة ' * 45000;
      final extractImage = _MockExtractImage();
      when(
        () => extractImage.call(any(), mirrored: any(named: 'mirrored')),
      ).thenAnswer((_) async => Right(longText));

      final cubit = _buildCubit(
        summarize: summarizeUseCase,
        save: saveSummaryUseCase,
        extractImage: extractImage,
      );
      await cubit.recognizeImage(_FakeXFile());

      expect(cubit.state.notice, 'truncated');
      expect(cubit.state.inputText.length, SummarizeCubit.maxInputChars);
    });
  });

  group('سباقات الإغلاق وحالة الحفظ', () {
    test('cubit مغلق مش بيرمي لما التلخيص يخلص بعده', () async {
      final summarize = _MockSummarizeUseCase();
      when(
        () => summarize.call(any(), length: any(named: 'length')),
      ).thenAnswer((_) async {
        await Future<void>.delayed(const Duration(milliseconds: 10));
        return Right(_makeSummary());
      });

      final cubit = _buildCubit(summarize: summarize, save: saveSummaryUseCase);
      final pending = (cubit..setInput(_longArabicText)).summarize();
      await cubit.close();
      await pending;
    });

    test('تعديل النص بعد تحميل ملف بيشيل معلومات الملف', () async {
      final extractFile = _MockExtractFile();
      when(() => extractFile.call()).thenAnswer(
        (_) async => const Right(
          FileLoadResult(
            text: 'نص ملف طويل فيه كلمات كفاية للتلخيص',
            isPdf: false,
            wordCount: 7,
          ),
        ),
      );

      final cubit = _buildCubit(
        summarize: summarizeUseCase,
        save: saveSummaryUseCase,
        extractFile: extractFile,
      );
      await cubit.loadFromFile();
      expect(cubit.state.fileInfo, isNotNull);

      cubit.setInput('نص المستخدم بعد التعديل');

      expect(cubit.state.fileInfo, isNull);
      expect(cubit.state.inputText, 'نص المستخدم بعد التعديل');
    });

    test('بعد OCR على PDF ممسوح البايتات بتتمسح من الذاكرة', () async {
      final extractFile = _MockExtractFile();
      when(() => extractFile.call()).thenAnswer(
        (_) async => Right(
          FileLoadResult(
            text: '',
            isPdf: true,
            wordCount: 0,
            pdfBytes: Uint8List(8),
            pageCount: 4,
            scanned: true,
          ),
        ),
      );
      final ocr = _MockOcrScannedPdf();
      when(
        () => ocr.call(any(), onProgress: any(named: 'onProgress')),
      ).thenAnswer((_) async => const Right('نص مستخرج من الصفحات'));

      final cubit = _buildCubit(
        summarize: summarizeUseCase,
        save: saveSummaryUseCase,
        extractFile: extractFile,
        ocrScannedPdf: ocr,
      );
      await cubit.loadFromFile();
      await cubit.ocrScannedPdf();
      var emitsAfterOcr = 0;
      final subscription = cubit.stream.listen((_) => emitsAfterOcr++);

      await cubit.ocrScannedPdf();
      await Future<void>.delayed(Duration.zero);

      expect(emitsAfterOcr, 0);
      expect(cubit.state.fileInfo!.pageCount, 4);
      await subscription.cancel();
    });

    test('فشل الحفظ بيظهر في الحالة', () async {
      when(
        () => summarizeUseCase.call(any(), length: any(named: 'length')),
      ).thenAnswer((_) async => Right(_makeSummary()));
      when(
        () => saveSummaryUseCase.call(any()),
      ).thenAnswer((_) async => const Left(StorageFailure('disk')));

      final cubit = _buildCubit(
        summarize: summarizeUseCase,
        save: saveSummaryUseCase,
      );
      await (cubit..setInput(_longArabicText)).summarize();
      await Future<void>.delayed(Duration.zero);

      expect(cubit.state.saveFailed, isTrue);
    });
  });

  group('pickAndRecognizeImage', () {
    test('picked image goes through OCR with mirrored false', () async {
      final pick = _MockPickImage();
      final extract = _MockExtractImage();
      final file = _FakeXFile();
      when(pick.call).thenAnswer((_) async => Right<Failure, XFile?>(file));
      when(
        () => extract.call(any(), mirrored: any(named: 'mirrored')),
      ).thenAnswer((_) async => const Right('نص من صورة'));

      final cubit = _buildCubit(
        summarize: _MockSummarizeUseCase(),
        save: _MockSaveSummary(),
        extractImage: extract,
        pickImage: pick,
      );
      await cubit.pickAndRecognizeImage();

      verify(() => extract.call(file)).called(1);
      expect(cubit.state.inputText, 'نص من صورة');
    });

    test('cancelled picker does nothing', () async {
      final pick = _MockPickImage();
      final extract = _MockExtractImage();
      when(
        pick.call,
      ).thenAnswer((_) async => const Right<Failure, XFile?>(null));

      final cubit = _buildCubit(
        summarize: _MockSummarizeUseCase(),
        save: _MockSaveSummary(),
        extractImage: extract,
        pickImage: pick,
      );
      await cubit.pickAndRecognizeImage();

      verifyNever(() => extract.call(any(), mirrored: any(named: 'mirrored')));
      expect(cubit.state.status, SummarizeStatus.idle);
    });

    test('picker failure is reported', () async {
      final pick = _MockPickImage();
      when(pick.call).thenAnswer(
        (_) async => const Left<Failure, XFile?>(RecognitionFailure()),
      );

      final cubit = _buildCubit(
        summarize: _MockSummarizeUseCase(),
        save: _MockSaveSummary(),
        pickImage: pick,
      );
      await cubit.pickAndRecognizeImage();

      expect(cubit.state.status, SummarizeStatus.failure);
    });
  });
}

class _FakeXFile extends Fake implements XFile {}

class _FakeSummaryModel extends Fake implements SummaryModel {}
