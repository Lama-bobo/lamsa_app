import 'package:flutter/material.dart';
import 'package:lamsa_app/core/constants/app_palette.dart';

class HistoryColors {
  static Color _c(int dark, int light) =>
      AppPalette.pick(Color(dark), Color(light));

  static Color get bg => _c(0xFF070D1A, 0xFFF1F5F9);
  static Color get gradientTop => _c(0xFF0B2A3A, 0xFFD5EEF5);
  static Color get surface => _c(0xFF0D1626, 0xFFFFFFFF);
  static Color get surfaceLight => _c(0xFF1B2740, 0xFFE2E8F0);
  static Color get border => _c(0xFF1C2A44, 0xFFD5DEE9);
  static Color get cyan => _c(0xFF22D3EE, 0xFF0E7490);
  static Color get textStrong => _c(0xFFFFFFFF, 0xFF0F172A);
  static Color get textMuted => _c(0xFF7C8BA5, 0xFF526077);
  static Color get star => _c(0xFFF59E0B, 0xFFB45309);
  static Color get danger => _c(0xFFFB4F6B, 0xFFBE123C);
  static Color get medicalStart => _c(0xFF3A1626, 0xFFFFE4E9);
  static Color get medicalEnd => _c(0xFF1A0F1E, 0xFFFFF1F3);
  static Color get hospitalStart => _c(0xFF0B3A4D, 0xFFCFF1F9);
  static Color get hospitalEnd => _c(0xFF0A1F33, 0xFFE8F8FC);
}
