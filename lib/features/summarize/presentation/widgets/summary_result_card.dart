import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_sizes.dart';
import '../../../../core/study/review_cards.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/text_highlight.dart';
import '../../../../core/utils/text_safety.dart';
import '../../../../core/widgets/highlighted_text.dart';
import '../../../../l10n/gen/app_localizations.dart';
import '../../domain/entities/summary.dart';
import '../cubit/summarize_cubit.dart';
import 'review_cards_dialog.dart';

class SummaryResultCard extends StatefulWidget {
  final Summary summary;

  const SummaryResultCard({super.key, required this.summary});

  @override
  State<SummaryResultCard> createState() => _SummaryResultCardState();
}

class _SummaryResultCardState extends State<SummaryResultCard> {
  static const int _sourcePreviewChars = 4000;

  final _searchController = TextEditingController();

  bool _searching = false;

  bool _showSource = false;

  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  String _plainText(AppLocalizations s) {
    final result = widget.summary.result;
    final buffer = StringBuffer()
      ..writeln('${s.pointsTitle}:')
      ..writeln();
    for (var i = 0; i < result.points.length; i++) {
      buffer.writeln('${i + 1}. ${result.points[i]}');
    }
    buffer
      ..writeln()
      ..writeln('${s.explanationTitle}:')
      ..writeln(result.explanation);
    return buffer.toString();
  }

  static String _speechLanguage(String text) {
    final arabic = RegExp(r'[\u0600-\u06FF]').allMatches(text).length;
    final latin = RegExp(r'[a-zA-Z]').allMatches(text).length;
    return arabic >= latin ? 'ar' : 'en';
  }

