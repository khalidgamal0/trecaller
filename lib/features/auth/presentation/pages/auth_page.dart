import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/config/app_assets.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/emira_button.dart';
import '../providers/auth_controller.dart';
import '../providers/auth_providers.dart';

class AuthPage extends ConsumerWidget {
  const AuthPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final signInState = ref.watch(authControllerProvider);
    final isLoading = signInState.isLoading;

    ref.listen(authStateChangesProvider, (previous, next) {
      next.whenData((user) async {
        if (user != null && context.mounted) {
          final prefs = await SharedPreferences.getInstance();
          final hasSeenConsent =
              prefs.getBool('hasSeenConsentScreen') ?? false;
          if (context.mounted) {
            context.go(hasSeenConsent ? '/home' : '/contact-consent');
          }
        }
      });
    });

    ref.listen(authControllerProvider, (previous, next) {
      if (next.hasError && context.mounted) {
        final errL10n = AppLocalizations.of(context)!;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: const Color(0xFF1A1A2E),
            content: Text(
              authErrorMessageAr(next.error!, errL10n),
              textDirection: TextDirection.rtl,
              style: AppTextStyles.body(color: Colors.white),
            ),
            behavior: SnackBarBehavior.floating,
          ),
        );
        ref.read(authControllerProvider.notifier).clearError();
      }
    });

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: Colors.black,
        body: Stack(
          children: [
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  children: [
                    const Spacer(flex: 3),
                    const _Header(),
                    const SizedBox(height: 32),
                    GoogleSignInButton(
                      isLoading: isLoading,
                      isDisabled: isLoading,
                      onPressed: () => ref
                          .read(authControllerProvider.notifier)
                          .signInWithGoogle(),
                    ),
                    const Spacer(flex: 2),
                    const _Footer(),
                  ],
                ),
              ),
            ),
            if (isLoading) const _GoogleSignInLoadingOverlay(),
          ],
        ),
      ),
    );
  }
}

class _GoogleSignInLoadingOverlay extends StatelessWidget {
  const _GoogleSignInLoadingOverlay();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return ColoredBox(
      color: Colors.black54,
      child: Center(
        child: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: AppColors.neonGradient,
            ),
          ),
          padding: const EdgeInsets.all(1.5),
          child: Container(
            decoration: BoxDecoration(
              color: const Color(0xFF1A1A2E),
              borderRadius: BorderRadius.circular(12),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(
                  width: 36,
                  height: 36,
                  child: CircularProgressIndicator(
                    strokeWidth: 3,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  l10n.authSigningIn,
                  style: AppTextStyles.headline(color: Colors.white),
                  textDirection: TextDirection.rtl,
                ),
                const SizedBox(height: 8),
                Text(
                  l10n.authPleaseWait,
                  style: AppTextStyles.footnote(color: Colors.white70),
                  textDirection: TextDirection.rtl,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final assetPath = Theme.of(context).brightness == Brightness.dark
        ? AppAssets.darkLogo
        : AppAssets.homeBranding;
    return Column(
      children: [
        Image.asset(
          assetPath,
          width: 350,
          height: 250,
          fit: BoxFit.contain,
        ),
        const SizedBox(height: 4),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Text(
            l10n.authTagline,
            style: AppTextStyles.subheadline(color: Colors.white70),
            textAlign: TextAlign.center,
          ),
        ),
      ],
    );
  }
}

class _Footer extends StatelessWidget {
  const _Footer();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        children: [
          Text(
            l10n.authAgreeTo,
            style: AppTextStyles.footnote(color: Colors.white60),
          ),
          const SizedBox(height: 8),
          RichText(
            textAlign: TextAlign.center,
            text: TextSpan(
              style: AppTextStyles.footnote(color: Colors.white60),
              children: [
                TextSpan(
                  text: l10n.authTermsOfService,
                  style: AppTextStyles.footnote(
                    color: AppColors.neonCyan,
                  ).copyWith(decoration: TextDecoration.underline),
                  recognizer: TapGestureRecognizer()..onTap = () {},
                ),
                TextSpan(text: l10n.authAnd),
                TextSpan(
                  text: l10n.authPrivacyPolicy,
                  style: AppTextStyles.footnote(
                    color: AppColors.neonCyan,
                  ).copyWith(decoration: TextDecoration.underline),
                  recognizer: TapGestureRecognizer()..onTap = () {},
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
