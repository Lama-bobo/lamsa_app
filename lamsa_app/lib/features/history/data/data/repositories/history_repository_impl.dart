import 'package:lamsa_app/features/history/domain/entities/history_item.dart';
import 'package:lamsa_app/features/history/domain/repositories/history_repository.dart';


import '../datasources/history_local_datasource.dart';

class HistoryRepositoryImpl implements HistoryRepository {
  final HistoryLocalDataSource local;
  HistoryRepositoryImpl(this.local);

  @override
  Future<List<HistoryItem>> getAll() async => local.getAll();

  @override
  Future<void> addItem(String text, TranslationType type) =>
      local.addItem(text, type);

  @override
  Future<void> toggleFavorite(String id) => local.toggleFavorite(id);

  @override
  Future<void> clearHistory() => local.clearAll();
}