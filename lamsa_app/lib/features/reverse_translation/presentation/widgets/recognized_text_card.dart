import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lamsa_app/core/constants/app_colors.dart';
import 'package:lamsa_app/features/live_translation/presentation/bloc/painters/widgets/glass_container.dart';

class RecognizedTextCard extends StatelessWidget {
  const RecognizedTextCard({
    super.key,
    required this.text,
    required this.isSpeaking,
    required this.onSpeakTap,
  });

  final String text;
  final bool isSpeaking;
  final VoidCallback onSpeakTap;

  @override
  Widget build(BuildContext context) {
    final hasText = text.isNotEmpty;

    return GlassContainer(
      borderRadius: 22,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'النص المتعرَّف عليه',
                      style: GoogleFonts.cairo(
                        fontSize: 11,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(width: 6),
                    const Icon(
                      Icons.format_quote_rounded,
                      size: 14,
                      color: AppColors.textSecondary,
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  hasText ? text : 'لم يُسجَّل نص بعد',
                  textAlign: TextAlign.right,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.cairo(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: hasText
                        ? AppColors.textPrimary
                        : AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Semantics(
            button: true,
            label: 'نطق النص',
            child: GestureDetector(
              onTap: hasText ? onSpeakTap : null,
              child: Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isSpeaking
                      ? AppColors.orange
                      : AppColors.glassFill,
                  border: Border.all(
                    color: isSpeaking
                        ? Colors.transparent
                        : AppColors.glassBorder,
                  ),
                ),
                child: Icon(
                  isSpeaking
                      ? Icons.volume_up_rounded
                      : Icons.volume_up_outlined,
                  color: isSpeaking
                      ? AppColors.backgroundDeep
                      : AppColors.textPrimary,
                  size: 20,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}