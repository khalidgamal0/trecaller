import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../l10n/app_localizations.dart';

class PrivacyPolicyPage extends StatelessWidget {
  const PrivacyPolicyPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final surface = theme.colorScheme.surface;
    final onSurface = theme.colorScheme.onSurface;
    final onSurfaceVariant = theme.colorScheme.onSurfaceVariant;
    final l10n = AppLocalizations.of(context)!;

    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: surface,
      appBar: AppBar(
        backgroundColor: isDark ? AppColors.darkScaffold : Colors.white,
        surfaceTintColor: Colors.transparent,
        title: Text(
          l10n.privacyPolicyTitle,
          style: AppTextStyles.headline(
            color: isDark ? Colors.white : Colors.black,
          ),
        ),
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: isDark ? Colors.white : Colors.black),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.privacyPolicyTitle,
              style: AppTextStyles.title2(
                color: onSurface,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              l10n.privacyPolicyLastUpdate,
              style: AppTextStyles.caption(
                color: onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 24),
            _Section(
              title: l10n.privacyPolicyIntroTitle,
              body: l10n.privacyPolicyIntroBody,
              isDark: isDark,
            ),
            const SizedBox(height: 20),
            _Section(
              title: l10n.privacyPolicyDataTitle,
              body: l10n.privacyPolicyDataBody,
              isDark: isDark,
            ),
            const SizedBox(height: 20),
            _Section(
              title: l10n.privacyPolicyUseTitle,
              body: l10n.privacyPolicyUseBody,
              isDark: isDark,
            ),
            const SizedBox(height: 20),
            _Section(
              title: l10n.privacyPolicyProtectionTitle,
              body: l10n.privacyPolicyProtectionBody,
              isDark: isDark,
            ),
            const SizedBox(height: 20),
            _Section(
              title: l10n.privacyPolicyRightsTitle,
              body: l10n.privacyPolicyRightsBody,
              isDark: isDark,
            ),
            const SizedBox(height: 20),
            _Section(
              title: l10n.privacyPolicyConsentTitle,
              body: l10n.privacyPolicyConsentBody,
              isDark: isDark,
            ),
            const SizedBox(height: 20),
            _Section(
              title: l10n.privacyPolicyContactTitle,
              body: l10n.privacyPolicyContactBody,
              isDark: isDark,
            ),
            const SizedBox(height: 20),
            _Section(
              title: l10n.privacyPolicyUpdatesTitle,
              body: l10n.privacyPolicyUpdatesBody,
              isDark: isDark,
            ),
            const SizedBox(height: 32),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isDark
                    ? AppColors.darkSurfaceContainer
                    : AppColors.systemGray6,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                l10n.privacyPolicyFooter,
                style: AppTextStyles.caption(
                  color: onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({
    required this.title,
    required this.body,
    required this.isDark,
  });

  final String title;
  final String body;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final onSurface = theme.colorScheme.onSurface;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: AppTextStyles.headline(
            color: isDark ? Colors.white : onSurface,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          body,
          style: AppTextStyles.subheadline(
            color: isDark
                ? Colors.white.withValues(alpha: 0.74)
                : onSurface.withValues(alpha: 0.74),
          ).copyWith(height: 1.7),
        ),
      ],
    );
  }
}
