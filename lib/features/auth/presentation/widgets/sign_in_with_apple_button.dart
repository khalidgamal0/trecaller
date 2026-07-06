import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';

/// Visual stand-in for iOS `SignInWithAppleButtonView` (UI-only on Android).
class SignInWithAppleButton extends StatelessWidget {
  const SignInWithAppleButton({
    super.key,
    required this.onPressed,
  });

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final background = isDark ? AppColors.darkCard : Colors.black;
    final foreground = Colors.white;

    return SizedBox(
      height: 50,
      width: double.infinity,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: background,
          foregroundColor: foreground,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.apple, color: foreground, size: 22),
            const SizedBox(width: 8),
            Text(
              'المتابعة مع Apple',
              style: AppTextStyles.headline(color: foreground),
            ),
          ],
        ),
      ),
    );
  }
}
