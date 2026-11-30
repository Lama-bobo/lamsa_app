import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lamsa_app/core/constants/app_colors.dart';
import 'package:lamsa_app/core/constants/app_palette.dart';
import 'package:lamsa_app/features/home/presentation/cubit/home_nav_cubit.dart';
import 'package:lamsa_app/features/live_translation/presentation/bloc/painters/widgets/glass_container.dart';

class LamsaBottomNavBar extends StatelessWidget {
  const LamsaBottomNavBar({
    super.key,
    required this.currentTab,
    required this.onTabSelected,
  });

  final HomeTab currentTab;
  final ValueChanged<HomeTab> onTabSelected;

  /// الترتيب من اليمين لليسار (لأن الاتجاه RTL): مباشر، صوت، القاموس، السجل، الإعدادات.
  static const List<_NavItemData> _items = [
    _NavItemData(HomeTab.live, Icons.camera_alt_rounded, 'مباشر'),
    _NavItemData(HomeTab.voice, Icons.mic_rounded, 'صوت'),
    _NavItemData(HomeTab.dictionary, Icons.menu_book_rounded, 'القاموس'),
    _NavItemData(HomeTab.history, Icons.history_rounded, 'السجل'),
    _NavItemData(HomeTab.settings, Icons.settings_rounded, 'الإعدادات'),
  ];

  @override
  Widget build(BuildContext context) {
    return GlassContainer(
      borderRadius: 30,
      blurSigma: 22,
      // الشريط داكن دائماً؛ أكثر عتامة فوق الشاشات الفاتحة.
      fillColor: AppPalette.isDark || currentTab == HomeTab.live
          ? const Color(0x66101A2E)
          : const Color(0xF0101A2E),
      borderColor: AppColors.glassBorder,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      child: Row(
        children: [
          for (final item in _items)
            _NavItem(
              data: item,
              selected: item.tab == currentTab,
              onTap: () => onTabSelected(item.tab),
            ),
        ],
      ),
    );
  }
}

class _NavItemData {
  const _NavItemData(this.tab, this.icon, this.label);

  final HomeTab tab;
  final IconData icon;
  final String label;
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.data,
    required this.selected,
    required this.onTap,
  });

  final _NavItemData data;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppColors.cyan : AppColors.textSecondary;

    return Expanded(
      child: Semantics(
        button: true,
        selected: selected,
        label: data.label,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                curve: Curves.easeOut,
                width: 44,
                height: 40,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: selected
                      ? AppColors.cyan.withAlpha(45)
                      : Colors.transparent,
                ),
                child: Icon(data.icon, size: 22, color: color),
              ),
              const SizedBox(height: 2),
              Text(
                data.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.cairo(
                  fontSize: 11,
                  fontWeight: selected ? FontWeight.w800 : FontWeight.w500,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}