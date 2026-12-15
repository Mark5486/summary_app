import 'dart:async';
import 'dart:typed_data';

import 'package:camera/camera.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/errors/failures.dart';
import '../../../../core/services/pdf/pdf_text_cleaning.dart';
import '../../../../core/services/share_service.dart';
import '../../../../core/services/text_to_speech_service.dart';
import '../../../../core/summarizer/extractive_summarizer.dart';
import '../../../../core/utils/text_safety.dart';
import '../../../history/domain/entities/history_entry.dart';
import '../../../history/domain/usecases/history_usecases.dart';
import '../../domain/entities/summary.dart';
import '../../domain/usecases/summarize_usecases.dart';
import 'summarize_state.dart';

class SummarizeCubit extends Cubit<SummarizeState> {
  final SummarizeTextUseCase summarizeUseCase;
  final ExtractTextFromFileUseCase extractFromFileUseCase;
  final ExtractTextFromImageUseCase extractFromImageUseCase;
  final PickImageUseCase pickImageUseCase;
  final ExtractOcrFromScannedPdfUseCase ocrScannedPdfUseCase;
  final SaveSummaryUseCase saveSummaryUseCase;
  final GetLatestSummaryUseCase getLatestSummaryUseCase;
  final ExportSummaryTextUseCase exportSummaryTextUseCase;
  final TextToSpeechService speechService;
  final ShareService shareService;

  SummarizeCubit({
    required this.summarizeUseCase,
    required this.extractFromFileUseCase,
    required this.extractFromImageUseCase,
    required this.pickImageUseCase,
    required this.ocrScannedPdfUseCase,
    required this.saveSummaryUseCase,
    required this.getLatestSummaryUseCase,
    required this.exportSummaryTextUseCase,
    required this.speechService,
    required this.shareService,
  }) : super(const SummarizeState());

  static const int maxInputChars = 200000;

  static const int previewThresholdChars = 8000;

  static const int previewChars = 2000;

  Uint8List? _pendingPdfBytes;

  static String _capInput(String text) =>
      TextSafety.truncate(text, maxInputChars, ellipsis: '');

  void setInput(String text) {
    final capped = _capInput(text);
    emit(
      state.copyWith(
        inputText: capped,
        clearFailure: true,
        clearNotice: true,
        clearFileInfo: state.fileInfo != null,
        notice: capped.length < text.length ? 'truncated' : null,
      ),
    );
  }

  void consumeNotice() => emit(state.copyWith(clearNotice: true));

  void setSummaryLength(SummaryLength length) {
    if (state.summaryLength == length) return;
    emit(state.copyWith(summaryLength: length));
  }

  bool _exporting = false;

  Future<void> exportSummaryText(String text) async {
    if (text.trim().isEmpty || _exporting) return;
    _exporting = true;
    final fileName =
        'besbasa-summary-${DateTime.now().millisecondsSinceEpoch}.txt';
    final result = await exportSummaryTextUseCase(fileName, text);
    _exporting = false;
    if (isClosed) return;
    result.fold((failure) => emit(state.copyWith(notice: 'exportFailed')), (
      saved,
    ) {
      if (saved) {
        emit(state.copyWith(notice: 'exported'));
      }
    });
  }

  Future<void> speakSummary(String text, {required String language}) async {
    if (text.trim().isEmpty || state.speaking) return;
    emit(state.copyWith(speaking: true));
    try {
      final started = await speechService.speak(text, language: language);
      if (!started && !isClosed) {
        emit(state.copyWith(notice: 'voiceUnavailable'));
      }
    } catch (_) {
      if (!isClosed) emit(state.copyWith(notice: 'voiceUnavailable'));
    }
    if (!isClosed) emit(state.copyWith(speaking: false));
  }

  Future<void> stopSpeaking() async {
    try {
      await speechService.stop();
    } catch (_) {}
    if (!isClosed) emit(state.copyWith(speaking: false));
  }

