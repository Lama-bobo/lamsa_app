import 'package:flutter/material.dart';
import 'package:lamsa_app/core/constants/app_colors.dart';
import 'package:lamsa_app/features/live_translation/domain/entities/hand_landmark.dart';

class HandSkeletonPainter extends CustomPainter {
  HandSkeletonPainter({
    required this.landmarks,
    this.color = AppColors.cyan,
  });

  final List<HandLandmark> landmarks;
  final Color color;

  static const int expectedLandmarkCount = 21;
  static const Set<int> _fingertips = {4, 8, 12, 16, 20};

  /// الوصلات بين المفاصل حسب طوبولوجيا MediaPipe Hands.
  static const List<List<int>> connections = [
    [0, 1], [1, 2], [2, 3], [3, 4],
    [0, 5], [5, 6], [6, 7], [7, 8],
    [5, 9], [9, 10], [10, 11], [11, 12],
    [9, 13], [13, 14], [14, 15], [15, 16],
    [13, 17], [0, 17], [17, 18], [18, 19], [19, 20],
  ];

  @override
  void paint(Canvas canvas, Size size) {
    if (landmarks.length != expectedLandmarkCount) return;

    final points = <Offset>[
      for (final l in landmarks) Offset(l.x * size.width, l.y * size.height),
    ];

    final glowLinePaint = Paint()
      ..color = color.withAlpha(90)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 8
      ..strokeCap = StrokeCap.round
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);

    final linePaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;

    for (final c in connections) {
      canvas.drawLine(points[c[0]], points[c[1]], glowLinePaint);
      canvas.drawLine(points[c[0]], points[c[1]], linePaint);
    }

    final jointGlowPaint = Paint()
      ..color = color.withAlpha(110)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);
    final jointFillPaint = Paint()..color = color;
    final jointCorePaint = Paint()..color = Colors.white;

    for (var i = 0; i < points.length; i++) {
      final radius = i == 0 ? 10.0 : (_fingertips.contains(i) ? 6.5 : 5.0);
      canvas.drawCircle(points[i], radius * 1.8, jointGlowPaint);
      canvas.drawCircle(points[i], radius, jointFillPaint);
      canvas.drawCircle(points[i], radius * 0.45, jointCorePaint);
    }
  }

  @override
  bool shouldRepaint(covariant HandSkeletonPainter oldDelegate) {
    return !identical(oldDelegate.landmarks, landmarks) ||
        oldDelegate.color != color;
  }
}