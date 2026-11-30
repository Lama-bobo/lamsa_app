import 'package:flutter/material.dart';
import 'package:lamsa_app/core/constants/app_palette.dart';

class SettingsColors {
  static Color get surface =>
      AppPalette.pick(const Color(0xFF0D1626), Colors.white);
  static Color get surfaceLight =>
      AppPalette.pick(const Color(0xFF1B2740), const Color(0xFFE2E8F0));
  static Color get border =>
      AppPalette.pick(const Color(0xFF1C2A44), const Color(0xFFD5DEE9));
  static Color get muted =>
      AppPalette.pick(const Color(0xFF7C8BA5), const Color(0xFF526077));
  static const orange = Color(0xFFF59E0B);
  static const purple = Color(0xFF8B5CF6);
}
