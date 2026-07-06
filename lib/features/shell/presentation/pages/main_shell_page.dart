import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../dialer/presentation/pages/dialer_page.dart';
import '../../../home/presentation/pages/home_page.dart';
import '../../../profile/presentation/pages/profile_page.dart';
import '../../../spam/presentation/pages/spam_page.dart';

class MainShellPage extends StatelessWidget {
  const MainShellPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isLight = theme.brightness == Brightness.light;
    final l10n = AppLocalizations.of(context)!;

    final tabs = [
      (icon: Icons.home, label: l10n.homeTab),
      (icon: Icons.dialpad, label: l10n.dialerTab),
      (icon: Icons.shield, label: l10n.spamTab),
      (icon: Icons.person, label: l10n.profileTab),
    ];

    return DefaultTabController(
      length: tabs.length,
      child: Scaffold(
        body: const TabBarView(
          children: [
            HomePage(),
            DialerPage(),
            SpamPage(),
            ProfilePage(),
          ],
        ),
        bottomNavigationBar: Container(
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            boxShadow: [
              BoxShadow(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.06),
                blurRadius: 4,
                offset: const Offset(0, -1),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                height: 2,
                decoration: isLight
                    ? BoxDecoration(color: AppColors.lightCardBorder)
                    : const BoxDecoration(
                        gradient: LinearGradient(
                          colors: [AppColors.neonPink, AppColors.neonCyan],
                        ),
                      ),
              ),
              TabBar(
                labelColor: AppColors.neonCyan,
                unselectedLabelColor: theme.colorScheme.onSurfaceVariant,
                indicator: const BoxDecoration(),
                labelStyle: AppTextStyles.caption(weight: FontWeight.w600),
                unselectedLabelStyle: AppTextStyles.caption(),
                tabs: [
                  for (final tab in tabs)
                    Tab(
                      icon: Icon(tab.icon, size: 22),
                      text: tab.label,
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
