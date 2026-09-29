import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lamsa_app/core/constants/app_colors.dart';
import 'package:lamsa_app/features/dictionary/domain/entities/sign.dart';
import 'package:lamsa_app/features/dictionary/presentation/widgets/sign_hand_glyph.dart';
import 'package:lamsa_app/features/live_translation/presentation/bloc/painters/widgets/glass_container.dart';

class SignCard extends StatelessWidget {
  const SignCard({
    super.key,
    required this.sign,
    required this.isFavorite,
    required this.onTap,
    required this.onFavoriteToggle,
    required this.onPlayPreview,
  });

  final Sign sign;
  final bool isFavorite;
  final VoidCallback onTap;
  final VoidCallback onFavoriteToggle;
  final VoidCallback onPlayPreview;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: GlassContainer(
        borderRadius: 22,
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Semantics(
                  button: true,
                  label: isFavorite ? 'إزالة من المفضلة' : 'إضافة للمفضلة',
                  child: GestureDetector(
                    onTap: onFavoriteToggle,
                    child: Icon(
                      isFavorite ? Icons.star_rounded : Icons.star_border_rounded,
                      size: 20,
                      color: isFavorite
                          ? AppColors.orange
                          : AppColors.textSecondary,
                    ),
                  ),
                ),
                const Spacer(),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.cyan.withAlpha(35),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.cyan.withAlpha(110)),
                  ),
                  child: Text(
                    sign.typeTag,
                    style: GoogleFonts.cairo(
                      fontSize: 9.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.cyan,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            const Align(
              alignment: Alignment.center,
              child: SignHandGlyph(size: 68),
            ),
            const SizedBox(height: 6),
            Text(
              sign.title,
              textAlign: TextAlign.center,
              style: GoogleFonts.cairo(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              sign.subtitle,
              textAlign: TextAlign.center,
              style: GoogleFonts.cairo(
                fontSize: 11.5,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Semantics(
                  button: true,
                  label: 'تشغيل معاينة الإشارة',
                  child: GestureDetector(
                    onTap: onPlayPreview,
                    child: Container(
                      width: 30,
                      height: 30,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.cyan,
                      ),
                      child: const Icon(
                        Icons.play_arrow_rounded,
                        color: AppColors.backgroundDeep,
                        size: 18,
                      ),
                    ),
                  ),
                ),
                const Spacer(),
              ],
            ),
          ],
        ),
      ),
    );
  }
}