  Future<void> shareSummary(String text, {String? subject}) async {
    if (text.trim().isEmpty) return;
    try {
      await shareService.shareText(text, subject: subject);
    } catch (_) {
      if (!isClosed) emit(state.copyWith(notice: 'shareFailed'));
    }
  }

  @override
  Future<void> close() async {
    try {
      await speechService.stop();
    } catch (_) {}
    return super.close();
  }

  void clearInput() {
    _pendingPdfBytes = null;
    emit(const SummarizeState());
  }

  Future<void> loadFromFile() async {
    if (state.extracting) return;
    emit(
      state.copyWith(extracting: true, clearFailure: true, clearNotice: true),
    );
    final result = await extractFromFileUseCase();
    if (isClosed) return;

    result.fold(
      (failure) => emit(
        state.copyWith(
          extracting: false,
          status: SummarizeStatus.failure,
          failure: failure,
        ),
      ),
      (load) {
        _pendingPdfBytes = load.scanned ? load.pdfBytes : null;

        if (load.scanned) {
          emit(
            state.copyWith(
              extracting: false,
              status: SummarizeStatus.idle,
              inputText: '',
              clearPreview: true,
              clearSummary: true,
              clearFailure: true,
              clearNotice: true,
              fileInfo: FileLoadInfo(
                isPdf: true,
                wordCount: 0,
                pageCount: load.pageCount,
                pageLimitReached: load.pageLimitReached,
                scanned: true,
              ),
            ),
          );
          return;
        }

        final usePreview = load.text.length > previewThresholdChars;
        final truncated = load.text.length > maxInputChars;
        emit(
          state.copyWith(
            extracting: false,
            status: SummarizeStatus.idle,
            inputText: _capInput(load.text),
            previewText: usePreview
                ? TextSafety.truncate(load.text, previewChars, ellipsis: '')
                : null,
            clearPreview: !usePreview,
            clearSummary: true,
            clearFailure: true,
            fileInfo: FileLoadInfo(
              isPdf: load.isPdf,
              wordCount: load.wordCount,
              pageCount: load.pageCount,
              pageLimitReached: load.pageLimitReached,
              charLimitReached: load.charLimitReached,
              fileCount: load.fileNames.length > 1 ? load.fileNames.length : 1,
              skippedCount: load.skippedFiles,
            ),
            notice: load.pageLimitReached
                ? 'pdfLimited'
                : (truncated ? 'truncated' : null),
            clearNotice: !load.pageLimitReached && !truncated,
          ),
        );
      },
    );
  }

  Future<void> pickAndRecognizeImage() async {
    if (state.extracting) return;
    final picked = await pickImageUseCase();
    if (isClosed) return;

    final image = picked.fold<XFile?>((failure) {
      emit(state.copyWith(status: SummarizeStatus.failure, failure: failure));
      return null;
    }, (file) => file);

    if (image == null) return;
    await recognizeImage(image);
  }

  Future<void> recognizeImage(XFile image, {bool mirrored = false}) async {
    if (state.extracting) return;
    _pendingPdfBytes = null;
    emit(
      state.copyWith(extracting: true, clearFailure: true, clearNotice: true),
    );
    final result = await extractFromImageUseCase(image, mirrored: mirrored);
    if (isClosed) return;

    result.fold(
      (failure) => emit(
        state.copyWith(
          extracting: false,
          status: SummarizeStatus.failure,
          failure: failure,
        ),
      ),
      (text) => _adoptExtractedText(text, fromOcr: true, isPdf: false),
    );
  }

  Future<void> ocrScannedPdf() async {
    final bytes = _pendingPdfBytes;
    if (bytes == null || state.extracting) return;

    final pageCount = state.fileInfo?.pageCount;
    final pageLimitReached = state.fileInfo?.pageLimitReached ?? false;

    emit(state.copyWith(extracting: true, clearFailure: true, ocrProgress: 0));
    final result = await ocrScannedPdfUseCase(
      bytes,
      onProgress: (progress) {
        if (!isClosed) emit(state.copyWith(ocrProgress: progress));
      },
    );
    if (isClosed) return;

    result.fold(
      (failure) => emit(
        state.copyWith(
          extracting: false,
          status: SummarizeStatus.failure,
          failure: failure,
          clearOcrProgress: true,
        ),
      ),
      (text) {
        _pendingPdfBytes = null;
        emit(state.copyWith(clearOcrProgress: true));
        _adoptExtractedText(
          text,
          fromOcr: true,
          isPdf: true,
          pageCount: pageCount,
          pageLimitReached: pageLimitReached,
        );
      },
    );
  }

