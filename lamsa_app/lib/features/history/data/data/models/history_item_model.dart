import 'package:hive/hive.dart';
import 'package:lamsa_app/features/history/domain/entities/history_item.dart';


/// النموذج المخزَّن في Hive
class HistoryItemModel {
  final String id;
  final String text;

  /// 0 = إشارة إلى نص، 1 = صوت إلى إشارة (index تبع TranslationType)
  final int translationType;
  final DateTime timestamp;
  final bool isFavorite;
  final int usageCount;

  const HistoryItemModel({
    required this.id,
    required this.text,
    required this.translationType,
    required this.timestamp,
    this.isFavorite = false,
    this.usageCount = 1,
  });

  factory HistoryItemModel.fromEntity(HistoryItem e) => HistoryItemModel(
        id: e.id,
        text: e.text,
        translationType: e.type.index,
        timestamp: e.createdAt,
        isFavorite: e.isFavorite,
        usageCount: e.usageCount,
      );

  HistoryItem toEntity() => HistoryItem(
        id: id,
        text: text,
        type: TranslationType.values[translationType],
        createdAt: timestamp,
        isFavorite: isFavorite,
        usageCount: usageCount,
      );

  HistoryItemModel copyWith({
    DateTime? timestamp,
    bool? isFavorite,
    int? usageCount,
  }) =>
      HistoryItemModel(
        id: id,
        text: text,
        translationType: translationType,
        timestamp: timestamp ?? this.timestamp,
        isFavorite: isFavorite ?? this.isFavorite,
        usageCount: usageCount ?? this.usageCount,
      );
}

/// Hive Adapter مكتوب يدوياً (بدون build_runner)
class HistoryItemAdapter extends TypeAdapter<HistoryItemModel> {
  @override
  final int typeId = 1;

  @override
  HistoryItemModel read(BinaryReader reader) {
    final n = reader.readByte();
    final f = <int, dynamic>{
      for (var i = 0; i < n; i++) reader.readByte(): reader.read(),
    };
    return HistoryItemModel(
      id: f[0] as String,
      text: f[1] as String,
      translationType: f[2] as int,
      timestamp: f[3] as DateTime,
      isFavorite: f[4] as bool,
      usageCount: (f[5] as int?) ?? 1,
    );
  }

  @override
  void write(BinaryWriter writer, HistoryItemModel obj) {
    writer
      ..writeByte(6) // عدد الحقول
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.text)
      ..writeByte(2)
      ..write(obj.translationType)
      ..writeByte(3)
      ..write(obj.timestamp)
      ..writeByte(4)
      ..write(obj.isFavorite)
      ..writeByte(5)
      ..write(obj.usageCount);
  }
}