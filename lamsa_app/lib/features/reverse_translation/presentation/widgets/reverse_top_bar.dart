import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lamsa_app/core/constants/app_colors.dart';
import 'package:lamsa_app/features/live_translation/presentation/bloc/painters/widgets/glass_container.dart';

class ReverseTopBar extends StatelessWidget {
  const ReverseTopBar({super.key, required this.onAccessibilityTap});

  final VoidCallback onAccessibilityTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 4),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  'الترجمة العكسية',
                  style: GoogleFonts.cairo(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.cyan,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'التحدث بالعربية',
                  style: GoogleFonts.cairo(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Semantics(
            button: true,
            label: 'مساعدة الوصول الشامل',
            child: GestureDetector(
              onTap: onAccessibilityTap,
              child: const GlassContainer(
                borderRadius: 16,
                child: SizedBox(
                  width: 44,
                  height: 44,
                  child: Icon(
                    Icons.accessibility_new_rounded,
                    color: AppColors.cyan,
                    size: 22,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}