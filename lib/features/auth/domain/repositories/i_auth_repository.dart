import 'package:supabase_flutter/supabase_flutter.dart';

/// Contract for Supabase-backed authentication.
abstract interface class IAuthRepository {
  Stream<User?> authStateChanges();

  User? get currentUser;

  Future<User> signInWithGoogle();

  Future<void> signOut();
}
