import 'package:besbasa/core/services/share_service.dart';
import 'package:besbasa/core/services/text_to_speech_service.dart';
import 'package:besbasa/features/history/domain/usecases/history_usecases.dart';
import 'package:besbasa/features/summarize/domain/usecases/summarize_usecases.dart';
import 'package:besbasa/features/summarize/presentation/cubit/summarize_cubit.dart';
import 'package:besbasa/features/summarize/presentation/cubit/summarize_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _Speech extends Mock implements TextToSpeechService {}

class _Share extends Mock implements ShareService {}

class _Summarize extends Mock implements SummarizeTextUseCase {}

class _File extends Mock implements ExtractTextFromFileUseCase {}

class _Image extends Mock implements ExtractTextFromImageUseCase {}

class _Pick extends Mock implements PickImageUseCase {}

class _Ocr extends Mock implements ExtractOcrFromScannedPdfUseCase {}

class _Save extends Mock implements SaveSummaryUseCase {}

class _Latest extends Mock implements GetLatestSummaryUseCase {}

class _Export extends Mock implements ExportSummaryTextUseCase {}

void main() {
  late _Speech speech;
  late _Share share;
  late SummarizeCubit cubit;

  setUp(() {
    speech = _Speech();
    share = _Share();
    cubit = SummarizeCubit(
      summarizeUseCase: _Summarize(),
      extractFromFileUseCase: _File(),
      extractFromImageUseCase: _Image(),
      pickImageUseCase: _Pick(),
      ocrScannedPdfUseCase: _Ocr(),
      saveSummaryUseCase: _Save(),
      getLatestSummaryUseCase: _Latest(),
      exportSummaryTextUseCase: _Export(),
      speechService: speech,
      shareService: share,
    );
    when(() => speech.stop()).thenAnswer((_) async {});
  });

  tearDown(() => cubit.close());

  test('speakSummary بيشغّل الصوت وبيرجع speaking=false بعد ما يخلص', () async {
    when(
      () => speech.speak(any(), language: any(named: 'language')),
    ).thenAnswer((_) async => true);

    final states = <bool>[];
    final sub = cubit.stream.listen((s) => states.add(s.speaking));
    await cubit.speakSummary('نص', language: 'ar');
    await pumpEventQueue();
    await sub.cancel();

    expect(states, [true, false]);
    expect(cubit.state.notice, isNull);
    verify(() => speech.speak('نص', language: 'ar')).called(1);
  });

  test('speakSummary بيطلّع إشعار لو مفيش صوت للغة', () async {
    when(
      () => speech.speak(any(), language: any(named: 'language')),
    ).thenAnswer((_) async => false);

    await cubit.speakSummary('text', language: 'en');

    expect(cubit.state.notice, 'voiceUnavailable');
    expect(cubit.state.speaking, isFalse);
  });

  test('speakSummary بيتعامل مع الخطأ', () async {
    when(
      () => speech.speak(any(), language: any(named: 'language')),
    ).thenThrow(Exception('x'));

    await cubit.speakSummary('text', language: 'en');

    expect(cubit.state.notice, 'voiceUnavailable');
    expect(cubit.state.speaking, isFalse);
  });

  test('speakSummary بيتجاهل النص الفاضي', () async {
    await cubit.speakSummary('   ', language: 'ar');

    verifyNever(() => speech.speak(any(), language: any(named: 'language')));
  });

  test('stopSpeaking بيوقّف الصوت', () async {
    await cubit.stopSpeaking();

    verify(() => speech.stop()).called(1);
    expect(cubit.state.speaking, isFalse);
  });

  test('shareSummary بيشارك النص', () async {
    when(
      () => share.shareText(any(), subject: any(named: 'subject')),
    ).thenAnswer((_) async {});

    await cubit.shareSummary('ملخص', subject: 'سامري اب');

    verify(() => share.shareText('ملخص', subject: 'سامري اب')).called(1);
    expect(cubit.state.notice, isNull);
  });

  test('shareSummary بيطلّع إشعار لو فشلت المشاركة', () async {
    when(
      () => share.shareText(any(), subject: any(named: 'subject')),
    ).thenThrow(Exception('x'));

    await cubit.shareSummary('ملخص');

    expect(cubit.state.notice, 'shareFailed');
  });

  test('الحالة الافتراضية speaking=false', () {
    expect(const SummarizeState().speaking, isFalse);
  });
}
