import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_sizes.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/responsive.dart';
import '../../../../l10n/gen/app_localizations.dart';
import '../../domain/entities/history_entry.dart';
import '../cubit/history_cubit.dart';
import '../cubit/history_state.dart';
import '../widgets/history_card.dart';

class HistoryView extends StatefulWidget {
  const HistoryView({super.key});

  @override
  State<HistoryView> createState() => _HistoryViewState();
}

class _HistoryViewState extends State<HistoryView> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _confirmClearAll(BuildContext context) async {
    final strings = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(strings.clearAll),
        content: Text(strings.clearAllConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(strings.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(strings.confirm),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;
    await context.read<HistoryCubit>().clearAll();
    if (!mounted) return;
    _searchController.clear();
  }

  void _handleState(BuildContext context, HistoryState state) {
    final strings = AppLocalizations.of(context);
    if (_searchController.text != state.query) {
      _searchController.text = state.query;
    }

    final toast = state.toast;
    if (toast == null) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            toast == 'deleted' ? strings.deleted : strings.storageFailed,
          ),
        ),
      );
    context.read<HistoryCubit>().consumeToast();
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);

    return BlocConsumer<HistoryCubit, HistoryState>(
      listener: _handleState,
      builder: (context, state) {
        final entries = state.filtered;

        return Scaffold(
          appBar: AppBar(
            title: Text(strings.historyTitle),
            actions: [
              if (state.entries.isNotEmpty)
                IconButton(
                  tooltip: strings.clearAll,
                  onPressed: () => _confirmClearAll(context),
                  icon: const Icon(Icons.delete_sweep_outlined),
                ),
            ],
          ),
          body: ResponsiveCenter(
            maxWidth: 900,
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSizes.paddingMedium,
                    AppSizes.paddingSmall,
                    AppSizes.paddingMedium,
                    AppSizes.paddingExtraSmall,
                  ),
                  child: TextField(
                    controller: _searchController,
                    onChanged: context.read<HistoryCubit>().search,
                    decoration: InputDecoration(
                      hintText: strings.searchHint,
                      prefixIcon: const Icon(Icons.search),
                    ),
                  ),
                ),
                Expanded(
                  child: state.entries.isEmpty
                      ? _EmptyState(message: strings.historyEmpty)
                      : entries.isEmpty
                      ? _EmptyState(message: strings.noSearchResults)
                      : _EntriesList(entries: entries),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _EntriesList extends StatelessWidget {
  final List<HistoryEntry> entries;

  const _EntriesList({required this.entries});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<HistoryCubit>();
    final twoColumns = !context.isCompact;

    if (!twoColumns) {
      return ListView.builder(
        padding: const EdgeInsets.all(AppSizes.paddingMedium),
        itemCount: entries.length,
        itemBuilder: (context, index) {
          final entry = entries[index];
          return HistoryCard(
            key: ValueKey(entry.id),
            entry: entry,
            onDelete: () => cubit.delete(entry.id),
            onTogglePin: () => cubit.togglePin(entry.id),
            onAddTag: (tag) => cubit.addTag(entry.id, tag),
            onRemoveTag: (tag) => cubit.removeTag(entry.id, tag),
          );
        },
      );
    }

    final rowCount = (entries.length + 1) ~/ 2;
    return ListView.builder(
      padding: const EdgeInsets.all(AppSizes.paddingMedium),
      itemCount: rowCount,
      itemBuilder: (context, index) {
        final first = entries[index * 2];
        final second = index * 2 + 1 < entries.length
            ? entries[index * 2 + 1]
            : null;

        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: HistoryCard(
                key: ValueKey(first.id),
                entry: first,
                onDelete: () => cubit.delete(first.id),
                onTogglePin: () => cubit.togglePin(first.id),
                onAddTag: (tag) => cubit.addTag(first.id, tag),
                onRemoveTag: (tag) => cubit.removeTag(first.id, tag),
              ),
            ),
            const SizedBox(width: AppSizes.gap12),
            if (second != null)
              Expanded(
                child: HistoryCard(
                  key: ValueKey(second.id),
                  entry: second,
                  onDelete: () => cubit.delete(second.id),
                  onTogglePin: () => cubit.togglePin(second.id),
                  onAddTag: (tag) => cubit.addTag(second.id, tag),
                  onRemoveTag: (tag) => cubit.removeTag(second.id, tag),
                ),
              )
            else
              const Expanded(child: SizedBox.shrink()),
          ],
        );
      },
    );
  }
}

class _EmptyState extends StatelessWidget {
  final String message;

  const _EmptyState({required this.message});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.history_toggle_off,
              size: AppSizes.iconExtraLarge,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
            const SizedBox(height: AppSizes.paddingMedium),
            Text(
              message,
              textAlign: TextAlign.center,
              style: AppTextStyles.hint(context),
            ),
          ],
        ),
      ),
    );
  }
}
