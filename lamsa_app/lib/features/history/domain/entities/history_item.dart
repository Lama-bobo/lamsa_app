import 'package:equatable/equatable.dart';

enum TranslationType { signToText, voiceToSign }

class HistoryItem extends Equatable {
  final String id;
  final String text;
  final TranslationType type;
  final DateTime createdAt;
  final bool isFavorite;
  final int usageCount;

  const HistoryItem({
    required this.id,
    required this.text,
    required this.type,
    required this.createdAt,
    this.isFavorite = false,
    this.usageCount = 1,
  });

  HistoryItem copyWith({bool? isFavorite, int? usageCount}) => HistoryItem(
        id: id,
        text: text,
        type: type,
        createdAt: createdAt,
        isFavorite: isFavorite ?? this.isFavorite,
        usageCount: usageCount ?? this.usageCount,
      );

  @override
  List<Object?> get props => [id, text, type, createdAt, isFavorite, usageCount];
}