  void _adoptExtractedText(
    String text, {
    required bool fromOcr,
    required bool isPdf,
    int? pageCount,
    bool pageLimitReached = false,
  }) {
    final truncated = text.length > maxInputChars;
    final capped = _capInput(text);
    final usePreview = capped.length > previewThresholdChars;
    emit(
      state.copyWith(
        extracting: false,
        status: SummarizeStatus.idle,
        inputText: capped,
        previewText: usePreview
            ? TextSafety.truncate(capped, previewChars, ellipsis: '')
            : null,
        clearPreview: !usePreview,
        clearSummary: true,
        clearFailure: true,
        fileInfo: FileLoadInfo(
          isPdf: isPdf,
          wordCount: PdfTextCleaner.countWords(capped),
          pageCount: pageCount,
          pageLimitReached: pageLimitReached,
          fromOcr: fromOcr,
        ),
        notice: truncated ? 'truncated' : null,
        clearNotice: !truncated,
      ),
    );
  }

  Future<void> summarize() async {
    if (state.status == SummarizeStatus.loading) return;

    final text = state.inputText.trim();
    if (text.isEmpty) {
      emit(
        state.copyWith(
          status: SummarizeStatus.failure,
          failure: const InputTooShortFailure(),
        ),
      );
      return;
    }

    emit(
      state.copyWith(
        status: SummarizeStatus.loading,
        clearFailure: true,
        saveFailed: false,
      ),
    );
    final result = await summarizeUseCase(text, length: state.summaryLength);
    if (isClosed) return;

    result.fold(
      (failure) => emit(
        state.copyWith(status: SummarizeStatus.failure, failure: failure),
      ),
      (summary) {
        emit(
          state.copyWith(
            status: SummarizeStatus.success,
            summary: summary,
            restoredFromHistory: false,
            saveFailed: false,
          ),
        );
        unawaited(_persist(summary));
      },
    );
  }

  Future<void> restoreLastSummary() async {
    if (_hasActiveContent) return;

    final result = await getLatestSummaryUseCase();
    if (isClosed) return;

    result.fold((failure) {}, (model) {
      if (_hasActiveContent || model == null) return;
      emit(
        state.copyWith(
          status: SummarizeStatus.idle,
          summary: _entryToSummary(model),
          restoredFromHistory: true,
        ),
      );
    });
  }

  void dismissRestoredSummary() {
    if (!state.restoredFromHistory) return;
    emit(state.copyWith(clearSummary: true));
  }

  bool get _hasActiveContent =>
      state.summary != null || state.inputText.trim().isNotEmpty;

  Summary _entryToSummary(HistoryEntry entry) => Summary(
    id: entry.id,
    createdAt: DateTime.fromMillisecondsSinceEpoch(entry.createdAtMs),
    originalText: entry.originalText,
    result: SummaryResult(
      points: entry.points,
      explanation: entry.explanation,
      keywords: entry.keywords,
      originalWordCount: entry.originalWordCount,
      summaryWordCount: entry.summaryWordCount,
    ),
  );

  Future<void> _persist(Summary summary) async {
    final result = await saveSummaryUseCase(
      HistoryEntry.fromSummary(
        summary.id,
        summary.createdAt,
        summary.originalText,
        summary.result,
      ),
    );
    if (isClosed) return;
    result.fold((failure) {
      if (state.summary?.id == summary.id) {
        emit(state.copyWith(saveFailed: true));
      }
    }, (_) {});
  }
}
