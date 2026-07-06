import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../l10n/app_localizations.dart';
import 'auth_providers.dart';

final authControllerProvider =
    AsyncNotifierProvider<AuthController, void>(AuthController.new);

class AuthController extends AsyncNotifier<void> {
  @override
  Future<void> build() async {}

  Future<void> signInWithGoogle() async {
    if (state.isLoading) return;

    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      await ref.read(authRepositoryProvider).signInWithGoogle();
    });
  }

  void clearError() {
    if (state.hasError) {
      state = const AsyncData(null);
    }
  }
}

String authErrorMessageAr(Object error, AppLocalizations l10n) {
  if (error is FirebaseAuthException) {
    switch (error.code) {
      case 'network-request-failed':
        return l10n.authNoInternet;
      case 'user-disabled':
        return l10n.authAccountDisabled;
      case 'account-exists-with-different-credential':
        return l10n.authWrongProvider;
      case 'popup-closed-by-user':
      case 'canceled':
      case 'google-sign-in-canceled':
        return l10n.authCancelled;
      default:
        final message = error.message;
        if (message != null && message.isNotEmpty) {
          return message;
        }
        return l10n.authError;
    }
  }

  return error.toString();
}
