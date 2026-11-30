import 'package:flutter/material.dart';
import 'package:lamsa_app/core/constants/app_palette.dart';

/// أيقونة يد بديلة (Placeholder) لكل بطاقة إشارة، مع مؤشر حركة زخرفي صغير.
/// عند توفر أصول حقيقية (Lottie/فيديو) استبدلي هذا الودجت فقط.
class SignHandGlyph extends StatelessWidget {
  const SignHandGlyph({super.key, this.size = 72});

  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  AppPalette.cyan.withAlpha(40),
                  Colors.transparent,
                ],
              ),
            ),
          ),
          Icon(
            Icons.back_hand_rounded,
            color: AppPalette.orange,
            size: size * 0.5,
          ),
          Positioned(
            top: 2,
            right: size * 0.14,
            child: Icon(
              Icons.sync_rounded,
              size: size * 0.22,
              color: AppPalette.cyan.withAlpha(200),
            ),
          ),
        ],
      ),
    );
  }
}