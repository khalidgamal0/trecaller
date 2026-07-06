import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';

class RestrictedPage extends StatelessWidget {
  const RestrictedPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final accentColor = isDark ? AppColors.neonCyan : AppColors.neonBlue;

    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: isDark ? AppColors.darkScaffold : AppColors.offWhite,
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 120,
                    height: 120,
                    decoration: BoxDecoration(
                      color: accentColor.withValues(alpha: 0.10),
                      shape: BoxShape.circle,
                      boxShadow: isDark
                          ? [
                              BoxShadow(
                                color: AppColors.neonPink.withValues(alpha: 0.2),
                                blurRadius: 24,
                                offset: const Offset(0, 8),
                              ),
                              BoxShadow(
                                color: AppColors.neonCyan.withValues(alpha: 0.15),
                                blurRadius: 40,
                                offset: const Offset(0, 4),
                              ),
                            ]
                          : [
                              BoxShadow(
                                color: accentColor.withValues(alpha: 0.12),
                                blurRadius: 24,
                                offset: const Offset(0, 8),
                              ),
                            ],
                    ),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Icon(
                          Icons.system_update_alt_rounded,
                          size: 58,
                          color: accentColor,
                        ),
                        Positioned(
                          top: 12,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: accentColor,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              'جديد',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 36),
                  Text(
                    'يتوفر تحديث جديد',
                    style: AppTextStyles.title(
                      color: isDark ? Colors.white : Colors.black,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'للاستمرار في استخدام التطبيق بأفضل أداء والاستفادة من أحدث التحسينات، يرجى تحديث التطبيق إلى آخر إصدار.',
                    style: AppTextStyles.body(
                      color: isDark ? Colors.white60 : Colors.black54,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 36),
                  _buildUpdateButton(accentColor, isDark),
                  const SizedBox(height: 20),
                  TextButton(
                    onPressed: _contactDeveloper,
                    child: Text(
                      'الانتقال إلى متجر التطبيقات',
                      style: AppTextStyles.footnote(
                        color: accentColor,
                        weight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildUpdateButton(Color accentColor, bool isDark) {
    final buttonContent = Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(
          Icons.system_update_alt_rounded,
          color: Colors.white,
          size: 22,
        ),
        const SizedBox(width: 8),
        Text(
          'تحديث التطبيق',
          style: AppTextStyles.headline(color: Colors.white),
        ),
      ],
    );

    if (isDark) {
      return SizedBox(
        width: double.infinity,
        child: GestureDetector(
          onTap: _contactDeveloper,
          child: Container(
            decoration: const BoxDecoration(
              borderRadius: BorderRadius.all(Radius.circular(18)),
              gradient: LinearGradient(
                colors: AppColors.neonGradient,
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
              ),
            ),
            padding: const EdgeInsets.all(1.5),
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 14),
              decoration: BoxDecoration(
                color: AppColors.darkCard,
                borderRadius: BorderRadius.circular(16.5),
              ),
              child: buttonContent,
            ),
          ),
        ),
      );
    }

    return SizedBox(
      width: double.infinity,
      child: MaterialButton(
        height: 56,
        color: accentColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
        ),
        onPressed: _contactDeveloper,
        child: buttonContent,
      ),
    );
  }

  Future<void> _contactDeveloper() async {
    final uri = Uri(
      scheme: 'mailto',
      path: 'support@manho.app',
      queryParameters: {
        'subject': 'تفعيل التطبيق - منهو',
      },
    );

    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }
}