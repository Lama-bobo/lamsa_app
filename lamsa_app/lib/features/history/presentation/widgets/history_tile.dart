import 'package:flutter/material.dart';
import '../../domain/entities/history_item.dart';
import '../theme/history_colors.dart';

class HistoryTile extends StatelessWidget {
  final HistoryItem item;
  final VoidCallback onToggleFavorite;

  const HistoryTile({super.key, required this.item, required this.onToggleFavorite});

  bool get _isSign => item.type == TranslationType.signToText;
  Color get _accent => _isSign ? HistoryColors.cyan : const Color(0xFFF59E0B);
  @override
  Widget build(BuildContext context) {
    final direction = _isSign ? 'إشارة ⬅ نص' : 'صوت ⬅ إشارة';
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        children: [
                    Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: _accent.withAlpha(38),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: _accent.withAlpha(120)),
            ),
            child: Icon(
              _isSign ? Icons.photo_camera_outlined : Icons.mic_none_rounded,
              color: _accent,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.text, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800)),
                const SizedBox(height: 2),
                Text('$direction - ${formatArabicTime(item.createdAt)}',
                    style: const TextStyle(fontSize: 10, color: HistoryColors.textMuted)),
              ],
            ),
          ),
          IconButton(
            onPressed: onToggleFavorite,
            icon: Icon(item.isFavorite ? Icons.star_rounded : Icons.star_border_rounded,
                color: item.isFavorite ? HistoryColors.star : HistoryColors.textMuted),
          ),
        ],
      ),
    );
  }
}

String formatArabicTime(DateTime t) {
  final now = DateTime.now();
  final diff = now.difference(t);
  if (diff.inMinutes < 1) return 'الآن';
  if (diff.inMinutes < 60) {
    final m = diff.inMinutes;
    return m == 1 ? 'منذ دقيقة' : m == 2 ? 'منذ دقيقتين' : 'منذ $m ${m <= 10 ? 'دقائق' : 'دقيقة'}';
  }
  final hour12 = t.hour % 12 == 0 ? 12 : t.hour % 12;
  final clock = '$hour12:${t.minute.toString().padLeft(2, '0')} ${t.hour >= 12 ? 'م' : 'ص'}';
  final today = DateTime(now.year, now.month, now.day);
  final day = DateTime(t.year, t.month, t.day);
  final days = today.difference(day).inDays;
  if (days == 0) return 'اليوم، $clock';
  if (days == 1) return 'أمس، $clock';
  return '${t.day}/${t.month}/${t.year}، $clock';
}