import 'package:flutter/material.dart';

import '../../../../core/constants/app_sizes.dart';
import '../../../../core/study/review_cards.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../l10n/gen/app_localizations.dart';

class ReviewCardsDialog extends StatefulWidget {
  final List<ReviewCard> cards;

  const ReviewCardsDialog({super.key, required this.cards});

  static Future<void> show(BuildContext context, List<ReviewCard> cards) {
    return showDialog<void>(
      context: context,
      builder: (_) => ReviewCardsDialog(cards: cards),
    );
  }

  @override
  State<ReviewCardsDialog> createState() => _ReviewCardsDialogState();
}

class _ReviewCardsDialogState extends State<ReviewCardsDialog> {
  int _index = 0;
  bool _showAnswer = false;

  void _goTo(int index) {
    if (index < 0 || index >= widget.cards.length) return;
    setState(() {
      _index = index;
      _showAnswer = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    if (widget.cards.isEmpty) {
      return AlertDialog(content: Text(s.noSearchResults));
    }
    final card = widget.cards[_index];

    return AlertDialog(
      title: Row(
        children: [
          Expanded(
            child: Text(s.reviewCards, style: AppTextStyles.title(context)),
          ),
          Text(
            s.cardCounter(_index + 1, widget.cards.length),
            style: AppTextStyles.hint(context),
          ),
        ],
      ),
      content: SizedBox(
        width: 420,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Semantics(
                button: true,
                label: _showAnswer ? s.answerLabel : s.tapToReveal,
                child: InkWell(
                  borderRadius: BorderRadius.circular(AppSizes.radiusMedium),
                  onTap: () => setState(() => _showAnswer = !_showAnswer),
                  child: Container(
                    constraints: const BoxConstraints(minHeight: 140),
                    padding: const EdgeInsets.all(AppSizes.paddingMedium),
                    decoration: BoxDecoration(
                      color: Theme.of(
                        context,
                      ).colorScheme.primary.withValues(alpha: 0.06),
                      borderRadius: BorderRadius.circular(
                        AppSizes.radiusMedium,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          s.questionLabel,
                          style: AppTextStyles.hint(context),
                        ),
                        const SizedBox(height: AppSizes.gap6),
                        Text(card.question, style: AppTextStyles.body(context)),
                        if (_showAnswer) ...[
                          const Divider(height: AppSizes.paddingLarge),
                          Text(
                            s.answerLabel,
                            style: AppTextStyles.hint(context),
                          ),
                          const SizedBox(height: AppSizes.gap6),
                          Text(card.answer, style: AppTextStyles.body(context)),
                        ] else ...[
                          const SizedBox(height: AppSizes.paddingSmall),
                          Text(
                            s.tapToReveal,
                            style: AppTextStyles.hint(context).copyWith(
                              color: Theme.of(context).colorScheme.primary,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton.icon(
          onPressed: _index > 0 ? () => _goTo(_index - 1) : null,
          icon: const Icon(Icons.chevron_left),
          label: Text(s.previousCard),
        ),
        TextButton.icon(
          onPressed: _index < widget.cards.length - 1
              ? () => _goTo(_index + 1)
              : null,
          icon: const Icon(Icons.chevron_right),
          label: Text(s.nextCard),
        ),
      ],
    );
  }
}
