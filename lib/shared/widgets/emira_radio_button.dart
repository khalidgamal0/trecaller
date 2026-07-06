import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

/// Flutter port of iOS `EmiraRadioButton`.
class EmiraRadioButton extends StatelessWidget {
  const EmiraRadioButton({
    super.key,
    required this.isSelected,
    required this.onTap,
    this.color,
  });

  final bool isSelected;
  final VoidCallback onTap;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final effectiveColor = color ?? (isDark ? AppColors.neonCyan : AppColors.neonBlue);
    final borderColor =
        isSelected ? effectiveColor : theme.colorScheme.onSurfaceVariant;

    return Semantics(
      value: isSelected ? 'Selected' : 'Not selected',
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeInOut,
          width: 20,
          height: 20,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: borderColor, width: 2),
          ),
          child: Center(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              width: 12,
              height: 12,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isSelected ? effectiveColor : Colors.transparent,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
