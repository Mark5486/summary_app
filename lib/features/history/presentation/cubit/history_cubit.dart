import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/history_entry.dart';
import '../../domain/usecases/history_usecases.dart';
import 'history_state.dart';

class HistoryCubit extends Cubit<HistoryState> {
  final GetHistoryUseCase getHistoryUseCase;
  final DeleteSummaryUseCase deleteSummaryUseCase;
  final ClearHistoryUseCase clearHistoryUseCase;
  final SaveSummaryUseCase saveSummaryUseCase;

  HistoryCubit({
    required this.getHistoryUseCase,
    required this.deleteSummaryUseCase,
    required this.clearHistoryUseCase,
    required this.saveSummaryUseCase,
  }) : super(const HistoryState());

  Future<void> _mutationTail = Future<void>.value();

  Future<void> _enqueue(Future<void> Function() action) {
    final run = _mutationTail.then((_) => action());
    _mutationTail = run.then((_) {}, onError: (_) {});
    return run;
  }

  Future<void> togglePin(String id) => _enqueue(() async {
    final entry = _entryById(id);
    if (entry == null) return;
    await _update(entry.copyWith(pinned: !entry.pinned));
  });

  Future<void> addTag(String id, String rawTag) => _enqueue(() async {
    final entry = _entryById(id);
    final tag = HistoryEntry.normalizeTag(rawTag);
    if (entry == null || tag == null) return;
    if (entry.tags.contains(tag) || entry.tags.length >= HistoryEntry.maxTags) {
      return;
    }
    await _update(entry.copyWith(tags: [...entry.tags, tag]));
  });

  Future<void> removeTag(String id, String tag) => _enqueue(() async {
    final entry = _entryById(id);
    if (entry == null || !entry.tags.contains(tag)) return;
    await _update(
      entry.copyWith(
        tags: entry.tags.where((current) => current != tag).toList(),
      ),
    );
  });

  HistoryEntry? _entryById(String id) {
    for (final entry in state.entries) {
      if (entry.id == id) return entry;
    }
    return null;
  }

  Future<void> _update(HistoryEntry updated) async {
    final result = await saveSummaryUseCase(updated);
    if (isClosed) return;

    result.fold((_) => emit(state.copyWith(toast: 'storageFailed')), (_) {
      final entries = [
        for (final entry in state.entries)
          if (entry.id == updated.id) updated else entry,
      ]..sort(HistoryEntry.compareForDisplay);
      emit(state.copyWith(entries: entries));
    });
  }

  Future<void> load() async {
    final result = await getHistoryUseCase();
    if (isClosed) return;

    result.fold(
      (_) => emit(state.copyWith(entries: const [], toast: 'storageFailed')),
      (entries) => emit(state.copyWith(entries: entries)),
    );
  }

  void search(String query) => emit(state.copyWith(query: query));

  Future<void> delete(String id) async {
    final result = await deleteSummaryUseCase(id);
    if (isClosed) return;

    result.fold((_) => emit(state.copyWith(toast: 'storageFailed')), (_) {
      final updated = state.entries.where((entry) => entry.id != id).toList();
      emit(state.copyWith(entries: updated, toast: 'deleted'));
    });
  }

  Future<void> clearAll() async {
    final result = await clearHistoryUseCase();
    if (isClosed) return;

    result.fold(
      (_) => emit(state.copyWith(toast: 'storageFailed')),
      (_) =>
          emit(state.copyWith(entries: const [], query: '', toast: 'deleted')),
    );
  }

  void consumeToast() => emit(state.copyWith(clearToast: true));
}
