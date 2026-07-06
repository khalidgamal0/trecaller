import 'dart:convert';
import 'dart:developer' as developer;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/config/app_assets.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../auth/presentation/providers/auth_providers.dart';

class SplashPage extends ConsumerStatefulWidget {
  const SplashPage({super.key});

  @override
  ConsumerState<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends ConsumerState<SplashPage> {
  bool _navigated = false;

  Future<void> _routeForUser(User? user) async {
    // --- DEBUG SESSION DATA INJECTION ---
    if (user != null) {
      developer.log(
          '================= SUPABASE USER FULL OBJECT =================');
      developer.log(jsonEncode(user.toJson()));
      developer.log(
          '================= USER METADATA ONLY =================');
      developer.log(jsonEncode(user.userMetadata));
      developer.log(
          '===========================================================');
    } else {
      developer.log(
          '❌ No active authenticated user found in session memory.');
    }
    // --- END DEBUG SESSION DATA INJECTION ---

    if (_navigated || !mounted) return;

    await Future<void>.delayed(const Duration(milliseconds: 2000));
    if (!mounted) return;

    final prefs = await SharedPreferences.getInstance();
    final hasSeenConsent = prefs.getBool('hasSeenConsentScreen') ?? false;

    if (!mounted) return;
    _navigated = true;

    if (user == null) {
      context.go('/auth');
      return;
    }

    if (!hasSeenConsent) {
      context.go('/contact-consent');
      return;
    }

    context.go('/home');
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(authStateChangesProvider, (previous, next) {
      next.when(
        data: (user) => _routeForUser(user),
        loading: () {},
        error: (_, __) => _routeForUser(null),
      );
    });

    final authAsync = ref.watch(authStateChangesProvider);

    authAsync.when(
      data: (user) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _routeForUser(user);
        });
      },
      loading: () {},
      error: (_, __) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _routeForUser(null);
        });
      },
    );

    final assetPath = Theme.of(context).brightness == Brightness.dark
        ? AppAssets.darkLogo
        : AppAssets.homeBranding;

    return Scaffold(
      backgroundColor: Colors.black,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(
              assetPath,
              width: 300,
              height: 300,
              fit: BoxFit.contain,
            ),
            const SizedBox(height: 32),
            ShaderMask(
              shaderCallback: (bounds) => const LinearGradient(
                colors: [AppColors.neonPink, AppColors.neonCyan],
              ).createShader(bounds),
              child: const SizedBox(
                width: 32,
                height: 32,
                child: CircularProgressIndicator(
                  strokeWidth: 3.0,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
