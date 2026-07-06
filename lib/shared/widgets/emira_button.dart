import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../l10n/app_localizations.dart';

enum EmiraButtonSize { small, medium, large }

enum EmiraButtonStyle { filled, outlined }

/// Flutter port of iOS `EmiraButton` + style providers.
class EmiraButton extends StatelessWidget {
  const EmiraButton({
    super.key,
    required this.title,
    required this.onPressed,
    this.backgroundColor,
    this.foregroundColor,
    this.cornerRadius = 10,
    this.minHeight = 50,
    this.style = EmiraButtonStyle.filled,
    this.icon,
    this.isDisabled = false,
  });

  final String title;
  final VoidCallback onPressed;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final double cornerRadius;
  final double minHeight;
  final EmiraButtonStyle style;
  final Widget? icon;
  final bool isDisabled;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final defaultBg = isDark ? AppColors.neonCyan : AppColors.neonBlue;
    final bg = isDisabled
        ? theme.colorScheme.onSurface.withValues(alpha: 0.38)
        : (backgroundColor ?? defaultBg);
    final fg = isDisabled
        ? Colors.white
        : (foregroundColor ?? Colors.white);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: isDisabled
            ? null
            : () {
                HapticFeedback.mediumImpact();
                onPressed();
              },
        borderRadius: BorderRadius.circular(cornerRadius),
        child: Ink(
          decoration: BoxDecoration(
            color: style == EmiraButtonStyle.filled ? bg : Colors.transparent,
            borderRadius: BorderRadius.circular(cornerRadius),
            border: style == EmiraButtonStyle.outlined
                ? Border.all(color: bg, width: 2)
                : null,
            boxShadow: isDisabled
                ? null
                : [
                    BoxShadow(
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.08),
                      blurRadius: 1,
                    ),
                  ],
          ),
          child: SizedBox(
            width: double.infinity,
            height: minHeight,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (icon != null) ...[
                  SizedBox(width: 16, height: 16, child: icon),
                  const SizedBox(width: 8),
                ],
                Text(
                  title,
                  style: AppTextStyles.headline(color: fg),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _GoogleIcon extends StatelessWidget {
  const _GoogleIcon({this.size = 18});

  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CustomPaint(
            size: Size(size, size),
            painter: _GoogleQuadrantPainter(),
          ),
          Container(
            width: size * 0.46,
            height: size * 0.46,
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Text(
              'G',
              style: TextStyle(
                fontSize: size * 0.32,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF4285F4),
                height: 1,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _GoogleQuadrantPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;
    final rect = Rect.fromLTWH(0, 0, size.width, size.height);

    paint.color = const Color(0xFF4285F4); // Blue
    canvas.drawArc(rect, -3.14159, 1.5708, true, paint);

    paint.color = const Color(0xFFEA4335); // Red
    canvas.drawArc(rect, -1.5708, 1.5708, true, paint);

    paint.color = const Color(0xFFFBBC05); // Yellow
    canvas.drawArc(rect, 0, 1.5708, true, paint);

    paint.color = const Color(0xFF34A853); // Green
    canvas.drawArc(rect, 1.5708, 1.5708, true, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Google sign-in pill-shaped button with premium vector icon.
class GoogleSignInButton extends StatefulWidget {
  const GoogleSignInButton({
    super.key,
    required this.onPressed,
    this.isLoading = false,
    this.isDisabled = false,
  });

  final VoidCallback onPressed;
  final bool isLoading;
  final bool isDisabled;

  @override
  State<GoogleSignInButton> createState() => _GoogleSignInButtonState();
}

class _GoogleSignInButtonState extends State<GoogleSignInButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final disabled = widget.isDisabled || widget.isLoading;
    final l10n = AppLocalizations.of(context)!;
    final showBorderGlow = _pressed && !disabled;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      padding: EdgeInsets.all(showBorderGlow ? 2 : 0),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(25),
        gradient: showBorderGlow
            ? const LinearGradient(
                colors: AppColors.neonGradient,
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              )
            : null,
        boxShadow: [
          BoxShadow(
            color: AppColors.neonPink.withAlpha(50),
            blurRadius: 24,
            spreadRadius: 1,
          ),
          BoxShadow(
            color: AppColors.neonCyan.withAlpha(35),
            blurRadius: 40,
            spreadRadius: 3,
          ),
        ],
      ),
      child: Material(
        color: disabled ? const Color(0xFF666666) : Colors.white,
        borderRadius: BorderRadius.circular(showBorderGlow ? 23 : 25),
        child: InkWell(
          onTap: disabled ? null : widget.onPressed,
          onTapDown: disabled ? null : (_) => setState(() => _pressed = true),
          onTapUp: disabled ? null : (_) => setState(() => _pressed = false),
          onTapCancel: () => setState(() => _pressed = false),
          borderRadius: BorderRadius.circular(showBorderGlow ? 23 : 25),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (widget.isLoading)
                  const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.black,
                    ),
                  )
                else
                  const _GoogleIcon(size: 18),
                const SizedBox(width: 8),
                Text(
                  widget.isLoading ? l10n.authSigningIn : l10n.authGoogle,
                  style: AppTextStyles.headline(color: Colors.black),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
