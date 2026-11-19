import 'package:hive/hive.dart';
import 'package:lamsa_app/features/history/domain/entities/history_item.dart';

import '../models/history_item_model.dart';

class HistoryLocalDataSource {
  static const boxName = 'history_box';
  final Box<HistoryItemModel> _box;
  HistoryLocalDataSource(this._box);

  /// جلب السجل كامل، مرتب من الأحدث للأقدم
  List<HistoryItem> getAll() {
    final list = _box.values.map((m) => m.toEntity()).toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  /// إضافة ترجمة جديدة.
  /// إذا نفس النص ونفس النوع موجود، بنحدّث وقته وبنزيد عدّاد الاستخدام
  /// (بيحافظ على المفضلة) بدل ما نكرّر العنصر.
  Future<void> addItem(String text, TranslationType type) async {
    final clean = text.trim();
    if (clean.isEmpty) return;

    final existing = _box.values.where(
      (m) => m.text == clean && m.translationType == type.index,
    );

    if (existing.isNotEmpty) {
      final old = existing.first;
      await _box.put(
        old.id,
        old.copyWith(timestamp: DateTime.now(), usageCount: old.usageCount + 1),
      );
      return;
    }

    final now = DateTime.now();
    final id = now.microsecondsSinceEpoch.toString();
    await _box.put(
      id,
      HistoryItemModel(
        id: id,
        text: clean,
        translationType: type.index,
        timestamp: now,
      ),
    );
  }

  /// تبديل المفضلة (نجمة ممتلئة/فارغة)
  Future<void> toggleFavorite(String id) async {
    final m = _box.get(id);
    if (m == null) return;
    await _box.put(id, m.copyWith(isFavorite: !m.isFavorite));
  }

  /// مسح السجل بالكامل
   Future<void> clearAll() async {
    final ids = _box.values
        .where((m) => !m.isFavorite)
        .map((m) => m.id)
        .toList();
    await _box.deleteAll(ids);
  }

  /// بيانات تجريبية أول تشغيل فقط (احذفيها لاحقاً)
  Future<void> seedIfEmpty() async {
    if (_box.isNotEmpty) return;
    final now = DateTime.now();
    final y = DateTime(now.year, now.month, now.day).subtract(const Duration(days: 1));
    final seed = [
      HistoryItemModel(id: '1', text: 'مرحباً، كيف حالك؟', translationType: 0,
          timestamp: now.subtract(const Duration(minutes: 2)), isFavorite: true, usageCount: 5),
      HistoryItemModel(id: '2', text: 'أحتاج إلى المساعدة', translationType: 1,
          timestamp: now.subtract(const Duration(minutes: 18)), usageCount: 3),
      HistoryItemModel(id: '3', text: 'شكراً جزيلاً لك', translationType: 0,
          timestamp: y.add(const Duration(hours: 20, minutes: 42)), usageCount: 8),
      HistoryItemModel(id: '4', text: 'سأعود قريباً', translationType: 1,
          timestamp: y.add(const Duration(hours: 18, minutes: 15)), isFavorite: true, usageCount: 2),
    ];
    for (final m in seed) {
      await _box.put(m.id, m);
    }
  }
}