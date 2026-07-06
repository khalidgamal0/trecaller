import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/data/dummy_data.dart';
import '../providers/search_providers.dart';

class CountryPickerSheet extends ConsumerWidget {
  const CountryPickerSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final selectedCountry = ref.watch(selectedCountryProvider);

    return Directionality(
      textDirection: TextDirection.rtl,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                child: Row(
                  children: [
                    Text(
                      'اختر الدولة',
                      style: AppTextStyles.title2(
                        color: theme.colorScheme.onSurface,
                      ),
                    ),
                    const Spacer(),
                    InkWell(
                      borderRadius: BorderRadius.circular(20),
                      onTap: () => Navigator.pop(context),
                      child: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: isDark
                              ? AppColors.darkSurfaceContainer
                              : theme.colorScheme.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Icon(
                          Icons.close,
                          size: 18,
                          color: theme.colorScheme.onSurface.withValues(alpha: 0.54),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Divider(
                height: 1,
                color: isDark ? AppColors.neonPink.withValues(alpha: 0.15) : null,
              ),
              SizedBox(
                height: MediaQuery.of(context).size.height * 0.45,
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  itemCount: DummyData.countries.length,
                  separatorBuilder: (_, __) => Divider(
                    height: 1,
                    indent: 72,
                    color: isDark ? AppColors.neonPink.withValues(alpha: 0.15) : null,
                  ),
                  itemBuilder: (context, index) {
                    final country = DummyData.countries[index];
                    final isSelected = selectedCountry.id == country.id;

                    return Container(
                      decoration: isDark
                          ? BoxDecoration(
                              border: Border(
                                bottom: BorderSide(
                                  color: AppColors.neonPink.withValues(alpha: 0.15),
                                  width: 1,
                                ),
                              ),
                            )
                          : const BoxDecoration(),
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 2,
                        ),
                        leading: Text(
                          country.flag,
                          style: const TextStyle(fontSize: 30),
                        ),
                        title: Text(
                          country.nameArabic,
                          style: AppTextStyles.subheadline(
                            color: theme.colorScheme.onSurface,
                            weight: isSelected ? FontWeight.w600 : FontWeight.w400,
                          ),
                        ),
                        subtitle: Text(
                          country.code,
                          style: AppTextStyles.caption(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                        trailing: isSelected
                            ? Icon(
                                Icons.check_circle,
                                color: isDark
                                    ? AppColors.neonCyan
                                    : theme.colorScheme.primary,
                                size: 22,
                              )
                            : null,
                        onTap: () {
                          ref.read(selectedCountryProvider.notifier).set(country);
                          Navigator.pop(context);
                        },
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
