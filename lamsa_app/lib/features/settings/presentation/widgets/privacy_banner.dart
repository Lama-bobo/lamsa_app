import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lamsa_app/core/constants/app_colors.dart';
import '../theme/settings_colors.dart';

class PrivacyBanner extends StatelessWidget {
  const PrivacyBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.cyan,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.cyan),
      ),
      child: Row(
        children: [
          const Icon(Icons.shield_outlined, color: AppColors.cyan, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('خصوصيتك أولويتنا',
                    style: GoogleFonts.cairo(
                        fontSize: 13, fontWeight: FontWeight.w800, color: AppColors.cyan)),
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