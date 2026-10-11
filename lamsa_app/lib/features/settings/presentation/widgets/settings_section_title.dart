import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/settings_colors.dart';

class SettingsSectionTitle extends StatelessWidget {
  final String title;
  final IconData icon;
  const SettingsSectionTitle({super.key, required this.title, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 18, bottom: 8, right: 4),
      child: Row(
        children: [
          Text(title,
              style: GoogleFonts.cairo(
                  fontSize: 12, fontWeight: FontWeight.w700, color: SettingsColors.muted)),
          const SizedBox(width: 6),
          Icon(icon, size: 16, color: SettingsColors.muted),
        ],
      ),
    );
  }
}