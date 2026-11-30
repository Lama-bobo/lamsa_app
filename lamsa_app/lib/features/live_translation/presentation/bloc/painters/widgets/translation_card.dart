import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lamsa_app/core/constants/app_colors.dart';
import 'package:lamsa_app/features/live_translation/presentation/bloc/painters/widgets/glass_container.dart';

class TranslationCard extends StatelessWidget {
  const TranslationCard({
    super.key,
    required this.text,
    required this.confidence,
  });

  final String text;
  final double confidence;

  @override
  Widget build(BuildContext context) {
    final percent = (confidence * 100).round();
    final confidenceColor =
        confidence >= 0.9 ? AppColors.green : AppColors.orange;
    final isEmpty = text.isEmpty;

    return GlassContainer(
      fillColor: AppColors.glassFill,
      borderColor: AppColors.glassBorder,
      borderRadius: 28,
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'الترجمة الفورية',
                style: GoogleFonts.cairo(
                  fontSize: 13,
                  color: AppColors.textSecondary,
                ),
              ),
              const Spacer(),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: confidenceColor.withAlpha(40),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: confidenceColor.withAlpha(120)),
                ),
                child: Text(
                  'دقة التعرف $percent%',
                  style: GoogleFonts.cairo(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: confidenceColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ConstrainedBox(
            // الجملة الطويلة تتمرّر ويبقى آخرها ظاهراً.
            constraints: const BoxConstraints(maxHeight: 130),
            child: SingleChildScrollView(
              reverse: true,
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                layoutBuilder: (current, previous) => Stack(
                  alignment: AlignmentDirectional.centerStart,
                  children: [...previous, if (current != null) current],
                ),
                child: Text(
                  isEmpty ? 'أظهر يدك أمام الكاميرا لبدء الترجمة…' : text,
                  key: ValueKey<String>(text),
                  style: GoogleFonts.cairo(
                    fontSize: isEmpty ? 16 : 28,
                    fontWeight: isEmpty ? FontWeight.w500 : FontWeight.w800,
                    color: isEmpty
                        ? AppColors.textSecondary
                        : AppColors.textPrimary,
                    height: 1.4,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: confidence.clamp(0.0, 1.0),
              minHeight: 4,
              backgroundColor: const Color(0x1FFFFFFF),
              valueColor: AlwaysStoppedAnimation<Color>(confidenceColor),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              const Icon(
                Icons.graphic_eq_rounded,
                size: 16,
                color: AppColors.cyan,
              ),
              const SizedBox(width: 6),
              Text(
                'العربية الفصحى',
                style: GoogleFonts.cairo(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}