import 'package:camera/camera.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter/foundation.dart' hide Summary;

import '../../../../core/errors/failures.dart';
import '../../../../core/services/file_text_service.dart';
import '../../../../core/services/image_picker_service.dart';
import '../../../../core/services/summary_export_service.dart';
import '../../../../core/summarizer/extractive_summarizer.dart';
import '../entities/summary.dart';
import '../repositories/summarize_repository.dart';

class SummarizeTextUseCase {
  final SummarizeRepository repository;

  const SummarizeTextUseCase(this.repository);

  Future<Either<Failure, Summary>> call(
    String text, {
    SummaryLength length = SummaryLength.medium,
  }) => repository.summarize(text, length: length);
}

class ExtractTextFromFileUseCase {
  final SummarizeRepository repository;

  const ExtractTextFromFileUseCase(this.repository);

  Future<Either<Failure, FileLoadResult>> call() =>
      repository.extractFromFile();
}

class ExtractTextFromImageUseCase {
  final SummarizeRepository repository;

  const ExtractTextFromImageUseCase(this.repository);

  Future<Either<Failure, String>> call(XFile image, {bool mirrored = false}) =>
      repository.extractFromImage(image, mirrored: mirrored);
}

class PickImageUseCase {
  final ImagePickerService picker;

  const PickImageUseCase(this.picker);

  Future<Either<Failure, XFile?>> call() async {
    try {
      return Right(await picker.pickImage());
    } catch (_) {
      return const Left(RecognitionFailure());
    }
  }
}

class ExtractOcrFromScannedPdfUseCase {
  final SummarizeRepository repository;

  const ExtractOcrFromScannedPdfUseCase(this.repository);

  Future<Either<Failure, String>> call(
    Uint8List pdfBytes, {
    required void Function(double progress) onProgress,
  }) => repository.ocrScannedPdf(pdfBytes, onProgress: onProgress);
}

class ExportSummaryTextUseCase {
  final SummaryExportService exportService;

  const ExportSummaryTextUseCase(this.exportService);

  Future<Either<Failure, bool>> call(String fileName, String text) async {
    try {
      final saved = await exportService.saveTextFile(fileName, text);
      return Right(saved ?? false);
    } catch (error) {
      return Left(UnexpectedFailure(error.toString()));
    }
  }
}
