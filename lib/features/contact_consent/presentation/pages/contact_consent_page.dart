import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../providers/onboarding_providers.dart';

class ContactConsentPage extends ConsumerStatefulWidget {
  const ContactConsentPage({super.key});

  @override
  ConsumerState<ContactConsentPage> createState() => _ContactConsentPageState();
}

class _ContactConsentPageState extends ConsumerState<ContactConsentPage>
    with SingleTickerProviderStateMixin {
  bool _isSyncing = false;
  late final AnimationController _pulseController;
  late final Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.15).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      requestNotificationPermission();
    });
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  Future<void> _onAgree() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('hasSeenConsentScreen', true);
    await ref.read(hasGivenConsentProvider.notifier).grantConsent();

    final granted = await requestContactsPermission();

    if (!mounted) return;

    if (granted) {
      setState(() => _isSyncing = true);
      _pulseController.repeat(reverse: true);

      final syncService = ref.read(contactSyncServiceProvider);
      syncService.syncContacts(
        onProgress: (completed, total) {
          if (mounted) {
            ref.read(syncProgressProvider.notifier).update(
              (completed, total),
            );
          }
        },
      ).then((_) {
        if (mounted) {
          ref.read(syncProgressProvider.notifier).update(null);
        }
      });

      await Future<void>.delayed(const Duration(milliseconds: 600));
    }

    if (!mounted) return;
    _navigateNext();
  }

  Future<void> _onDecline() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('hasSeenConsentScreen', true);
    if (!mounted) return;
    _navigateNext();
  }

  void _navigateNext() {
    final hasUser = ref.read(authStateChangesProvider).value != null;
    if (hasUser) {
      context.go('/home');
    } else {
      context.go('/auth');
    }
  }

  Future<void> _openPrivacyPolicy() async {
    final uri = Uri.parse(
      'https://usefelbedwehy.github.io/Manho/manho-privacy-policy.html',
    );
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    final syncProgress = ref.watch(syncProgressProvider);
    final theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 350),
          child: _isSyncing
              ? _SyncingOverlay(
                  key: const ValueKey('syncing'),
                  pulseAnimation: _pulseAnimation,
                  syncProgress: syncProgress,
                )
              : _ConsentBody(
                  key: const ValueKey('consent'),
                  theme: theme,
                  onAgree: _onAgree,
                  onDecline: _onDecline,
                  onPrivacyPolicy: _openPrivacyPolicy,
                ),
        ),
      ),
    );
  }
}

class _ConsentBody extends StatelessWidget {
  const _ConsentBody({
    super.key,
    required this.theme,
    required this.onAgree,
    required this.onDecline,
    required this.onPrivacyPolicy,
  });

  final ThemeData theme;
  final VoidCallback onAgree;
  final VoidCallback onDecline;
  final VoidCallback onPrivacyPolicy;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDark = theme.brightness == Brightness.dark;
    final accentColor = isDark ? AppColors.neonCyan : AppColors.neonBlue;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          const SizedBox(height: 28),

          // Icon
          Container(
            width: 96,
            height: 96,
            decoration: BoxDecoration(
              color: accentColor.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.people_rounded,
              size: 48,
              color: accentColor,
            ),
          ),
          const SizedBox(height: 20),

