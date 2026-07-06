import 'package:flutter/services.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../core/config/app_config.dart';

import '../../domain/repositories/i_auth_repository.dart';

class SupabaseAuthRepository implements IAuthRepository {
  SupabaseAuthRepository({
    SupabaseClient? supabaseClient,
    GoogleSignIn? googleSignIn,
  })  : _supabaseClient = supabaseClient ?? Supabase.instance.client,
        _googleSignIn = googleSignIn ?? GoogleSignIn.instance;

  final SupabaseClient _supabaseClient;
  final GoogleSignIn _googleSignIn;

  bool _googleInitialized = false;

  Future<void> _ensureGoogleSignInInitialized() async {
    if (_googleInitialized) return;
    await _googleSignIn.initialize(
      clientId: AppConfig.googleClientId, // لتعريف التطبيق على iOS
      serverClientId: AppConfig.googleWebClientId, // مهم جداً للأندرويد لاستخراج idToken
    );
    _googleInitialized = true;
  }

  @override
  Stream<User?> authStateChanges() => 
      _supabaseClient.auth.onAuthStateChange.map((event) => event.session?.user);

  @override
  User? get currentUser => _supabaseClient.auth.currentUser;

  @override
  Future<User> signInWithGoogle() async {
    try {
      await _ensureGoogleSignInInitialized();

      // Clear any corrupted account cache
      await _googleSignIn.signOut();

      if (!_googleSignIn.supportsAuthenticate()) {
        throw Exception('تسجيل الدخول بـ Google غير مدعوم على هذا الجهاز.');
      }

      final account = await _googleSignIn.authenticate(
        scopeHint: ['email', 'profile', 'openid'],
      );

      final authentication = account.authentication;
      final idToken = authentication.idToken;
      
      if (idToken == null || idToken.isEmpty) {
        // ignore: avoid_print
        print('Google Auth Error: idToken is null or empty. Please verify Web Client ID configuration.');
        throw Exception('تعذّر الحصول على رمز Google ID Token. يرجى التحقق من إعدادات الـ Web Client ID.');
      }

      String? accessToken;
      try {
        final authorization = await account.authorizationClient.authorizeScopes(
          ['email', 'profile', 'openid'],
        );
        accessToken = authorization.accessToken;
      } on Object {
        // Ignoring scope authorization error
      }

      // Authenticate with Supabase using the extracted tokens
      final response = await _supabaseClient.auth.signInWithIdToken(
        provider: OAuthProvider.google,
        idToken: idToken,
        accessToken: accessToken,
      );

      final user = response.user;
      if (user == null) {
        throw Exception('فشل إنشاء جلسة في Supabase.');
      }

      return user;
    } on PlatformException catch (e) {
      // ignore: avoid_print
      print("🚨 GOOGLE CRITICAL CODE: ${e.code}");
      // ignore: avoid_print
      print("🚨 GOOGLE ERROR MESSAGE: ${e.message}");
      // ignore: avoid_print
      print("🚨 GOOGLE DETAILS: ${e.details}");
      rethrow;
    } catch (e) {
      // ignore: avoid_print
      print("🚨 GENERAL EXCEPTION: $e");
      rethrow;
    }
  }

  @override
  Future<void> signOut() async {
    await Future.wait([
      _googleSignIn.signOut(),
      _supabaseClient.auth.signOut(),
    ]);
  }
}
