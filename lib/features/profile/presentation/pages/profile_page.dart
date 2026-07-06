import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/localization/locale_provider.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/theme/theme_provider.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/data/dummy_data.dart';
import '../widgets/profile_setting_card.dart';
import 'blocked_numbers_page.dart';
import 'privacy_policy_page.dart';
import 'profile_screen.dart';

class ProfilePage extends ConsumerWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final surface = theme.colorScheme.surface;
    final onSurfaceVariant = theme.colorScheme.onSurfaceVariant;
    final l10n = AppLocalizations.of(context)!;

    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: surface,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            expandedHeight: 65,
            backgroundColor: isDark ? AppColors.darkScaffold : Colors.white,
            flexibleSpace: FlexibleSpaceBar(
              title: Text(
                l10n.profileTitle,
                style: AppTextStyles.title2(
                  color: isDark ? Colors.white : Colors.black,
                ),
              ),
              titlePadding: const EdgeInsetsDirectional.only(
                start: 16,
                bottom: 10,
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 24, 16, 32),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                _SectionHeader(title: l10n.accountSection),
                const SizedBox(height: 12),
                ProfileSettingCard(
                  title: l10n.myProfile,
                  subtitle: l10n.myProfileSubtitle,
                  icon: Icons.person_outline,
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const ProfileScreen(),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 12),
                ProfileSettingCard(
                  title: l10n.blockedNumbers,
                  subtitle: l10n.blockedNumbersSubtitle,
                  icon: Icons.back_hand_outlined,
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const BlockedNumbersPage(),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 28),
                _SectionHeader(title: l10n.generalSection),
                const SizedBox(height: 12),
                ProfileSettingCard(
                  title: l10n.appearance,
                  subtitle: _appearanceSubtitle(ref, context),
                  icon: Icons.palette_outlined,
                  onTap: () => _showAppearanceDialog(context, ref),
                ),
                const SizedBox(height: 12),
                ProfileSettingCard(
                  title: l10n.language,
                  subtitle: _languageSubtitle(ref, context),
                  icon: Icons.language,
                  onTap: () => _showLanguageDialog(context, ref),
                ),
                const SizedBox(height: 12),
                ProfileSettingCard(
                  title: l10n.privacyPolicy,
                  subtitle: l10n.privacyPolicySubtitle,
                  icon: Icons.lock_outline,
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const PrivacyPolicyPage(),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 28),
                _SectionHeader(title: l10n.securitySection),
                const SizedBox(height: 12),
                ProfileSettingCard(
                  title: l10n.signOut,
                  subtitle: l10n.signOutSubtitle,
                  icon: Icons.logout,
                  color: AppColors.danger,
                  onTap: () => _signOut(context),
                ),
                const SizedBox(height: 12),
                ProfileSettingCard(
                  title: l10n.deleteAccount,
                  subtitle: l10n.deleteAccountSubtitle,
                  icon: Icons.delete_outline,
                  color: AppColors.danger,
                  onTap: () => _confirmDeleteAccount(context),
                ),
                const SizedBox(height: 24),
                Center(
                  child: Text(
                    '${l10n.appVersion} ${DummyData.appVersion}',
                    style: TextStyle(
                      fontFamily: 'Tajawal',
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: onSurfaceVariant,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
              ]),
            ),
          ),
        ],
      ),
    );
  }

  String _appearanceSubtitle(WidgetRef ref, BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return switch (ref.watch(themeModeProvider)) {
      ThemeMode.light => l10n.light,
      ThemeMode.dark => l10n.dark,
      ThemeMode.system => l10n.systemDefault,
    };
  }

  String _languageSubtitle(WidgetRef ref, BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return ref.watch(localeProvider).languageCode == 'ar'
        ? l10n.languageAr
        : 'English';
  }

  Future<void> _showAppearanceDialog(
      BuildContext context, WidgetRef ref) async {
    final current = ref.read(themeModeProvider);
    final l10n = AppLocalizations.of(context)!;
    final result = await showDialog<ThemeMode>(
      context: context,
      builder: (ctx) => SimpleDialog(
        backgroundColor: Theme.of(ctx).colorScheme.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: Text(
          l10n.appearance,
          style: const TextStyle(
            fontFamily: 'Cairo',
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
        children: [
          _ThemeOption(
            icon: Icons.light_mode,
            label: l10n.light,
            labelEn: 'Light',
            isSelected: current == ThemeMode.light,
            onTap: () => Navigator.of(ctx).pop(ThemeMode.light),
          ),
          _ThemeOption(
            icon: Icons.dark_mode,
            label: l10n.dark,
            labelEn: 'Dark',
            isSelected: current == ThemeMode.dark,
            onTap: () => Navigator.of(ctx).pop(ThemeMode.dark),
          ),
          _ThemeOption(
            icon: Icons.settings_brightness,
            label: l10n.systemDefault,
            labelEn: 'System Default',
            isSelected: current == ThemeMode.system,
            onTap: () => Navigator.of(ctx).pop(ThemeMode.system),
          ),
        ],
      ),
    );

    if (result != null) {
      ref.read(themeModeProvider.notifier).setThemeMode(result);
    }
  }

  Future<void> _showLanguageDialog(
      BuildContext context, WidgetRef ref) async {
    final current = ref.read(localeProvider);
    final l10n = AppLocalizations.of(context)!;
    final result = await showDialog<Locale>(
      context: context,
      builder: (ctx) => SimpleDialog(
        backgroundColor: Theme.of(ctx).colorScheme.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: Text(
          l10n.language,
          style: const TextStyle(
            fontFamily: 'Cairo',
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
        children: [
          _LanguageOption(
            label: l10n.languageAr,
            labelEn: 'Arabic',
            isSelected: current.languageCode == 'ar',
            onTap: () => Navigator.of(ctx).pop(const Locale('ar')),
          ),
          _LanguageOption(
            label: l10n.languageEn,
            labelEn: 'English',
            isSelected: current.languageCode == 'en',
            onTap: () => Navigator.of(ctx).pop(const Locale('en')),
          ),
        ],
      ),
    );

    if (result != null) {
      ref.read(localeProvider.notifier).setLocale(result);
    }
  }

  Future<void> _signOut(BuildContext context) async {
    await Supabase.instance.client.auth.signOut();
    if (context.mounted) {
      context.go('/auth');
    }
  }

  Future<void> _confirmDeleteAccount(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) {
        final isDarkDialog = Theme.of(ctx).brightness == Brightness.dark;
        return AlertDialog(
          backgroundColor: Theme.of(ctx).colorScheme.surface,
          surfaceTintColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Text(
            l10n.deleteAccountTitle,
            style: AppTextStyles.headline(
              color: isDarkDialog ? Colors.white : Colors.black,
            ),
          ),
          content: Text(
            l10n.deleteAccountConfirm,
            style: AppTextStyles.subheadline(
              color: isDarkDialog
                  ? Colors.white.withValues(alpha: 0.7)
                  : Theme.of(ctx).colorScheme.onSurface.withValues(alpha: 0.7),
            ).copyWith(height: 1.6),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: Text(
                l10n.cancel,
                style: AppTextStyles.caption2(
                  color: Theme.of(ctx).colorScheme.onSurfaceVariant,
                ),
              ),
            ),
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(true),
              child: Text(
                l10n.delete,
                style: AppTextStyles.caption2(
                  color: AppColors.danger,
                ).copyWith(fontWeight: FontWeight.w600),
              ),
            ),
          ],
        );
      },
    );

    if (confirmed != true) return;

    try {
      final userId = Supabase.instance.client.auth.currentUser?.id;
      if (userId == null) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(l10n.noUserLoggedIn)),
          );
        }
        return;
      }

      await Supabase.instance.client.rpc('delete_user_account');
      final prefs = await SharedPreferences.getInstance();
      await prefs.clear();
      await Supabase.instance.client.auth.signOut();

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.deleteAccountSuccess)),
        );
        context.go('/auth');
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${l10n.deleteAccountError}: $e')),
        );
      }
    }
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: AppTextStyles.caption(
        color: Theme.of(context).colorScheme.onSurfaceVariant,
        weight: FontWeight.w700,
      ),
    );
  }
}

