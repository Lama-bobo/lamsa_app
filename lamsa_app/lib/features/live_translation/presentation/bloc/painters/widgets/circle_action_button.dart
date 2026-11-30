import 'package:flutter/material.dart';
import 'package:lamsa_app/core/constants/app_colors.dart';
import 'package:lamsa_app/features/live_translation/presentation/bloc/painters/widgets/glass_container.dart';

class CircleActionButton extends StatelessWidget {
  const CircleActionButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.size = 56,
    this.isPrimary = false,
    this.accentColor = AppColors.cyan,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;
  final double size;
  final bool isPrimary;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    final Widget visual = isPrimary
        ? AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: accentColor,
              boxShadow: [
                BoxShadow(
                  color: accentColor.withAlpha(110),
                  blurRadius: 18,
                  spreadRadius: 1,
                ),
              ],
            ),
            child: Icon(icon, color: AppColors.backgroundDeep, size: size * 0.44),
          )
        : GlassContainer(
      fillColor: AppColors.glassFill,
      borderColor: AppColors.glassBorder,
            borderRadius: size / 2,
            child: SizedBox(
              width: size,
              height: size,
              child: Icon(icon, color: AppColors.textPrimary, size: size * 0.42),
            ),
          );

    return Tooltip(
      message: tooltip,
      child: Semantics(
        button: true,
        label: tooltip,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onPressed,
          child: visual,
        ),
      ),
    );
  }
}