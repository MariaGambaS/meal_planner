import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/auth_repository_impl.dart';
import '../domain/auth_repository.dart';

final firebaseAuthProvider = Provider<FirebaseAuth>(
  (ref) => FirebaseAuth.instance,
);

final firestoreProvider = Provider<FirebaseFirestore>(
  (ref) => FirebaseFirestore.instance,
);

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => AuthRepositoryImpl(
    ref.read(firebaseAuthProvider),
    ref.read(firestoreProvider),
  ),
);

/// Current Firebase user as a stream (null when signed out).
final authStateProvider = StreamProvider<User?>(
  (ref) => ref.watch(authRepositoryProvider).authStateChanges(),
);

/// Tracks sign-in state **and** whether the user has a household, and notifies
/// the router so it can redirect. Kept as a plain [ChangeNotifier] so GoRouter
/// can use it directly as `refreshListenable`.
class AuthNotifier extends ChangeNotifier {
  AuthNotifier(this._auth, this._firestore) {
    _authSub = _auth.authStateChanges().listen(_onAuthChanged);
  }

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  StreamSubscription<User?>? _authSub;
  StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>? _userDocSub;

  /// False until the first auth event arrives (splash shows meanwhile).
  bool initialized = false;

  /// For a signed-in user, false until the `users/{uid}` doc has been read.
  bool userDocLoaded = false;

  User? user;
  String? householdId;

  bool get isSignedIn => user != null;
  bool get hasHousehold => householdId != null;

  void _onAuthChanged(User? next) {
    initialized = true;
    user = next;
    _userDocSub?.cancel();

    if (next == null) {
      householdId = null;
      userDocLoaded = true;
      notifyListeners();
      return;
    }

    // Listen to the profile so joining/leaving a household redirects live.
    userDocLoaded = false;
    _userDocSub = _firestore
        .collection('users')
        .doc(next.uid)
        .snapshots()
        .listen((doc) {
      householdId = doc.data()?['householdId'] as String?;
      userDocLoaded = true;
      notifyListeners();
    });
    notifyListeners();
  }

  @override
  void dispose() {
    _authSub?.cancel();
    _userDocSub?.cancel();
    super.dispose();
  }
}

final authNotifierProvider = Provider<AuthNotifier>((ref) {
  final notifier = AuthNotifier(
    ref.read(firebaseAuthProvider),
    ref.read(firestoreProvider),
  );
  ref.onDispose(notifier.dispose);
  return notifier;
});
