import 'package:flutter/material.dart';
import '../bloc/history_bloc.dart';
import '../theme/history_colors.dart';

class HistoryFilterBar extends StatelessWidget {
  final HistoryFilter selected;
  final ValueChanged<HistoryFilter> onChanged;
  final VoidCallback onClear;

  const HistoryFilterBar({
    super.key,
    required this.selected,
    required this.onChanged,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            color: HistoryColors.surface,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: HistoryColors.border),
          ),
          child: Row(children: [
            _chip('الأحدث', HistoryFilter.latest),
            _chip('الأكثر استخداماً', HistoryFilter.mostUsed),
          ]),
        ),
        const Spacer(),
        GestureDetector(
          onTap: onClear,
          child: Row(children: [
            Icon(Icons.delete_outline_rounded, color: HistoryColors.danger, size: 16),
            const SizedBox(width: 4),
            Text('مسح',
                style: TextStyle(color: HistoryColors.danger, fontSize: 12, fontWeight: FontWeight.w700)),
          ]),
        ),
      ],
    );
  }

  Widget _chip(String label, HistoryFilter f) {
    final active = selected == f;
    return GestureDetector(
      onTap: () => onChanged(f),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: active ? HistoryColors.surfaceLight : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(label,
            style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: active ? HistoryColors.textStrong : HistoryColors.textMuted)),
      ),
    );
  }
}