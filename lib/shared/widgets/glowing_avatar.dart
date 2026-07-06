import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';

class GlowingAvatar extends StatelessWidget {
  const GlowingAvatar({
    super.key,
    required this.child,
    this.radius = 20,
    this.glowColor,
    this.glowSize = 2.5,
  });

  final Widget child;
  final double radius;
  final Color? glowColor;
  final double glowSize;

  factory GlowingAvatar.text({
    required String text,
    double radius = 20,
    Color? glowColor,
    Color? textColor,
  }) {
    return GlowingAvatar(
      radius: radius,
      glowColor: glowColor,
      child: Text(
        text.isNotEmpty ? text[0] : '?',
        style: AppTextStyles.title2(color: textColor ?? glowColor ?? AppColors.glowBlue),
      ),
    );
  }

  factory GlowingAvatar.icon({
    required IconData icon,
    double radius = 20,
    Color? glowColor,
    Color? iconColor,
  }) {
    return GlowingAvatar(
      radius: radius,
      glowColor: glowColor,
      child: Icon(icon, size: radius, color: iconColor ?? glowColor ?? Colors.white),
    );
  }

  @override
  Widget build(BuildContext context) {
    final color = glowColor ?? AppColors.glowBlue;
    return Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.4),
            blurRadius: glowSize * 3,
            spreadRadius: glowSize * 0.5,
          ),
        ],
      ),
      child: CircleAvatar(
        radius: radius,
        backgroundColor: color.withValues(alpha: 0.12),
        child: child,
      ),
    );
  }
}
