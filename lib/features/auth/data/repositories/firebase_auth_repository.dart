import 'package:supabase_flutter/supabase_flutter.dart';

import '../../domain/repositories/i_auth_repository.dart';

/// Firebase-backed auth — kept for legacy reference only.
/// The app uses [SupabaseAuthRepository] in production.
/// This stub satisfies the interface to silence the analyzer.
class FirebaseAuthRepository implements IAuthRepository {
  @override
  Stream<User?> authStateChanges() => const Stream.empty();

  @override
  User? get currentUser => null;

  @override
  Future<User> signInWithGoogle() async =>
      throw UnimplementedError('Use SupabaseAuthRepository');

  @override
  Future<void> signOut() async {}
}
