import 'package:besbasa/core/errors/failures.dart';
import 'package:besbasa/core/services/share_service.dart';
import 'package:besbasa/core/services/text_to_speech_service.dart';
import 'package:besbasa/core/summarizer/extractive_summarizer.dart';
import 'package:besbasa/features/history/data/models/summary_model.dart';
import 'package:besbasa/features/history/domain/usecases/history_usecases.dart';
import 'package:besbasa/features/summarize/domain/entities/summary.dart';
import 'package:besbasa/features/summarize/domain/usecases/summarize_usecases.dart';
import 'package:besbasa/features/summarize/presentation/cubit/summarize_cubit.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockSpeech extends Mock implements TextToSpeechService {}

class _MockShare extends Mock implements ShareService {}

class _MockSummarize extends Mock implements SummarizeTextUseCase {}

class _MockFile extends Mock implements ExtractTextFromFileUseCase {}

class _MockImage extends Mock implements ExtractTextFromImageUseCase {}

class _MockPick extends Mock implements PickImageUseCase {}

class _MockOcr extends Mock implements ExtractOcrFromScannedPdfUseCase {}

class _MockSave extends Mock implements SaveSummaryUseCase {}

class _MockLatest extends Mock implements GetLatestSummaryUseCase {}

class _MockExport extends Mock implements ExportSummaryTextUseCase {}

class _FakeModel extends Fake implements SummaryModel {}

const _text =
    'نهر النيل هو أطول نهر في العالم ويمر عبر عدة دول قبل أن يصل إلى البحر '
    'المتوسط. تعتمد مصر على مياه النيل في الزراعة والشرب بشكل شبه كامل. '
    'السد العالي في أسوان يحمي مصر من الفيضانات ويخزن المياه كل سنة. ';

void main() {
  late _MockSummarize summarize;
  late _MockExport export;

  setUpAll(() {
    registerFallbackValue(SummaryLength.medium);
    registerFallbackValue(_FakeModel());
  });

  SummarizeCubit build() => SummarizeCubit(
    summarizeUseCase: summarize,
    extractFromFileUseCase: _MockFile(),
    extractFromImageUseCase: _MockImage(),
    pickImageUseCase: _MockPick(),
    ocrScannedPdfUseCase: _MockOcr(),
    saveSummaryUseCase: _MockSave(),
    getLatestSummaryUseCase: _MockLatest(),
    exportSummaryTextUseCase: export,
    speechService: _MockSpeech(),
    shareService: _MockShare(),
  );

  setUp(() {
    summarize = _MockSummarize();
    export = _MockExport();
  });

  test('setSummaryLength بيغيّر الطول', () {
    final cubit = build();
    expect(cubit.state.summaryLength, SummaryLength.medium);
    cubit.setSummaryLength(SummaryLength.short);
    expect(cubit.state.summaryLength, SummaryLength.short);
  });

  test('summarize بيمرّر الطول المختار لليوز كيس', () async {
    final cubit = build();
    when(() => summarize.call(any(), length: any(named: 'length'))).thenAnswer(
      (_) async => const Left<Failure, Summary>(UnexpectedFailure('x')),
    );
    cubit
      ..setSummaryLength(SummaryLength.detailed)
      ..setInput(_text * 3);
    await cubit.summarize();
    verify(
      () => summarize.call(any(), length: SummaryLength.detailed),
    ).called(1);
  });

  test('exportSummaryText نجح: إشعار exported', () async {
    when(
      () => export.call(any(), any()),
    ).thenAnswer((_) async => const Right<Failure, bool>(true));
    final cubit = build();
    await cubit.exportSummaryText('نص الملخص');
    expect(cubit.state.notice, 'exported');
  });

  test('exportSummaryText فشل: إشعار exportFailed', () async {
    when(() => export.call(any(), any())).thenAnswer(
      (_) async => const Left<Failure, bool>(UnexpectedFailure('x')),
    );
    final cubit = build();
    await cubit.exportSummaryText('نص الملخص');
    expect(cubit.state.notice, 'exportFailed');
  });

  test('exportSummaryText لما المستخدم يلغي: مفيش إشعار', () async {
    when(
      () => export.call(any(), any()),
    ).thenAnswer((_) async => const Right<Failure, bool>(false));
    final cubit = build();
    await cubit.exportSummaryText('نص الملخص');
    expect(cubit.state.notice, isNull);
  });

  test('exportSummaryText بنص فاضي مبينادّيش الخدمة', () async {
    final cubit = build();
    await cubit.exportSummaryText('   ');
    verifyNever(() => export.call(any(), any()));
  });
}
