import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/constants/app_sizes.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/text_safety.dart';
import '../../../../l10n/gen/app_localizations.dart';
import '../../domain/entities/history_entry.dart';

class HistoryCard extends StatefulWidget {
  final HistoryEntry entry;
  final VoidCallback? onDelete;
  final VoidCallback? onTogglePin;
  final ValueChanged<String>? onAddTag;
  final ValueChanged<String>? onRemoveTag;

  const HistoryCard({
    super.key,
    required this.entry,
    this.onDelete,
    this.onTogglePin,
    this.onAddTag,
    this.onRemoveTag,
  });

  @override
  State<HistoryCard> createState() => _HistoryCardState();
}

class _HistoryCardState extends State<HistoryCard> {
  final _tagController = TextEditingController();

  @override
  void dispose() {
    _tagController.dispose();
    super.dispose();
  }

  void _submitTag() {
    final value = _tagController.text;
    if (value.trim().isEmpty) return;
    widget.onAddTag?.call(value);
    _tagController.clear();
  }

  String _formatDate(BuildContext context, int ms) {
    final date = DateTime.fromMillisecondsSinceEpoch(ms);
    return MaterialLocalizations.of(context).formatShortDate(date);
  }

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    final entry = widget.entry;
    final title = entry.points.isNotEmpty
        ? entry.points.first
        : entry.originalText.trim();

    return Card(
      margin: const EdgeInsets.only(bottom: AppSizes.gap12),
      child: ExpansionTile(
        tilePadding: const EdgeInsets.symmetric(
          horizontal: AppSizes.paddingMedium,
          vertical: AppSizes.paddingExtraSmall,
        ),
        childrenPadding: const EdgeInsets.fromLTRB(
          AppSizes.paddingMedium,
          0,
          AppSizes.paddingMedium,
          AppSizes.paddingMedium,
        ),
        leading: IconButton(
          tooltip: entry.pinned ? s.unpin : s.pin,
          onPressed: widget.onTogglePin,
          icon: Icon(entry.pinned ? Icons.push_pin : Icons.push_pin_outlined),
        ),
        title: Text(
          TextSafety.truncate(title, 70),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: AppTextStyles.title(context).copyWith(fontSize: 15),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: AppSizes.paddingExtraSmall),
          child: Text(
            '${_formatDate(context, entry.createdAtMs)}'
            ' • ${entry.summaryWordCount}/${entry.originalWordCount} ${s.words}',
            style: AppTextStyles.hint(context),
          ),
        ),
        children: [
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: Text(s.pointsTitle, style: AppTextStyles.title(context)),
          ),
          const SizedBox(height: AppSizes.paddingSmall),
          for (var i = 0; i < entry.points.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSizes.paddingSmall),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${i + 1}.',
                    style: AppTextStyles.body(
                      context,
                    ).copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(width: AppSizes.gap6),
                  Expanded(
                    child: SelectableText(
                      entry.points[i],
                      style: AppTextStyles.body(context),
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: AppSizes.paddingExtraSmall),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              s.explanationTitle,
              style: AppTextStyles.title(context),
            ),
          ),
          const SizedBox(height: AppSizes.paddingSmall),
          SelectableText(entry.explanation, style: AppTextStyles.body(context)),
          const SizedBox(height: AppSizes.paddingSmall),
          Wrap(
            spacing: AppSizes.paddingSmall,
            runSpacing: AppSizes.paddingExtraSmall,
            children: [
              for (final tag in entry.tags)
                InputChip(
                  label: Text(tag),
                  deleteButtonTooltipMessage: s.removeTag,
                  onDeleted: () => widget.onRemoveTag?.call(tag),
                ),
            ],
          ),
          if (entry.tags.length < HistoryEntry.maxTags)
            TextField(
              controller: _tagController,
              inputFormatters: [
                LengthLimitingTextInputFormatter(HistoryEntry.maxTagChars),
              ],
              onSubmitted: (_) => _submitTag(),
              decoration: InputDecoration(
                hintText: s.addTagHint,
                isDense: true,
                prefixIcon: const Icon(
                  Icons.sell_outlined,
                  size: AppSizes.iconSmall,
                ),
                suffixIcon: IconButton(
                  tooltip: s.addTag,
                  onPressed: _submitTag,
                  icon: const Icon(Icons.add, size: AppSizes.iconSmall),
                ),
              ),
            ),
          const SizedBox(height: AppSizes.paddingSmall),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: TextButton.icon(
              onPressed: widget.onDelete,
              icon: const Icon(Icons.delete_outline, size: AppSizes.iconSmall),
              label: Text(s.delete),
            ),
          ),
        ],
      ),
    );
  }
}
