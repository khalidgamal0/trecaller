import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

class GradientCard extends StatelessWidget {
  const GradientCard({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.borderRadius = 16,
    this.borderWidth = 1.5,
  });

  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final double borderRadius;
  final double borderWidth;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      margin: margin,
      decoration: AppTheme.gradientBorderDecoration(
        borderRadius: borderRadius,
        borderWidth: borderWidth,
        isLight: !isDark,
      ),
      child: Container(
        decoration: AppTheme.gradientBorderInnerDecoration(
          borderRadius: borderRadius,
          borderWidth: borderWidth,
          isLight: !isDark,
        ),
        padding: padding ?? const EdgeInsets.all(16),
        child: child,
      ),
    );
  }
}
