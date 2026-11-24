import 'package:firebase_auth/firebase_auth.dart';

/// Contract for authentication. The presentation layer depends only on this,
/// never on FirebaseAuth or GoogleSignIn directly.
abstract class AuthRepository {
  /// Emits the current user (or null) whenever the sign-in state changes.
  Stream<User?> authStateChanges();

  User? get currentUser;

  Future<void> signInWithEmail({
    required String email,
    required String password,
  });

  /// Creates the account, sets the display name and the `users/{uid}` doc.
  Future<void> registerWithEmail({
    required String name,
    required String email,
    required String password,
  });

  Future<void> signInWithGoogle();

  Future<void> sendPasswordReset(String email);

  Future<void> signOut();
}
