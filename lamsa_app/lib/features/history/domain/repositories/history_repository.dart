import '../entities/history_item.dart';

abstract class HistoryRepository {
  Future<List<HistoryItem>> getAll();
  Future<void> addItem(String text, TranslationType type);
  Future<void> toggleFavorite(String id);
  Future<void> clearHistory();
}