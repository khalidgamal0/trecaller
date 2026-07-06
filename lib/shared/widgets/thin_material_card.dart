import 'dart:ui';

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

/// Approximates SwiftUI `.thinMaterial` panels in SearchView / HomeView.
class ThinMaterialCard extends StatelessWidget {
  const ThinMaterialCard({
    super.key,
    required this.child,
    this.borderRadius = 10,
    this.padding,
    this.margin,
  });

  final Widget child;
  final double borderRadius;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final blur = isDark ? 24.0 : 16.0;

    final cardBorderRadius = BorderRadius.circular(borderRadius);

    Widget inner = BackdropFilter(
      filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
      child: Container(
        padding: padding,
        decoration: BoxDecoration(
          color: isDark
              ? AppColors.darkCard
              : Colors.white,
          borderRadius: cardBorderRadius,
          border: Border.all(
            color: isDark
                ? Colors.transparent
                : AppColors.lightCardBorder,
          ),
        ),
        child: child,
      ),
    );

    if (isDark) {
      inner = Container(
        padding: const EdgeInsets.all(1.5),
        decoration: BoxDecoration(
          borderRadius: cardBorderRadius,
          gradient: const LinearGradient(
            colors: AppColors.neonGradient,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: inner,
      );
    }

    return Container(
      margin: margin,
      decoration: BoxDecoration(
        borderRadius: cardBorderRadius,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.06),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: inner,
    );
  }
}
