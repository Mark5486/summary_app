import 'package:camera/camera.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter/foundation.dart' hide Summary;
import 'package:uuid/uuid.dart';

import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/services/file_text_service.dart';
import '../../../../core/services/ocr/text_recognition_service.dart';
import '../../../../core/services/pdf/ocr_image_helper.dart';
import '../../../../core/services/pdf/pdf_text_cleaning.dart';
import '../../../../core/services/pdf/pdf_text_service.dart';
import '../../../../core/summarizer/extractive_summarizer.dart';
import '../../domain/entities/summary.dart';
import '../../domain/repositories/summarize_repository.dart';

SummaryResult _runSummarize((String, SummaryLength) message) =>
    ExtractiveSummarizer.summarize(message.$1, length: message.$2);

typedef PdfPageRenderer =
    Future<void> Function(
      Uint8List bytes, {
      required Future<void> Function(Uint8List png, int index, int total)
      onPage,
    });

typedef OcrImagePreparer = Future<XFile> Function(Uint8List bytes, String name);

typedef OcrImageDisposer = Future<void> Function(XFile file);

class SummarizeRepositoryImpl implements SummarizeRepository {
  final FileTextService fileTextService;
  final TextRecognitionService recognitionService;
  final PdfPageRenderer? renderPdfPages;
  final OcrImagePreparer? prepareOcrImageFile;
  final OcrImageDisposer? disposeOcrImageFile;

  const SummarizeRepositoryImpl({
    required this.fileTextService,
    required this.recognitionService,
    this.renderPdfPages,
    this.prepareOcrImageFile,
    this.disposeOcrImageFile,
  });

  @override
  Future<Either<Failure, Summary>> summarize(
    String text, {
    SummaryLength length = SummaryLength.medium,
  }) async {
    try {
      final result = await compute(_runSummarize, (text, length));

      return Right(
        Summary(
          id: const Uuid().v4(),
          createdAt: DateTime.now(),
          originalText: text.trim(),
          result: result,
        ),
      );
    } on InputTooShortException {
      return const Left(InputTooShortFailure());
    } catch (error) {
      return Left(UnexpectedFailure(error.toString()));
    }
  }

  @override
  Future<Either<Failure, FileLoadResult>> extractFromFile() async {
    try {
      final result = await fileTextService.pickAndReadFile();
      return Right(result);
    } on FilePickCancelledException {
      return const Left(FilePickCancelledFailure());
    } on InvalidFileException {
      return const Left(InvalidFileFailure());
    } on FileTooLargeException {
      return const Left(FileTooLargeFailure());
    } on PdfOpenException {
      return const Left(PdfOpenFailure());
    } catch (error) {
      return Left(UnexpectedFailure(error.toString()));
    }
  }

  @override
  Future<Either<Failure, String>> extractFromImage(
    XFile image, {
    bool mirrored = false,
  }) async {
    try {
      final text = await recognitionService.recognizeText(
        image,
        mirrored: mirrored,
      );
      return Right(text);
    } on NoTextFoundException {
      return const Left(NoTextFoundFailure());
    } on RecognitionException catch (error) {
      return Left(RecognitionFailure(error.detail));
    } catch (error) {
      return Left(UnexpectedFailure(error.toString()));
    }
  }

  @override
  Future<Either<Failure, String>> ocrScannedPdf(
    Uint8List pdfBytes, {
    required void Function(double progress) onProgress,
  }) async {
    try {
      final render = renderPdfPages ?? PdfTextService.renderEachPageToPng;
      final prepare = prepareOcrImageFile ?? prepareOcrImage;
      final dispose = disposeOcrImageFile ?? disposeOcrImage;

      final buffer = StringBuffer();
      var recognizedPages = 0;
      var processedPages = 0;
      String? recognitionDetail;

      await render(
        pdfBytes,
        onPage: (png, index, total) async {
          final image = await prepare(png, 'page-${index + 1}.png');
          String? text;
          try {
            text = await recognitionService.recognizeText(image);
          } on NoTextFoundException {
            text = null;
          } on RecognitionException catch (error) {
            text = null;
            recognitionDetail = error.detail;
          } finally {
            await dispose(image);
          }
          if (text != null) {
            buffer
              ..write(text)
              ..writeln();
            recognizedPages++;
          }
          processedPages++;
          onProgress(processedPages / total);
        },
      );

      if (processedPages == 0) {
        return const Left(NoTextFoundFailure());
      }

      final combined = PdfTextCleaner.clean(buffer.toString());
      if (combined.isEmpty) {
        if (recognizedPages == 0 && recognitionDetail != null) {
          return Left(RecognitionFailure(recognitionDetail));
        }
        return const Left(NoTextFoundFailure());
      }
      return Right(combined);
    } on PdfOpenException {
      return const Left(PdfOpenFailure());
    } on RecognitionException catch (error) {
      return Left(RecognitionFailure(error.detail));
    } catch (error) {
      return Left(UnexpectedFailure(error.toString()));
    }
  }
}