          // Title
          Text(
            l10n.contactConsentTitle,
            style: AppTextStyles.title2(
              color: theme.colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            l10n.contactConsentTitle,
            style: AppTextStyles.headline(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 28),

          // Explanation cards
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: isDark ? AppColors.darkCard : AppColors.systemGray6,
              borderRadius: BorderRadius.circular(20),
              border: isDark
                  ? Border.all(
                      color: AppColors.neonCyan.withValues(alpha: 0.2),
                      width: 0.5,
                    )
                  : null,
            ),
            child: Column(
              children: [
                _ConsentItem(
                  icon: Icons.cloud_upload_rounded,
                  title: l10n.contactConsentUpload,
                  body: l10n.contactConsentUploadBody,
                  accentColor: accentColor,
                ),
                _divider(isDark: isDark),
                _ConsentItem(
                  icon: Icons.lock_rounded,
                  title: l10n.contactConsentPrivacyTitle,
                  body: l10n.contactConsentPrivacyBody,
                  accentColor: accentColor,
                ),
                _divider(isDark: isDark),
                _ConsentItem(
                  icon: Icons.check_circle_rounded,
                  title: l10n.contactConsentChoiceTitle,
                  body: l10n.contactConsentChoiceBody,
                  accentColor: accentColor,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Privacy policy link
          TextButton(
            onPressed: onPrivacyPolicy,
            child: Text(
              l10n.privacyPolicy,
              style: AppTextStyles.footnote(
                color: accentColor,
                weight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(height: 20),

          // Agree button
          _GradientButton(
            label: l10n.contactConsentAgree,
            onPressed: onAgree,
            isDark: isDark,
            isPrimary: true,
          ),
          const SizedBox(height: 12),

          // Decline button
          _GradientButton(
            label: l10n.contactConsentDecline,
            onPressed: onDecline,
            isDark: isDark,
            isPrimary: false,
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _divider({required bool isDark}) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Divider(
          height: 1,
          color: isDark
              ? AppColors.neonPink.withValues(alpha: 0.15)
              : Colors.grey.withValues(alpha: 0.25),
        ),
      );
}

class _ConsentItem extends StatelessWidget {
  const _ConsentItem({
    required this.icon,
    required this.title,
    required this.body,
    required this.accentColor,
  });

  final IconData icon;
  final String title;
  final String body;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: accentColor.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: accentColor, size: 22),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: AppTextStyles.headline(
                  color: theme.colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                body,
                style: AppTextStyles.subheadline(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _GradientButton extends StatelessWidget {
  const _GradientButton({
    required this.label,
    required this.onPressed,
    required this.isDark,
    required this.isPrimary,
  });

  final String label;
  final VoidCallback onPressed;
  final bool isDark;
  final bool isPrimary;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final content = SizedBox(
      width: double.infinity,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: AppTextStyles.headline(
            color: isPrimary
                ? Colors.white
                : theme.colorScheme.onSurface,
          ),
        ),
      ),
    );

    if (isDark) {
      return GestureDetector(
        onTap: onPressed,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            gradient: isPrimary
                ? const LinearGradient(
                    colors: AppColors.neonGradient,
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                  )
                : null,
            border: isPrimary
                ? null
                : Border.all(
                    color: theme.colorScheme.onSurfaceVariant,
                    width: 0.5,
                  ),
          ),
          padding: isPrimary ? const EdgeInsets.all(1.5) : EdgeInsets.zero,
          child: Container(
            decoration: BoxDecoration(
              color: isPrimary ? AppColors.darkCard : Colors.transparent,
              borderRadius: BorderRadius.circular(isPrimary ? 12.5 : 14),
            ),
            child: content,
          ),
        ),
      );
    }

    return SizedBox(
      width: double.infinity,
      child: FilledButton(
        style: FilledButton.styleFrom(
          backgroundColor: isPrimary ? AppColors.neonBlue : AppColors.systemGray6,
          foregroundColor: isPrimary ? Colors.white : theme.colorScheme.onSurface,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        onPressed: onPressed,
        child: content,
      ),
    );
  }
}

class _SyncingOverlay extends StatelessWidget {
  const _SyncingOverlay({
    super.key,
    required this.pulseAnimation,
    required this.syncProgress,
  });

  final Animation<double> pulseAnimation;
  final (int, int)? syncProgress;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final accentColor = isDark ? AppColors.neonCyan : AppColors.neonBlue;
    final l10n = AppLocalizations.of(context)!;

    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ScaleTransition(
            scale: pulseAnimation,
            child: Container(
              width: 96,
              height: 96,
              decoration: BoxDecoration(
                color: accentColor.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.cloud_upload_rounded,
                size: 48,
                color: accentColor,
              ),
            ),
          ),
          const SizedBox(height: 28),
          Text(
            l10n.contactConsentSyncing,
            style: AppTextStyles.headline(
              color: theme.colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 8),
          if (syncProgress != null)
            Text(
              '${syncProgress!.$1} / ${syncProgress!.$2}',
              style: AppTextStyles.subheadline(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          const SizedBox(height: 20),
          SizedBox(
            width: 28,
            height: 28,
            child: CircularProgressIndicator(
              strokeWidth: 2.5,
              color: accentColor,
            ),
          ),
        ],
      ),
    );
  }
}
