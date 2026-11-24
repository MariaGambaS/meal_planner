import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../core/network/failure.dart';
import '../../../core/utils/invite_code.dart';
import '../domain/household.dart';
import '../domain/household_repository.dart';

class HouseholdRepositoryImpl implements HouseholdRepository {
  HouseholdRepositoryImpl(this._auth, this._firestore);

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  String get _uid {
    final user = _auth.currentUser;
    if (user == null) throw const Failure('You are not signed in.');
    return user.uid;
  }

  CollectionReference<Map<String, dynamic>> get _users =>
      _firestore.collection('users');
  CollectionReference<Map<String, dynamic>> get _households =>
      _firestore.collection('households');
  CollectionReference<Map<String, dynamic>> get _inviteCodes =>
      _firestore.collection('inviteCodes');

  /// Reads the user's display name from their profile (fallback to the auth
  /// profile, then "Member").
  Future<String> _displayName(String uid) async {
    final doc = await _users.doc(uid).get();
    final name = doc.data()?['displayName'] as String?;
    return name ?? _auth.currentUser?.displayName ?? 'Member';
  }

  /// Generates an invite code that is not already taken.
  Future<String> _uniqueInviteCode() async {
    for (var attempt = 0; attempt < 10; attempt++) {
      final code = generateInviteCode();
      final existing = await _inviteCodes.doc(code).get();
      if (!existing.exists) return code;
    }
    throw const Failure('Could not generate an invite code. Try again.');
  }

  @override
  Future<String> createHousehold(String name) async {
    final uid = _uid;
    final trimmed = name.trim();
    if (trimmed.isEmpty) throw const Failure('Please enter a household name.');

    try {
      final displayName = await _displayName(uid);
      final code = await _uniqueInviteCode();
      final householdRef = _households.doc(); // auto id

      final batch = _firestore.batch()
        ..set(householdRef, {
          'name': trimmed,
          'ownerId': uid,
          'inviteCode': code,
          'memberIds': [uid],
          'members': {uid: displayName},
          'createdAt': FieldValue.serverTimestamp(),
        })
        ..set(_inviteCodes.doc(code), {'householdId': householdRef.id})
        ..update(_users.doc(uid), {'householdId': householdRef.id});

      await batch.commit();
      return householdRef.id;
    } on FirebaseException catch (e) {
      throw Failure(e.message ?? 'Could not create the household.');
    }
  }

  @override
  Future<void> joinHousehold(String inviteCode) async {
    final uid = _uid;
    final code = inviteCode.trim().toUpperCase();
    if (!isValidInviteCode(code)) {
      throw const Failure('That invite code is not valid.');
    }

    try {
      final codeDoc = await _inviteCodes.doc(code).get();
      if (!codeDoc.exists) {
        throw const Failure('No household found for that code.');
      }
      final hid = codeDoc.data()!['householdId'] as String;
      final displayName = await _displayName(uid);

      final batch = _firestore.batch()
        ..update(_households.doc(hid), {
          'memberIds': FieldValue.arrayUnion([uid]),
          'members.$uid': displayName,
        })
        ..update(_users.doc(uid), {'householdId': hid});

      await batch.commit();
    } on FirebaseException catch (e) {
      throw Failure(e.message ?? 'Could not join the household.');
    }
  }

  @override
  Future<void> leaveHousehold() async {
    final uid = _uid;
    try {
      final userDoc = await _users.doc(uid).get();
      final hid = userDoc.data()?['householdId'] as String?;
      if (hid == null) return; // nothing to leave

      final batch = _firestore.batch()
        ..update(_households.doc(hid), {
          'memberIds': FieldValue.arrayRemove([uid]),
          'members.$uid': FieldValue.delete(),
        })
        ..update(_users.doc(uid), {'householdId': null});

      await batch.commit();
    } on FirebaseException catch (e) {
      throw Failure(e.message ?? 'Could not leave the household.');
    }
  }

  @override
  Future<void> renameHousehold(String name) async {
    final uid = _uid;
    final trimmed = name.trim();
    if (trimmed.isEmpty) throw const Failure('Please enter a household name.');
    try {
      final userDoc = await _users.doc(uid).get();
      final hid = userDoc.data()?['householdId'] as String?;
      if (hid == null) throw const Failure('You have no household.');
      await _households.doc(hid).update({'name': trimmed});
    } on FirebaseException catch (e) {
      throw Failure(e.message ?? 'Could not rename the household.');
    }
  }

  @override
  Stream<Household?> watchCurrentHousehold() {
    final user = _auth.currentUser;
    if (user == null) return Stream.value(null);

    // React to the user's householdId, then stream that household.
    return _users.doc(user.uid).snapshots().asyncExpand((userDoc) {
      final hid = userDoc.data()?['householdId'] as String?;
      if (hid == null) return Stream<Household?>.value(null);
      return _households.doc(hid).snapshots().map(
            (doc) => doc.exists ? Household.fromDoc(doc) : null,
          );
    });
  }
}
