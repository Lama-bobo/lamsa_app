import 'package:flutter/material.dart';
import '../bloc/history_bloc.dart';
import '../theme/history_colors.dart';

class HistorySegmentedTabs extends StatelessWidget {
  final HistoryTab selected;
  final int savedCount;
  final ValueChanged<HistoryTab> onChanged;

  const HistorySegmentedTabs({
    super.key,
    required this.selected,
    required this.savedCount,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: HistoryColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: HistoryColors.border),
      ),
      child: Row(
        children: [
          _seg('السجل الأخير', HistoryTab.recent),
          _seg('العبارات المحفوظة', HistoryTab.saved, badge: savedCount),
        ],
      ),
    );
  }

  Widget _seg(String label, HistoryTab tab, {int? badge}) {
    final active = selected == tab;
    return Expanded(
      child: GestureDetector(
        onTap: () => onChanged(tab),
        behavior: HitTestBehavior.opaque,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 11),
          decoration: BoxDecoration(
            color: active ? HistoryColors.surfaceLight : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(label,
                  style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: active ? HistoryColors.textStrong : HistoryColors.textMuted)),
              if (badge != null) ...[
                const SizedBox(width: 6),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                  decoration: BoxDecoration(
                      color: HistoryColors.surfaceLight, borderRadius: BorderRadius.circular(8)),
                  child: Text('$badge',
                      style: TextStyle(fontSize: 11, color: HistoryColors.textMuted)),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}