import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';

/// UI-only — mirrors iOS `AppearanceModesView`.
class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  static const _options = [
    (Icons.wb_sunny_outlined, 'فاتح', true),
    (Icons.dark_mode_outlined, 'داكن', false),
    (Icons.brightness_auto, 'افتراضي النظام', false),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final accentColor = isDark ? AppColors.neonCyan : AppColors.neonBlue;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'المظهر',
          style: AppTextStyles.headline(
            color: theme.colorScheme.onSurface,
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 30),
        child: Column(
          children: [
            for (final option in _options) ...[
              _AppearanceOption(
                icon: option.$1,
                title: option.$2,
                isSelected: option.$3,
                isDark: isDark,
                accentColor: accentColor,
              ),
              if (option != _options.last) const SizedBox(height: 12),
            ],
          ],
        ),
      ),
    );
  }
}

class _AppearanceOption extends StatelessWidget {
  const _AppearanceOption({
    required this.icon,
    required this.title,
    required this.isSelected,
    required this.isDark,
    required this.accentColor,
  });

  final IconData icon;
  final String title;
  final bool isSelected;
  final bool isDark;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    Widget tile = Material(
      color: isSelected
          ? accentColor.withValues(alpha: 0.12)
          : theme.colorScheme.surfaceContainerHighest,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () {},
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Icon(
                icon,
                color: isSelected ? accentColor : theme.colorScheme.onSurfaceVariant,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  style: AppTextStyles.body(
                    color: theme.colorScheme.onSurface,
                  ),
                ),
              ),
              if (isSelected)
                Icon(Icons.check, color: accentColor),
            ],
          ),
        ),
      ),
    );

    if (isDark && isSelected) {
      return Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          gradient: const LinearGradient(
            colors: AppColors.neonGradient,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        padding: const EdgeInsets.all(1.5),
        child: tile,
      );
    }

    return tile;
  }
}
