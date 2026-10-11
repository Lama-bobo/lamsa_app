import '../entities/history_item.dart';
import '../repositories/history_repository.dart';

class GetHistory {
  final HistoryRepository repo;
  const GetHistory(this.repo);
  Future<List<HistoryItem>> call() => repo.getAll();
}

class AddHistoryItem {
  final HistoryRepository repo;
  const AddHistoryItem(this.repo);
  Future<void> call(String text, TranslationType type) => repo.addItem(text, type);
}

class ToggleFavorite {
  final HistoryRepository repo;
  const ToggleFavorite(this.repo);
  Future<void> call(String id) => repo.toggleFavorite(id);
}

class ClearHistory {
  final HistoryRepository repo;
  const ClearHistory(this.repo);
  Future<void> call() => repo.clearHistory();
}