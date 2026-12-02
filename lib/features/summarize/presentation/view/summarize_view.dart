import 'dart:async';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_sizes.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/services/platform_info.dart';
import '../../../../core/summarizer/extractive_summarizer.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/failure_message.dart';
import '../../../../core/widgets/responsive.dart';
import '../../../../l10n/gen/app_localizations.dart';
import '../cubit/summarize_cubit.dart';
import '../cubit/summarize_state.dart';
import '../pages/capture_page.dart';
import '../widgets/file_info_card.dart';
import '../widgets/summary_result_section.dart';

class SummarizeView extends StatefulWidget {
  const SummarizeView({super.key});

  @override
  State<SummarizeView> createState() => _SummarizeViewState();
}

class _SummarizeViewState extends State<SummarizeView> {
  final _inputController = TextEditingController();

  final _resultKey = GlobalKey();

  SummarizeStatus? _lastStatus;

  Failure? _lastShownFailure;

  String? _countedInput;

  int _cachedWordCount = 0;

  @override
  void dispose() {
    _inputController.dispose();
    super.dispose();
  }

  Future<void> _openCamera() async {
    final captured = await Navigator.of(
      context,
    ).push<XFile>(MaterialPageRoute(builder: (_) => const CapturePage()));

    if (captured != null && mounted) {
      unawaited(
        context.read<SummarizeCubit>().recognizeImage(captured, mirrored: true),
      );
    }
  }

