import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lamsa_app/core/constants/app_palette.dart';
import '../../domain/entities/app_settings.dart';
import '../theme/settings_colors.dart';
import 'settings_tile.dart';

class SettingsSliderTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final double value; // من 0.5 إلى 1.5
  final ValueChanged<double> onChanged;
  final VoidCallback onChangeEnd;

  const SettingsSliderTile({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
    required this.onChangeEnd,
  });

  @override
  Widget build(BuildContext context) {
    final percent = '${(value * 100).round()}%';
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        children: [
          SettingsTile(
            leading: SettingsIconBox(icon: icon, color: AppPalette.cyan),
            title: title,
            subtitle: subtitle,
            trailing: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: AppPalette.cyan,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(percent,
                  style: GoogleFonts.cairo(
                      fontSize: 11, fontWeight: FontWeight.w800, color: AppPalette.cyan)),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Column(
              children: [
                SliderTheme(
                  data: SliderTheme.of(context).copyWith(
                    trackHeight: 4,
                    activeTrackColor: AppPalette.cyan,
                    inactiveTrackColor: SettingsColors.surfaceLight,
                    thumbColor: Colors.white,
                    overlayColor: AppPalette.cyan,
                  ),
                  child: Slider(
                    min: AppSettings.minSpeechRate,
                    max: AppSettings.maxSpeechRate,
                    value: value.clamp(AppSettings.minSpeechRate, AppSettings.maxSpeechRate),
                    onChanged: onChanged,
                    onChangeEnd: (_) => onChangeEnd(),
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: ['بطيء', 'متوسط', 'سريع']
                      .map((t) => Text(t,
                          style: GoogleFonts.cairo(fontSize: 10, color: SettingsColors.muted)))
                      .toList(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}