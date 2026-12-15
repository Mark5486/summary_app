import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../../../../core/constants/storage_keys.dart';
import '../../../../core/services/local_storage_service.dart';
import '../../domain/entities/history_entry.dart';
import '../models/summary_model.dart';

abstract class HistoryLocalDataSource {
  Future<List<SummaryModel>> loadAll();

  Future<void> save(SummaryModel model);

  Future<void> delete(String id);

  Future<void> clearAll();
}

class HistoryLocalDataSourceImpl implements HistoryLocalDataSource {
  final LocalStorageService storage;

  static const int maxEntries = 50;

  Future<void> _tail = Future<void>.value();

  HistoryLocalDataSourceImpl(this.storage);

  Future<T> _serial<T>(Future<T> Function() action) {
    final run = _tail.then((_) => action());
    _tail = run.then((_) {}, onError: (_) {});
    return run;
  }

  @override
  Future<List<SummaryModel>> loadAll() => _serial(_loadAllUnlocked);

  Future<List<SummaryModel>> _loadAllUnlocked() async {
    final raw = storage.getString(StorageKeys.history);
    if (raw == null || raw.isEmpty) return const [];

    final List<SummaryModel> parsed;
    final int skipped;
    try {
      final result = await compute(_parseHistory, raw);
      parsed = result.$1;
      skipped = result.$2;
    } catch (_) {
      await _quarantine(raw);
      return const [];
    }

    parsed.sort(HistoryEntry.compareForDisplay);

    var needsRewrite = false;
    if (skipped > 0) {
      await storage.setString(StorageKeys.historyCorrupt, raw);
      needsRewrite = true;
    }
    final normalized = <SummaryModel>[];
    for (final model in parsed) {
      if (model.originalText.length > HistoryEntry.maxStoredChars) {
        normalized.add(model.trimmedForStorage());
        needsRewrite = true;
      } else {
        normalized.add(model);
      }
    }

    final capped = normalized.length > maxEntries
        ? normalized.sublist(0, maxEntries)
        : normalized;
    if (capped.length != normalized.length) needsRewrite = true;

    if (needsRewrite) {
      await _writeAll(capped);
    }

    return capped;
  }

  @override
  Future<void> save(SummaryModel model) => _serial(() async {
    final all = await _loadAllUnlocked();
    final updated = [model, ...all.where((entry) => entry.id != model.id)]
      ..sort(HistoryEntry.compareForDisplay);
    var index = updated.length - 1;
    while (updated.length > maxEntries && index >= 0) {
      if (updated[index].id != model.id) {
        updated.removeAt(index);
      }
      index--;
    }
    await _writeAll(updated);
  });

  @override
  Future<void> delete(String id) => _serial(() async {
    final all = await _loadAllUnlocked();
    await _writeAll(all.where((entry) => entry.id != id).toList());
  });

  @override
  Future<void> clearAll() => _serial(() => storage.remove(StorageKeys.history));

  Future<void> _quarantine(String raw) async {
    await storage.setString(StorageKeys.historyCorrupt, raw);
    await storage.remove(StorageKeys.history);
  }

  static (List<SummaryModel>, int) _parseHistory(String raw) {
    final models = <SummaryModel>[];
    var skipped = 0;
    for (final entry in jsonDecode(raw) as List<dynamic>) {
      try {
        models.add(SummaryModel.fromJson(entry as Map<String, dynamic>));
      } catch (_) {
        skipped++;
      }
    }
    return (models, skipped);
  }

  Future<void> _writeAll(List<SummaryModel> models) async {
    final json = await compute(_encodeHistory, models);
    await storage.setString(StorageKeys.history, json);
  }

  static String _encodeHistory(List<SummaryModel> models) =>
      jsonEncode(models.map((model) => model.toJson()).toList());
}
