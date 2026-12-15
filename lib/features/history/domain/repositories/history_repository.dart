import '../entities/history_entry.dart';

abstract class HistoryRepository {
  Future<List<HistoryEntry>> getAll();

  Future<HistoryEntry?> latest();

  Future<void> save(HistoryEntry entry);

  Future<void> delete(String id);

  Future<void> clearAll();
}