class _ThemeOption extends StatelessWidget {
  const _ThemeOption({
    required this.icon,
    required this.label,
    required this.labelEn,
    required this.isSelected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final String labelEn;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final accentColor = isDark ? AppColors.neonCyan : AppColors.neonBlue;
    return SimpleDialogOption(
      onPressed: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      child: Row(
        children: [
          Icon(
            icon,
            size: 24,
            color: isSelected
                ? accentColor
                : theme.colorScheme.onSurfaceVariant,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: AppTextStyles.subheadline(
                    color: theme.colorScheme.onSurface,
                    weight: FontWeight.w600,
                  ),
                ),
                Text(
                  labelEn,
                  style: AppTextStyles.caption(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          if (isSelected)
            Icon(
              Icons.check,
              size: 20,
              color: accentColor,
            ),
        ],
      ),
    );
  }
}

class _LanguageOption extends StatelessWidget {
  const _LanguageOption({
    required this.label,
    required this.labelEn,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final String labelEn;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final accentColor = isDark ? AppColors.neonCyan : AppColors.neonBlue;
    return SimpleDialogOption(
      onPressed: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      child: Row(
        children: [
          Icon(
            Icons.language,
            size: 24,
            color: isSelected
                ? accentColor
                : theme.colorScheme.onSurfaceVariant,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: AppTextStyles.subheadline(
                    color: theme.colorScheme.onSurface,
                    weight: FontWeight.w600,
                  ),
                ),
                Text(
                  labelEn,
                  style: AppTextStyles.caption(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          if (isSelected)
            Icon(
              Icons.check,
              size: 20,
              color: accentColor,
            ),
        ],
      ),
    );
  }
}
