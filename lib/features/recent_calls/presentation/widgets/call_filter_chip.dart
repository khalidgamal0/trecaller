import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';

/// Mirrors iOS `FilterButton` in RecentCallsView.
class CallFilterChip extends StatelessWidget {
  const CallFilterChip({
    super.key,
    required this.title,
    required this.count,
    required this.isSelected,
  });

  final String title;
  final int count;
  final bool isSelected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final accentColor = isDark ? AppColors.neonCyan : AppColors.neonBlue;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: isSelected
            ? accentColor
            : theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        '$title ($count)',
        style: AppTextStyles.subheadline(
          color: isSelected ? Colors.white : theme.colorScheme.onSurface,
          weight: isSelected ? FontWeight.w600 : FontWeight.w400,
        ),
      ),
    );
  }
}
