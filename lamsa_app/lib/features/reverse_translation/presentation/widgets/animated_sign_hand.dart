import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:lamsa_app/core/constants/app_colors.dart';

/// أنيميشن بديل (Placeholder) لحركة الإشارة: يد متوهجة مع أقواس دوّارة.
/// عند اكتمال ربط فيديو/نموذج ثلاثي الأبعاد حقيقي، استبدلي هذا الودجت فقط.
class AnimatedSignHand extends StatefulWidget {
  const AnimatedSignHand({
    super.key,
    required this.replayTick,
    required this.speedMultiplier,
  });

  final int replayTick;
  final double speedMultiplier;

  @override
  State<AnimatedSignHand> createState() => _AnimatedSignHandState();
}

class _AnimatedSignHandState extends State<AnimatedSignHand>
    with TickerProviderStateMixin {
  late final AnimationController _rotationController = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 4),
  )..repeat();

  late final AnimationController _pulseController = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 550),
  );
  late final Animation<double> _pulseAnimation = TweenSequence<double>([
    TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.14), weight: 45),
    TweenSequenceItem(tween: Tween(begin: 1.14, end: 1.0), weight: 55),
  ]).animate(CurvedAnimation(parent: _pulseController, curve: Curves.easeOut));

  @override
  void didUpdateWidget(covariant AnimatedSignHand oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.replayTick != oldWidget.replayTick) {
      _pulseController.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _rotationController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([_rotationController, _pulseAnimation]),
      builder: (context, child) {
        final angle =
            _rotationController.value * 2 * math.pi * widget.speedMultiplier;
        return Transform.scale(
          scale: _pulseAnimation.value,
          child: CustomPaint(
            painter: _OrbitArcsPainter(angle: angle),
            child: child,
          ),
        );
      },
      child: SizedBox(
        width: 190,
        height: 190,
        child: Center(
          child: Container(
            width: 96,
            height: 96,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  AppColors.orange.withAlpha(60),
                  Colors.transparent,
                ],
              ),
            ),
            child: const Icon(
              Icons.back_hand_rounded,
              color: AppColors.orange,
              size: 56,
            ),
          ),
        ),
      ),
    );
  }
}

class _OrbitArcsPainter extends CustomPainter {
  _OrbitArcsPainter({required this.angle});

  final double angle;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);

    void drawArc(double radius, double sweep, double widthFactor, double offset) {
      final rect = Rect.fromCircle(center: center, radius: radius);
      final paint = Paint()
        ..color = AppColors.cyan.withAlpha(160)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2);
      canvas.drawArc(rect, angle * widthFactor + offset, sweep, false, paint);
    }

    drawArc(72, 1.9, 1.0, 0);
    drawArc(72, 1.4, 1.0, math.pi);
    drawArc(90, 1.1, -0.6, math.pi / 2);
  }

  @override
  bool shouldRepaint(covariant _OrbitArcsPainter oldDelegate) =>
      oldDelegate.angle != angle;
}