  int _matchCount() {
    if (_query.trim().isEmpty) return 0;
    final result = widget.summary.result;
    var count = 0;
    for (final point in result.points) {
      count += TextHighlight.countMatches(point, _query);
    }
    count += TextHighlight.countMatches(result.explanation, _query);
    return count;
  }

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    final result = widget.summary.result;
    final activeQuery = _searching ? _query.trim() : '';
    final speaking = context.select<SummarizeCubit, bool>(
      (cubit) => cubit.state.speaking,
    );

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSizes.paddingMedium),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(
                  Icons.check_circle_outline,
                  color: Theme.of(context).colorScheme.primary,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    s.pointsTitle,
                    style: AppTextStyles.title(context),
                  ),
                ),
              ],
            ),
            if (_searching) ...[
              const SizedBox(height: AppSizes.paddingSmall),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _searchController,
                      autofocus: true,
                      onChanged: (value) => setState(() => _query = value),
                      decoration: InputDecoration(
                        hintText: s.searchInSummaryHint,
                        isDense: true,
                        prefixIcon: const Icon(Icons.search, size: 20),
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSizes.paddingSmall),
                  Text(
                    s.matchesFound(_matchCount()),
                    style: AppTextStyles.hint(context),
                  ),
                ],
              ),
            ],
            const SizedBox(height: AppSizes.paddingSmall),
            for (var i = 0; i < result.points.length; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      constraints: const BoxConstraints(
                        minWidth: 22,
                        minHeight: 22,
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      alignment: Alignment.center,
                      margin: const EdgeInsetsDirectional.only(end: 10, top: 2),
                      decoration: BoxDecoration(
                        color: Theme.of(
                          context,
                        ).colorScheme.primary.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '${i + 1}',
                        style: TextStyle(
                          fontFamily: 'Cairo',
                          fontFamilyFallback: const ['NotoSansArabic'],
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      ),
                    ),
                    Expanded(
                      child: activeQuery.isEmpty
                          ? SelectableText(
                              result.points[i],
                              style: AppTextStyles.body(context),
                            )
                          : HighlightedText(
                              text: result.points[i],
                              spans: TextHighlight.locateQuery(
                                result.points[i],
                                activeQuery,
                              ),
                              style: AppTextStyles.body(context),
                            ),
                    ),
                  ],
                ),
              ),

            const Divider(height: AppSizes.paddingLarge),

            Row(
              children: [
                Icon(
                  Icons.lightbulb_outline,
                  color: Theme.of(context).colorScheme.primary,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    s.explanationTitle,
                    style: AppTextStyles.title(context),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSizes.paddingSmall),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Theme.of(
                  context,
                ).colorScheme.primary.withValues(alpha: 0.06),
                borderRadius: BorderRadius.circular(AppSizes.radiusMedium),
              ),
              child: activeQuery.isEmpty
                  ? SelectableText(
                      result.explanation,
                      style: AppTextStyles.body(context),
                    )
                  : HighlightedText(
                      text: result.explanation,
                      spans: TextHighlight.locateQuery(
                        result.explanation,
                        activeQuery,
                      ),
                      style: AppTextStyles.body(context),
                    ),
            ),

            const SizedBox(height: AppSizes.paddingMedium),

            Row(
              children: [
                Expanded(
                  child: Text(
                    '${s.originalLabel}: ${result.originalWordCount} ${s.words}'
                    '  •  ${s.compressionLabel}: '
                    '${(result.compressionRatio * 100).toStringAsFixed(0)}%',
                    style: AppTextStyles.hint(context),
                  ),
                ),
                IconButton(
                  tooltip: s.searchInSummary,
                  onPressed: () {
                    setState(() {
                      _searching = !_searching;
                      if (!_searching) {
                        _query = '';
                        _searchController.clear();
                      }
                    });
                  },
                  icon: Icon(
                    _searching ? Icons.search_off : Icons.search,
                    size: 20,
                  ),
                ),
                IconButton(
                  tooltip: s.copySummary,
                  onPressed: () {
                    _copy(context, _plainText(s));
                  },
                  icon: const Icon(Icons.copy_outlined, size: 20),
                ),
                IconButton(
                  tooltip: s.exportSummary,
                  onPressed: () {
                    context.read<SummarizeCubit>().exportSummaryText(
                      _plainText(s),
                    );
                  },
                  icon: const Icon(Icons.download_outlined, size: 20),
                ),
              ],
            ),

            Wrap(
              spacing: AppSizes.paddingSmall,
              runSpacing: AppSizes.paddingSmall,
              children: [
                OutlinedButton.icon(
                  onPressed: () {
                    final cubit = context.read<SummarizeCubit>();
                    if (speaking) {
                      cubit.stopSpeaking();
                    } else {
                      final text = _plainText(s);
                      cubit.speakSummary(text, language: _speechLanguage(text));
                    }
                  },
                  icon: Icon(
                    speaking ? Icons.stop_circle_outlined : Icons.volume_up,
                    size: 18,
                  ),
                  label: Text(speaking ? s.stopReading : s.readAloud),
                ),
                OutlinedButton.icon(
                  onPressed: () {
                    context.read<SummarizeCubit>().shareSummary(
                      _plainText(s),
                      subject: s.appName,
                    );
                  },
                  icon: const Icon(Icons.share_outlined, size: 18),
                  label: Text(s.shareSummary),
                ),
                OutlinedButton.icon(
                  onPressed: () {
                    ReviewCardsDialog.show(
                      context,
                      ReviewCardsGenerator.generate(
                        result,
                        isArabic: s.localeName == 'ar',
                      ),
                    );
                  },
                  icon: const Icon(Icons.school_outlined, size: 18),
                  label: Text(s.reviewCards),
                ),
                OutlinedButton.icon(
                  onPressed: () => setState(() => _showSource = !_showSource),
                  icon: Icon(
                    _showSource
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                    size: 18,
                  ),
                  label: Text(_showSource ? s.hideInSource : s.showInSource),
                ),
              ],
            ),

            if (_showSource) ...[
              const SizedBox(height: AppSizes.paddingSmall),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Theme.of(
                    context,
                  ).colorScheme.surfaceContainerHighest.withValues(alpha: 0.4),
                  borderRadius: BorderRadius.circular(AppSizes.radiusMedium),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      widget.summary.originalText.length > _sourcePreviewChars
                          ? '${s.sourceHighlightNote} • ${s.sourcePreviewNote}'
                          : s.sourceHighlightNote,
                      style: AppTextStyles.hint(context),
                    ),
                    const SizedBox(height: AppSizes.paddingSmall),
                    _HighlightedSource(
                      summary: widget.summary,
                      maxChars: _sourcePreviewChars,
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _copy(BuildContext context, String text) async {
    final s = AppLocalizations.of(context);
    await TextCopyHelper.copy(text);
    if (context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(s.copied)));
    }
  }
}

class _HighlightedSource extends StatelessWidget {
  final Summary summary;
  final int maxChars;

  const _HighlightedSource({required this.summary, required this.maxChars});

  @override
  Widget build(BuildContext context) {
    final source = TextSafety.truncate(
      summary.originalText,
      maxChars,
      ellipsis: '',
    );
    final spans = TextHighlight.locatePoints(source, summary.result.points);
    return HighlightedText(
      text: source,
      spans: spans,
      style: AppTextStyles.body(context),
    );
  }
}

abstract final class TextCopyHelper {
  static Future<void> copy(String text) async {
    await Clipboard.setData(ClipboardData(text: text));
  }
}
