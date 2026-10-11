import 'package:flutter/material.dart';
import '../theme/history_colors.dart';

class HistoryHeader extends StatelessWidget {
  const HistoryHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('نشاطك',
                  style: TextStyle(color: HistoryColors.cyan, fontSize: 12, fontWeight: FontWeight.w600)),
              Text('السجل والمفضلة', style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800)),
            ],
          ),
        ),
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: HistoryColors.cyan,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: HistoryColors.cyan),
          ),
          child: const Icon(Icons.history_rounded, color: HistoryColors.cyan, size: 22),
        ),
      ],
    );
  }
}