import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/data/dummy_data.dart';
import '../../../../shared/domain/entities/country.dart';

/// UI-only — mirrors iOS `CountryPickerView`.
class CountryPickerPage extends StatelessWidget {
  const CountryPickerPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final accentColor = isDark ? AppColors.neonCyan : AppColors.neonBlue;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'اختيار الدولة',
          style: AppTextStyles.headline(
            color: theme.colorScheme.onSurface,
          ),
        ),
        leading: TextButton(
          onPressed: () => Navigator.of(context).maybePop(),
          child: Text(
            'إلغاء',
            style: AppTextStyles.body(color: accentColor),
          ),
        ),
        leadingWidth: 72,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              readOnly: true,
              decoration: InputDecoration(
                hintText: 'البحث عن الدولة',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ),
          Expanded(
            child: ListView.separated(
              itemCount: DummyData.countries.length,
              separatorBuilder: (_, __) => Divider(
                height: 1,
                color: isDark
                    ? AppColors.neonPink.withValues(alpha: 0.15)
                    : AppColors.lightCardBorder,
              ),
              itemBuilder: (context, index) {
                return _CountryRow(
                  country: DummyData.countries[index],
                  isDark: isDark,
                  accentColor: accentColor,
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _CountryRow extends StatelessWidget {
  const _CountryRow({
    required this.country,
    required this.isDark,
    required this.accentColor,
  });

  final Country country;
  final bool isDark;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListTile(
      onTap: () {},
      leading: Text(country.flag, style: const TextStyle(fontSize: 28)),
      title: Text(
        country.nameEnglish,
        style: AppTextStyles.headline(
          color: theme.colorScheme.onSurface,
        ),
      ),
      subtitle: Text(
        country.nameArabic,
        style: AppTextStyles.subheadline(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            country.code,
            style: AppTextStyles.subheadline(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          if (country.isSelected) ...[
            const SizedBox(width: 8),
            Icon(Icons.check, color: accentColor),
          ],
        ],
      ),
    );
  }
}
