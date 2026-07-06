import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../models/search_type.dart';

class SearchTextFieldSection extends StatelessWidget {
  const SearchTextFieldSection({
    super.key,
    required this.searchType,
    required this.controller,
    required this.focusNode,
    required this.selectedCountry,
    required this.onChanged,
    required this.onClear,
    this.onCountryTap,
  });

  final SearchType searchType;
  final TextEditingController controller;
  final FocusNode focusNode;
  final String selectedCountry;
  final VoidCallback? onCountryTap;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;

  bool get _isNumber => searchType == SearchType.number;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    Widget searchField = TextField(
      controller: controller,
      focusNode: focusNode,
      onChanged: onChanged,
      keyboardType: _isNumber ? TextInputType.phone : TextInputType.text,
      textDirection: _isNumber ? TextDirection.ltr : null,
      decoration: InputDecoration(
        hintText: _isNumber ? 'أدخل رقم الهاتف' : 'ابحث عن اسم',
        filled: true,
        fillColor: isDark ? const Color(0xFF000000) : AppColors.systemGray6,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        prefixIcon: Icon(
          Icons.search,
          color: isDark ? AppColors.neonCyan : theme.colorScheme.onSurfaceVariant,
          size: 22,
        ),
        suffixIcon: controller.text.isNotEmpty
            ? IconButton(
                icon: Icon(
                  Icons.cancel,
                  color: theme.colorScheme.onSurfaceVariant,
                  size: 20,
                ),
                onPressed: onClear,
              )
            : null,
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: isDark
              ? BorderSide(color: AppColors.neonCyan.withValues(alpha: 0.6), width: 1.2)
              : BorderSide(color: AppColors.lightCardBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: isDark
              ? BorderSide(color: AppColors.neonCyan, width: 1.5)
              : BorderSide(color: theme.colorScheme.primary, width: 1.5),
        ),
        hintStyle: AppTextStyles.body(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
      style: AppTextStyles.body(
        color: theme.colorScheme.onSurface,
      ),
    );

    Widget countryPicker = InkWell(
      onTap: onCountryTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkSurfaceContainer : AppColors.systemGray6,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isDark ? AppColors.neonPink.withValues(alpha: 0.3) : AppColors.lightCardBorder,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Icon(
                  Icons.public,
                  size: 20,
                  color: isDark ? AppColors.neonPink : theme.colorScheme.onSurfaceVariant,
                ),
                const SizedBox(width: 12),
                Text(
                  'اختر الدولة',
                  style: AppTextStyles.subheadline(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            Row(
              children: [
                Text(
                  selectedCountry,
                  style: AppTextStyles.subheadline(
                    color: theme.colorScheme.onSurface,
                  ),
                ),
                const SizedBox(width: 6),
                Icon(
                  Icons.keyboard_arrow_down_rounded,
                  size: 20,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ],
            ),
          ],
        ),
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (onCountryTap != null) ...[
          countryPicker,
          const SizedBox(height: 16),
        ],
        searchField,
      ],
    );
  }
}
