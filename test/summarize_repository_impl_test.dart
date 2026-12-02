import 'dart:typed_data';

import 'package:besbasa/core/errors/exceptions.dart';
import 'package:besbasa/core/errors/failures.dart';
import 'package:besbasa/core/services/file_text_service.dart';
import 'package:besbasa/core/services/ocr/text_recognition_service.dart';
import 'package:besbasa/features/summarize/data/repositories/summarize_repository_impl.dart';
import 'package:camera/camera.dart';
import 'package:flutter_test/flutter_test.dart';

const _longArabicText =
    'نهر النيل هو أطول نهر في العالم ويمر عبر إحدى عشرة دولة أفريقية '
    'قبل أن يصل إلى البحر المتوسط. يعتمد مصر والسودان على مياه النيل في '
    'الزراعة والشرب بشكل شبه كامل. السد العالي في أسوان يحمي مصر من '
    'الفيضانات ويخزن المياه للزراعة الصيفية. الدلتا شمال مصر هي أخصب '
    'أراضي الزراعة بسبب طمي النيل العريق عبر آلاف السنين.';

class _StubFileTextService implements FileTextService {
  _StubFileTextService(this.onPick);

  final Future<FileLoadResult> Function() onPick;

  @override
  Future<FileLoadResult> pickAndReadFile() => onPick();
}

class _StubRecognition implements TextRecognitionService {
  _StubRecognition(this.onRecognize);

  final Future<String> Function(int call) onRecognize;

  var calls = 0;

  @override
  Future<String> recognizeText(XFile image, {bool mirrored = false}) {
    calls++;
    return onRecognize(calls);
  }
}

SummarizeRepositoryImpl _repository({
  required TextRecognitionService recognition,
  Future<FileLoadResult> Function()? onPick,
  List<Uint8List> pages = const [],
}) {
  return SummarizeRepositoryImpl(
    fileTextService: _StubFileTextService(
      onPick ??
          () async =>
              const FileLoadResult(text: '', isPdf: false, wordCount: 0),
    ),
    recognitionService: recognition,
    renderPdfPages: (bytes, {required onPage}) async {
      for (var i = 0; i < pages.length; i++) {
        await onPage(pages[i], i, pages.length);
      }
    },
    prepareOcrImageFile: (bytes, name) async =>
        XFile.fromData(bytes, name: name),
    disposeOcrImageFile: (file) async {},
  );
}

void main() {
  group('SummarizeRepositoryImpl.summarize', () {
    test('النص القصير بيرجع InputTooShortFailure', () async {
      final repository = _repository(
        recognition: _StubRecognition((_) async => ''),
      );

      final result = await repository.summarize('كلمتين بس.');

      expect(result.isLeft(), isTrue);
      result.fold(
        (failure) => expect(failure, isA<InputTooShortFailure>()),
        (_) => fail('كان المفروض يفشل'),
      );
    });

    test('النص الطويل بيرجع ملخص بنقاط', () async {
      final repository = _repository(
        recognition: _StubRecognition((_) async => ''),
      );

      final result = await repository.summarize(_longArabicText);

      expect(result.isRight(), isTrue);
      result.fold((_) => fail('كان المفروض ينجح'), (summary) {
        expect(summary.result.points, isNotEmpty);
        expect(summary.originalText, _longArabicText.trim());
        expect(summary.id, isNotEmpty);
      });
    });
  });

  group('SummarizeRepositoryImpl.extractFromFile', () {
    Future<Failure?> failureFor(Object error) async {
      final repository = _repository(
        recognition: _StubRecognition((_) async => ''),
        onPick: () async => throw error,
      );
      final result = await repository.extractFromFile();
      return result.fold((failure) => failure, (_) => null);
    }

    test('بيربط كل استثناء بالفشل المناسب', () async {
      expect(
        await failureFor(const InvalidFileException()),
        isA<InvalidFileFailure>(),
      );
      expect(
        await failureFor(const FilePickCancelledException()),
        isA<FilePickCancelledFailure>(),
      );
      expect(
        await failureFor(const FileTooLargeException()),
        isA<FileTooLargeFailure>(),
      );
      expect(
        await failureFor(const PdfOpenException('broken')),
        isA<PdfOpenFailure>(),
      );
      expect(await failureFor(StateError('weird')), isA<UnexpectedFailure>());
    });
  });

  group('SummarizeRepositoryImpl.ocrScannedPdf', () {
    test('صفحة بتفشل مش بتوقف باقي الصفحات', () async {
      final recognition = _StubRecognition((call) async {
        if (call == 2) throw const RecognitionException('page 2');
        return 'نص الصفحة $call';
      });
      final progress = <double>[];
      final repository = _repository(
        recognition: recognition,
        pages: [Uint8List(1), Uint8List(1), Uint8List(1)],
      );

      final result = await repository.ocrScannedPdf(
        Uint8List(1),
        onProgress: progress.add,
      );

      expect(result.isRight(), isTrue);
      result.fold((_) => fail('كان المفروض ينجح بجزء من الصفحات'), (text) {
        expect(text, contains('نص الصفحة 1'));
        expect(text, contains('نص الصفحة 3'));
        expect(text, isNot(contains('نص الصفحة 2')));
      });
      expect(progress.last, closeTo(1.0, 0.0001));
    });

    test('كل الصفحات فاشلة بيرجع RecognitionFailure', () async {
      final recognition = _StubRecognition(
        (_) async => throw const RecognitionException('boom'),
      );
      final repository = _repository(
        recognition: recognition,
        pages: [Uint8List(1), Uint8List(1)],
      );

      final result = await repository.ocrScannedPdf(
        Uint8List(1),
        onProgress: (_) {},
      );

      expect(result.isLeft(), isTrue);
      result.fold(
        (failure) => expect(failure, isA<RecognitionFailure>()),
        (_) => fail('كان المفروض يفشل'),
      );
    });

    test('ملف من غير صفحات بيرجع NoTextFoundFailure', () async {
      final repository = _repository(
        recognition: _StubRecognition((_) async => 'نص'),
      );

      final result = await repository.ocrScannedPdf(
        Uint8List(1),
        onProgress: (_) {},
      );

      expect(result.isLeft(), isTrue);
      result.fold(
        (failure) => expect(failure, isA<NoTextFoundFailure>()),
        (_) => fail('كان المفروض يفشل'),
      );
    });
  });
}
