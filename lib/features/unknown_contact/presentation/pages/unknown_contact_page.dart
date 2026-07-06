import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/data/dummy_data.dart';

/// UI-only — mirrors iOS `UnknownContactView`.
class UnknownContactPage extends StatelessWidget {
  const UnknownContactPage({super.key, this.phoneNumber});

  final String? phoneNumber;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final number = phoneNumber ?? DummyData.unknownPhoneNumber;

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkScaffold : AppColors.offWhite,
      appBar: AppBar(
        title: Text(
          'رقم مجهول',
          style: AppTextStyles.headline(
            color: theme.colorScheme.onSurface,
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const SizedBox(height: 20),
            Icon(
              Icons.person_search,
              size: 100,
              color: theme.colorScheme.onSurfaceVariant,
            ),
            const SizedBox(height: 20),
            Text(
              number,
              style: AppTextStyles.title2(
                color: theme.colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'لم يُعثر على معلومات لهذا الرقم.',
              style: AppTextStyles.body(
                color: theme.colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 40),
            _buildReportButton(isDark),
            const Spacer(),
          ],
        ),
      ),
    );
  }

  Widget _buildReportButton(bool isDark) {
    final content = Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Text(
        'الإبلاغ عن الرقم',
        style: AppTextStyles.headline(color: Colors.white),
        textAlign: TextAlign.center,
      ),
    );

    if (isDark) {
      return SizedBox(
        width: double.infinity,
        child: GestureDetector(
          onTap: () {},
          child: Container(
            decoration: const BoxDecoration(
              borderRadius: BorderRadius.all(Radius.circular(10)),
              gradient: LinearGradient(
                colors: [AppColors.neonPink, AppColors.neonCyan],
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
              ),
            ),
            padding: const EdgeInsets.all(1.5),
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.darkScaffold,
                borderRadius: BorderRadius.circular(8.5),
              ),
              child: content,
            ),
          ),
        ),
      );
    }

    return SizedBox(
      width: double.infinity,
      child: FilledButton(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.danger,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
        onPressed: () {},
        child: content,
      ),
    );
  }
}
