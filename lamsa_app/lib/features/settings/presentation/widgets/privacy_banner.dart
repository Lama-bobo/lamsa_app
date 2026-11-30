import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lamsa_app/core/constants/app_palette.dart';
import '../theme/settings_colors.dart';

class PrivacyBanner extends StatelessWidget {
  const PrivacyBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppPalette.cyan,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppPalette.cyan),
      ),
      child: Row(
        children: [
          Icon(Icons.shield_outlined, color: AppPalette.cyan, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('خصوصيتك أولويتنا',
                    style: GoogleFonts.cairo(
                        fontSize: 13, fontWeight: FontWeight.w800, color: AppPalette.cyan)),
                Text('تتم جميع الترجمات على جهازك دون إرسال بياناتك.',
                    style: GoogleFonts.cairo(fontSize: 11, color: SettingsColors.muted)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}