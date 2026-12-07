import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_sizes.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../../l10n/gen/app_localizations.dart';
import '../../domain/entities/summary.dart';
import '../cubit/summarize_cubit.dart';
import 'summary_result_card.dart';

class SummaryResultSection extends StatelessWidget {
  final Summary summary;
  final bool restoredFromHistory;
  final bool saveFailed;

  const SummaryResultSection({
    super.key,
    required this.summary,
    this.restoredFromHistory = false,
    this.saveFailed = false,
  });

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    final primary = Theme.of(context).colorScheme.primary;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(
          icon: restoredFromHistory
              ? Icons.history_rounded
              : Icons.auto_awesome_outlined,
          title: restoredFromHistory ? s.lastSummaryTitle : s.resultTitle,
          trailing: restoredFromHistory
              ? IconButton(
                  tooltip: s.removeFromHome,
                  onPressed: () =>
                      context.read<SummarizeCubit>().dismissRestoredSummary(),
                  icon: const Icon(
                    Icons.delete_outline,
                    size: AppSizes.iconMedium,
                  ),
                )
              : Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSizes.gap10,
                    vertical: AppSizes.paddingExtraSmall,
                  ),
                  decoration: BoxDecoration(
                    color:
                        (saveFailed
                                ? Theme.of(context).colorScheme.error
                                : primary)
                            .withValues(alpha: 0.10),
                    borderRadius: BorderRadius.circular(AppSizes.radiusMedium),
                  ),
                  child: Text(
                    saveFailed ? s.saveFailed : s.savedToHistory,
                    style: AppTextStyles.hint(context).copyWith(
                      color: saveFailed
                          ? Theme.of(context).colorScheme.error
                          : primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
        ),
        const SizedBox(height: AppSizes.paddingSmall),
        SummaryResultCard(key: ValueKey(summary.id), summary: summary),
      ],
    );
  }
}
