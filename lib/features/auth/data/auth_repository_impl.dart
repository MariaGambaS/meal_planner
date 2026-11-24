import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:google_sign_in/google_sign_in.dart';

import '../../../core/config/app_config.dart';
import '../../../core/network/failure.dart';
import '../domain/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl(this._auth, this._firestore);

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  bool _googleInitialized = false;

  @override
  Stream<User?> authStateChanges() => _auth.authStateChanges();

  @override
  User? get currentUser => _auth.currentUser;

  @override
  Future<void> signInWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      final cred = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      // Make sure the Firestore profile exists (e.g. for older accounts).
      await _ensureUserDoc(cred.user!);
    } on FirebaseAuthException catch (e) {
      throw Failure(_authMessage(e), code: e.code);
    }
  }

  @override
  Future<void> registerWithEmail({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      final cred = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final user = cred.user!;
      await user.updateDisplayName(name.trim());
      await _ensureUserDoc(user, displayName: name.trim());
    } on FirebaseAuthException catch (e) {
      throw Failure(_authMessage(e), code: e.code);
    }
  }

  @override
  Future<void> signInWithGoogle() async {
    // On web, google_sign_in's `authenticate()` is unavailable; the idiomatic
    // path is Firebase's popup flow. Native platforms use google_sign_in 7.x.
    if (kIsWeb) {
      try {
        final userCred = await _auth.signInWithPopup(GoogleAuthProvider());
        await _ensureUserDoc(
          userCred.user!,
          displayName: userCred.user!.displayName,
        );
      } on FirebaseAuthException catch (e) {
        if (e.code == 'popup-closed-by-user' ||
            e.code == 'cancelled-popup-request') {
          return; // User closed the popup: silent cancel.
        }
        throw Failure(_authMessage(e), code: e.code);
      }
      return;
    }

    final google = GoogleSignIn.instance;
    try {
      if (!_googleInitialized) {
        await google.initialize(
          serverClientId: AppConfig.googleServerClientId,
        );
        _googleInitialized = true;
      }

      if (!google.supportsAuthenticate()) {
        throw const Failure('Google Sign-In is not supported on this platform.');
      }

      final account = await google.authenticate();
      final idToken = account.authentication.idToken;
      if (idToken == null) {
        throw const Failure(
          'Could not get a Google token. Check the Web client ID setup.',
        );
      }

      final credential = GoogleAuthProvider.credential(idToken: idToken);
      final userCred = await _auth.signInWithCredential(credential);
      await _ensureUserDoc(
        userCred.user!,
        displayName: account.displayName ?? userCred.user!.displayName,
      );
    } on GoogleSignInException catch (e) {
      // User closed the sheet: treat as a silent cancel, not an error.
      if (e.code == GoogleSignInExceptionCode.canceled) return;
      throw Failure('Google Sign-In failed: ${e.description ?? e.code.name}');
    } on FirebaseAuthException catch (e) {
      throw Failure(_authMessage(e), code: e.code);
    }
  }

  @override
  Future<void> sendPasswordReset(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
    } on FirebaseAuthException catch (e) {
      throw Failure(_authMessage(e), code: e.code);
    }
  }

  @override
  Future<void> signOut() async {
    // Sign out of Google too so the next sign-in shows the account picker.
    try {
      await GoogleSignIn.instance.signOut();
    } catch (_) {
      // Ignore: Google may never have been initialized this session.
    }
    await _auth.signOut();
  }

  /// Creates `users/{uid}` on first sign-in. Idempotent.
  Future<void> _ensureUserDoc(User user, {String? displayName}) async {
    final ref = _firestore.collection('users').doc(user.uid);
    final snap = await ref.get();
    if (snap.exists) return;

    await ref.set({
      'displayName': displayName ?? user.displayName ?? 'Member',
      'email': user.email,
      'householdId': null,
      'dinnerReminder': {'enabled': false, 'hour': 17, 'minute': 0},
    });
  }

  String _authMessage(FirebaseAuthException e) {
    switch (e.code) {
      case 'invalid-email':
        return 'That email address looks invalid.';
      case 'user-disabled':
        return 'This account has been disabled.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Wrong email or password.';
      case 'email-already-in-use':
        return 'An account already exists for that email.';
      case 'weak-password':
        return 'Please choose a stronger password (6+ characters).';
      case 'network-request-failed':
        return 'No internet connection. Please try again.';
      case 'too-many-requests':
        return 'Too many attempts. Please wait a moment and retry.';
      default:
        return e.message ?? 'Authentication failed. Please try again.';
    }
  }
}
