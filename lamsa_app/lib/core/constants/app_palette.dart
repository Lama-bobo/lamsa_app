import 'package:flutter/material.dart';
import 'package:lamsa_app/core/constants/app_colors.dart';

/// ألوان الشاشات حسب الوضع (داكن/فاتح).
///
/// شاشة الكاميرا والشريط السفلي يستخدمان [AppColors] مباشرةً لأنهما داكنان دائماً.
/// تُضبط [isDark] من main.dart، وتُعاد بناء الشاشات عند تغييرها (HomeShellScreen).
abstract final class AppPalette {
  static bool isDark = true;

  static Color pick(Color dark, Color light) => isDark ? dark : light;

  static Color get background =>
      pick(AppColors.background, const Color(0xFFF8FAFC));
  static Color get backgroundDeep =>
      pick(AppColors.backgroundDeep, const Color(0xFFE8EEF5));
  static Color get textPrimary =>
      pick(AppColors.textPrimary, const Color(0xFF0F172A));
  static Color get textSecondary =>
      pick(AppColors.textSecondary, const Color(0xFF475569));
  static Color get glassFill =>
      pick(AppColors.glassFill, const Color(0xCCFFFFFF));
  static Color get glassBorder =>
      pick(AppColors.glassBorder, const Color(0x290F172A));

  // درجات أغمق في الوضع الفاتح ليبقى النص الملوّن مقروءاً.
  static Color get cyan => pick(AppColors.cyan, const Color(0xFF0E7490));
  static Color get green => pick(AppColors.green, const Color(0xFF047857));
  static Color get orange => pick(AppColors.orange, const Color(0xFFB45309));

  /// لون النص/الأيقونة فوق خلفية ملوّنة.
  static Color get onAccent => pick(AppColors.backgroundDeep, Colors.white);
}
