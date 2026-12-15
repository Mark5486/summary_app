import '../../domain/entities/history_entry.dart';
import '../../domain/repositories/history_repository.dart';
import '../datasources/history_local_data_source.dart';
import '../models/summary_model.dart';

class HistoryRepositoryImpl implements HistoryRepository {
  final HistoryLocalDataSource localDataSource;

  const HistoryRepositoryImpl(this.localDataSource);

  @override
  Future<List<HistoryEntry>> getAll() => localDataSource.loadAll();

  @override
  Future<HistoryEntry?> latest() async {
    final all = await localDataSource.loadAll();
    return all.isEmpty ? null : all.first;
  }

  @override
  Future<void> save(HistoryEntry entry) =>
      localDataSource.save(SummaryModel.fromEntity(entry));

  @override
  Future<void> delete(String id) => localDataSource.delete(id);

  @override
  Future<void> clearAll() => localDataSource.clearAll();
}
