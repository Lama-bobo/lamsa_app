import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lamsa_app/core/constants/app_palette.dart';
import 'package:lamsa_app/features/live_translation/presentation/bloc/painters/widgets/glass_container.dart';
import 'package:lamsa_app/features/reverse_translation/presentation/bloc/reverse_translation_bloc.dart';
import 'package:lamsa_app/features/reverse_translation/presentation/widgets/animated_sign_hand.dart';

class SignAnimationCard extends StatelessWidget {
  const SignAnimationCard({
    super.key,
    required this.phrase,
    required this.speed,
    required this.replayTick,
    required this.onReplay,
    required this.onSpeedChanged,
  });

  final String phrase;
  final PlaybackSpeed speed;
  final int replayTick;
  final VoidCallback onReplay;
  final ValueChanged<PlaybackSpeed> onSpeedChanged;

  @override
  Widget build(BuildContext context) {
    final hasPhrase = phrase.isNotEmpty;

    return GlassContainer(
      borderRadius: 28,
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 14),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      'الإشارة المتحركة',
                      style: GoogleFonts.cairo(
                        fontSize: 12,
                        color: AppPalette.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      hasPhrase ? phrase : 'بانتظار الكلام…',
                      textAlign: TextAlign.right,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.cairo(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: AppPalette.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Semantics(
                button: true,
                label: 'تشغيل الإشارة',
                child: GestureDetector(
                  onTap: hasPhrase ? onReplay : null,
                  child: Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: hasPhrase
                          ? AppPalette.cyan
                          : AppPalette.glassFill,
                    ),
                    child: Icon(
                      Icons.play_arrow_rounded,
                      color: hasPhrase
                          ? AppPalette.onAccent
                          : AppPalette.textSecondary,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          AnimatedSignHand(replayTick: replayTick, speedMultiplier: speed.multiplier),
          const SizedBox(height: 6),
          Row(
            children: [
              Semantics(
                button: true,
                label: 'إعادة الحركة',
                child: GestureDetector(
                  onTap: hasPhrase ? onReplay : null,
                  child: Row(
                    children: [
                      Text(
                        'إعادة الحركة',
                        style: GoogleFonts.cairo(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: hasPhrase
                              ? AppPalette.cyan
                              : AppPalette.textSecondary,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Icon(
                        Icons.replay_rounded,
                        size: 18,
                        color: hasPhrase
                            ? AppPalette.cyan
                            : AppPalette.textSecondary,
                      ),
                    ],
                  ),
                ),
              ),
              const Spacer(),
              _SpeedToggle(current: speed, onChanged: onSpeedChanged),
            ],
          ),
        ],
      ),
    );
  }
}

class _SpeedToggle extends StatelessWidget {
  const _SpeedToggle({required this.current, required this.onChanged});

  final PlaybackSpeed current;
  final ValueChanged<PlaybackSpeed> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: AppPalette.glassFill,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppPalette.glassBorder),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: PlaybackSpeed.values.map((speed) {
          final selected = speed == current;
          return GestureDetector(
            onTap: () => onChanged(speed),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: selected ? AppPalette.cyan : Colors.transparent,
                borderRadius: BorderRadius.circular(9),
              ),
              child: Text(
                speed.label,
                style: GoogleFonts.cairo(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: selected
                      ? AppPalette.onAccent
                      : AppPalette.textSecondary,
                ),
              ),
            ),
          );
        }).toList(growable: false),
      ),
    );
  }
}