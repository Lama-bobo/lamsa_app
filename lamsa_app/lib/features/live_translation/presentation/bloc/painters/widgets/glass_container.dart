import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:lamsa_app/core/constants/app_palette.dart';

class GlassContainer extends StatelessWidget {
  const GlassContainer({
    super.key,
    required this.child,
    this.borderRadius = 24,
    this.padding = EdgeInsets.zero,
    this.blurSigma = 18,
    this.fillColor,
    this.borderColor,
  });

  final Widget child;
  final double borderRadius;
  final EdgeInsetsGeometry padding;
  final double blurSigma;
  /// null = لون الوضع الحالي (داكن/فاتح).
  final Color? fillColor;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(borderRadius);
    return ClipRRect(
      borderRadius: radius,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            color: fillColor ?? AppPalette.glassFill,
            borderRadius: radius,
            border: Border.all(color: borderColor ?? AppPalette.glassBorder),
          ),
          child: child,
        ),
      ),
    );
  }
}