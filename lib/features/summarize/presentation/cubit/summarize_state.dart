import 'package:equatable/equatable.dart';

import '../../../../core/errors/failures.dart';
import '../../../../core/summarizer/extractive_summarizer.dart';
import '../../domain/entities/summary.dart';

enum SummarizeStatus { idle, loading, success, failure }

class FileLoadInfo extends Equatable {
  final bool isPdf;
  final int wordCount;
  final int? pageCount;
  final bool pageLimitReached;
  final bool charLimitReached;
  final bool scanned;
  final bool fromOcr;

  final int fileCount;

  final int skippedCount;

  const FileLoadInfo({
    required this.isPdf,
    required this.wordCount,
    this.pageCount,
    this.pageLimitReached = false,
    this.charLimitReached = false,
    this.scanned = false,
    this.fromOcr = false,
    this.fileCount = 1,
    this.skippedCount = 0,
  });

  @override
  List<Object?> get props => [
    isPdf,
    wordCount,
    pageCount,
    pageLimitReached,
    charLimitReached,
    scanned,
    fromOcr,
    fileCount,
    skippedCount,
  ];
}

class SummarizeState extends Equatable {
  final SummarizeStatus status;

  final String inputText;

  final Summary? summary;

  final Failure? failure;

  final bool extracting;

  final String? notice;

  final FileLoadInfo? fileInfo;

  final String? previewText;

  final double? ocrProgress;

  final bool restoredFromHistory;

  final bool saveFailed;

  final SummaryLength summaryLength;

  final bool speaking;

  const SummarizeState({
    this.status = SummarizeStatus.idle,
    this.summaryLength = SummaryLength.medium,
    this.inputText = '',
    this.summary,
    this.failure,
    this.extracting = false,
    this.notice,
    this.fileInfo,
    this.previewText,
    this.ocrProgress,
    this.restoredFromHistory = false,
    this.saveFailed = false,
    this.speaking = false,
  });

  SummarizeState copyWith({
    SummarizeStatus? status,
    String? inputText,
    Summary? summary,
    Failure? failure,
    bool? extracting,
    String? notice,
    FileLoadInfo? fileInfo,
    String? previewText,
    double? ocrProgress,
    bool clearSummary = false,
    bool clearFailure = false,
    bool clearNotice = false,
    bool clearFileInfo = false,
    bool clearPreview = false,
    bool clearOcrProgress = false,
    bool? restoredFromHistory,
    bool? saveFailed,
    SummaryLength? summaryLength,
    bool? speaking,
  }) {
    return SummarizeState(
      status: status ?? this.status,
      summaryLength: summaryLength ?? this.summaryLength,
      speaking: speaking ?? this.speaking,
      inputText: inputText ?? this.inputText,
      summary: clearSummary ? null : (summary ?? this.summary),
      restoredFromHistory: clearSummary
          ? false
          : (restoredFromHistory ?? this.restoredFromHistory),
      saveFailed: clearSummary ? false : (saveFailed ?? this.saveFailed),
      failure: clearFailure ? null : (failure ?? this.failure),
      extracting: extracting ?? this.extracting,
      notice: clearNotice ? null : (notice ?? this.notice),
      fileInfo: clearFileInfo ? null : (fileInfo ?? this.fileInfo),
      previewText: clearPreview ? null : (previewText ?? this.previewText),
      ocrProgress: clearOcrProgress ? null : (ocrProgress ?? this.ocrProgress),
    );
  }

  @override
  List<Object?> get props => [
    status,
    inputText,
    summary,
    failure,
    extracting,
    notice,
    fileInfo,
    previewText,
    ocrProgress,
    restoredFromHistory,
    saveFailed,
    summaryLength,
    speaking,
  ];
}
