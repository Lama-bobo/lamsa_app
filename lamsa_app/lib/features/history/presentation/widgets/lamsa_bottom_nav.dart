import 'package:flutter/material.dart';
import '../theme/history_colors.dart';

class LamsaBottomNav extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;
  const LamsaBottomNav({super.key, required this.currentIndex, required this.onTap});

  static const _items = [
    (Icons.photo_camera_outlined, 'مباشر'),
    (Icons.mic_none_rounded, 'صوت'),
    (Icons.menu_book_outlined, 'القاموس'),
    (Icons.history_rounded, 'السجل'),
    (Icons.settings_outlined, 'الإعدادات'),
  ];

  @override
  Widget build(BuildContext context) {
    // الترتيب حسب التصميم (يسار ← يمين) بغض النظر عن RTL.
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Container(
        margin: const EdgeInsets.fromLTRB(12, 0, 12, 12),
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: HistoryColors.surface,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: HistoryColors.border),
        ),
        child: Row(
          children: [
            for (var i = 0; i < _items.length; i++)
              Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => onTap(i),
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: i == currentIndex
                            ? HistoryColors.cyan
                            : Colors.transparent,
                      ),
                      child: Icon(_items[i].$1,
                          size: 20,
                          color: i == currentIndex ? HistoryColors.cyan : HistoryColors.textMuted),
                    ),
                    Text(_items[i].$2,
                        style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: i == currentIndex ? Colors.white : HistoryColors.textMuted)),
                  ]),
                ),
              ),
          ],
        ),
      ),
    );
  }
}