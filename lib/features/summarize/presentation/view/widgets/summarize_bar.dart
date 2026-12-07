part of '../summarize_view.dart';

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
                        width: AppSizes.iconSmall,
                        height: AppSizes.iconSmall,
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