  void _summarize() {
    if (_inputController.text.trim().isEmpty) {
      final strings = AppLocalizations.of(context);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(strings.emptyInput)));
      return;
    }

    FocusScope.of(context).unfocus();
    context.read<SummarizeCubit>().summarize();
  }

  void _syncWordCount(String text) {
    if (_countedInput == text) return;
    _countedInput = text;
    _cachedWordCount = _countWords(text);
  }

  void _handleState(BuildContext context, SummarizeState state) {
    final strings = AppLocalizations.of(context);

    if (state.status == SummarizeStatus.success &&
        _lastStatus != SummarizeStatus.success) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final resultContext = _resultKey.currentContext;
        if (resultContext == null) return;
        Scrollable.ensureVisible(
          resultContext,
          duration: const Duration(milliseconds: 450),
          curve: Curves.easeOutCubic,
        );
      });
    }
    _lastStatus = state.status;

    final preview = state.previewText;
    if (preview != null) {
      if (_inputController.text != preview) {
        _inputController.text = preview;
        _inputController.selection = const TextSelection.collapsed(offset: 0);
      }
    } else if (state.inputText != _inputController.text) {
      _inputController.text = state.inputText;
      _inputController.selection = TextSelection.collapsed(
        offset: _inputController.text.length,
      );
    }

    _syncWordCount(state.inputText);

    final failure = state.failure;
    if (failure == null || state.status != SummarizeStatus.failure) {
      _lastShownFailure = null;
    } else if (failure != _lastShownFailure) {
      _lastShownFailure = failure;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text(failureToMessage(failure, strings))),
        );
    }

    final notice = state.notice;
    if (notice != null) {
      final message = switch (notice) {
        'pdfLimited' => strings.pdfPagesLimited,
        'truncated' => strings.textTruncated,
        'exported' => strings.exported,
        'exportFailed' => strings.exportFailed,
        'voiceUnavailable' => strings.voiceUnavailable,
        'shareFailed' => strings.shareFailed,
        _ => strings.textTruncated,
      };
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(message)));
      context.read<SummarizeCubit>().consumeNotice();
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);

    return BlocConsumer<SummarizeCubit, SummarizeState>(
      listener: _handleState,
      builder: (context, state) {
        _syncWordCount(state.inputText);
        final wordCount = state.previewText != null
            ? (state.fileInfo?.wordCount ?? _cachedWordCount)
            : _cachedWordCount;
        final busy =
            state.status == SummarizeStatus.loading || state.extracting;

        return Scaffold(
          appBar: AppBar(
            title: Column(
              children: [
                Text(
                  strings.appName,
                  style: const TextStyle(
                    fontFamily: 'Cairo',
                    fontFamilyFallback: ['NotoSansArabic'],
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (MediaQuery.textScalerOf(context).scale(1.0) <= 1.2)
                  Text(
                    strings.appTagline,
                    style: AppTextStyles.hint(context).copyWith(fontSize: 11),
                  ),
              ],
            ),
          ),
          body: SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: _buildScrollContent(
                    context,
                    strings,
                    state,
                    wordCount,
                    busy: busy,
                  ),
                ),
                _SummarizeBar(
                  busy: busy,
                  loading: state.status == SummarizeStatus.loading,
                  extracting: state.extracting,
                  extractingLabel: strings.extractingLabel,
                  label: strings.summarizeButton,
                  onSummarize: _summarize,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildScrollContent(
    BuildContext context,
    AppLocalizations strings,
    SummarizeState state,
    int wordCount, {
    required bool busy,
  }) {
    if (context.isTwoPane && state.summary != null) {
      return Padding(
        padding: const EdgeInsets.all(AppSizes.paddingMedium),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 5,
              child: ListView(
                padding: EdgeInsets.zero,
                children: [
                  _buildInputCard(
                    context,
                    strings,
                    state,
                    wordCount,
                    busy: busy,
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSizes.paddingMedium),
            Expanded(
              flex: 4,
              child: ListView(
                padding: EdgeInsets.zero,
                children: [_buildResultSection(state)],
              ),
            ),
          ],
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.all(AppSizes.paddingMedium),
      children: [
        ResponsiveCenter(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildInputCard(context, strings, state, wordCount, busy: busy),
              if (state.summary != null) ...[
                const SizedBox(height: AppSizes.paddingLarge),
                _buildResultSection(state),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildInputCard(
    BuildContext context,
    AppLocalizations strings,
    SummarizeState state,
    int wordCount, {
    required bool busy,
  }) {
    final cubit = context.read<SummarizeCubit>();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSizes.paddingMedium),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (state.previewText != null)
              SelectableText(
                state.previewText!,
                style: AppTextStyles.body(context),
              )
            else
              TextField(
                controller: _inputController,
                onChanged: cubit.setInput,
                minLines: 6,
                maxLines: 12,
                maxLength: SummarizeCubit.maxInputChars,
                decoration: InputDecoration(
                  hintText: strings.inputHint,
                  border: InputBorder.none,
                  counterText: '',
                ),
                style: AppTextStyles.body(context),
              ),
            const SizedBox(height: AppSizes.paddingSmall),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: Text(
                strings.lengthLabel,
                style: AppTextStyles.hint(context),
              ),
            ),
            const SizedBox(height: AppSizes.paddingSmall),
            SegmentedButton<SummaryLength>(
              segments: [
                ButtonSegment(
                  value: SummaryLength.short,
                  label: Text(strings.lengthShort),
                ),
                ButtonSegment(
                  value: SummaryLength.medium,
                  label: Text(strings.lengthMedium),
                ),
                ButtonSegment(
                  value: SummaryLength.detailed,
                  label: Text(strings.lengthDetailed),
                ),
              ],
              showSelectedIcon: false,
              selected: {state.summaryLength},
              onSelectionChanged: busy
                  ? null
                  : (selection) => context
                        .read<SummarizeCubit>()
                        .setSummaryLength(selection.first),
            ),
            const SizedBox(height: AppSizes.paddingSmall),
            Wrap(
              spacing: AppSizes.paddingSmall,
              runSpacing: AppSizes.paddingSmall,
              children: [
                OutlinedButton.icon(
                  onPressed: busy ? null : cubit.loadFromFile,
                  icon: const Icon(Icons.folder_open_outlined),
                  label: Text(strings.openFile),
                ),
                OutlinedButton.icon(
                  onPressed: busy ? null : cubit.pickAndRecognizeImage,
                  icon: const Icon(Icons.image_outlined),
                  label: Text(strings.pickImage),
                ),
                if (!isDesktop)
                  OutlinedButton.icon(
                    onPressed: busy ? null : _openCamera,
                    icon: const Icon(Icons.photo_camera_outlined),
                    label: Text(strings.camera),
                  ),
              ],
            ),
            if (state.fileInfo != null) ...[
              const SizedBox(height: AppSizes.paddingSmall),
              FileInfoCard(
                info: state.fileInfo!,
                previewing: state.previewText != null,
                ocrProgress: state.ocrProgress,
                onRunOcr: state.fileInfo!.scanned && !state.extracting
                    ? cubit.ocrScannedPdf
                    : null,
              ),
            ],
            const SizedBox(height: AppSizes.paddingSmall),
            Row(
              children: [
                if (state.inputText.isNotEmpty)
                  TextButton.icon(
                    onPressed: busy ? null : cubit.clearInput,
                    icon: const Icon(Icons.clear_all, size: 18),
                    label: Text(strings.clearButton),
                  ),
                const Spacer(),
                Text(
                  '$wordCount ${strings.words}',
                  style: AppTextStyles.hint(context),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  KeyedSubtree _buildResultSection(SummarizeState state) {
    return KeyedSubtree(
      key: _resultKey,
      child: SummaryResultSection(
        summary: state.summary!,
        restoredFromHistory: state.restoredFromHistory,
        saveFailed: state.saveFailed,
      ),
    );
  }

  static int _countWords(String text) {
    var count = 0;
    for (final word in text.split(RegExp(r'\s+'))) {
      if (word.trim().isNotEmpty) count++;
    }
    return count;
  }
}

class _SummarizeBar extends StatelessWidget {
  final bool busy;
  final bool loading;
  final bool extracting;
  final String extractingLabel;
  final String label;
  final VoidCallback onSummarize;

  const _SummarizeBar({
    required this.busy,
    required this.loading,
    required this.extracting,
    required this.extractingLabel,
    required this.label,
    required this.onSummarize,
  });

  @override
  Widget build(BuildContext context) {
    final surface = Theme.of(context).colorScheme.surface;
    final outline = Theme.of(context).colorScheme.outlineVariant;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: surface,
        border: Border(top: BorderSide(color: outline.withValues(alpha: 0.5))),
      ),
      child: SafeArea(
        top: false,
        minimum: const EdgeInsets.fromLTRB(
          AppSizes.paddingMedium,
          AppSizes.paddingSmall,
          AppSizes.paddingMedium,
          AppSizes.paddingSmall,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (extracting) ...[
              LinearProgressIndicator(
                minHeight: 3,
                semanticsLabel: extractingLabel,
              ),
              const SizedBox(height: AppSizes.paddingSmall),
            ],
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: busy ? null : onSummarize,
                icon: loading
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.auto_awesome_outlined),
                label: Text(
                  extracting ? '\u2026' : label,
                  style: const TextStyle(
                    fontFamily: 'Cairo',
                    fontFamilyFallback: ['NotoSansArabic'],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
