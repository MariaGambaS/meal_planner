import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../core/network/failure.dart';
import '../domain/grocery_models.dart';

/// Firestore access for manual items and the shared check marks.
class GroceryRepository {
  GroceryRepository(this._auth, this._firestore);

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  DocumentReference<Map<String, dynamic>> _household(String hid) =>
      _firestore.collection('households').doc(hid);

  // ---- Manual items ----

  Stream<List<ManualItem>> watchManualItems(String hid, String weekId) {
    return _household(hid)
        .collection('manualItems')
        .where('weekId', isEqualTo: weekId)
        .snapshots()
        .map((snap) => snap.docs.map(ManualItem.fromDoc).toList());
  }

  Future<void> addManualItem(
    String hid,
    String weekId,
    String name,
    String measure,
  ) async {
    final uid = _auth.currentUser?.uid;
    try {
      await _household(hid).collection('manualItems').add({
        'weekId': weekId,
        'name': name.trim(),
        'measure': measure.trim(),
        'addedBy': uid,
        'createdAt': FieldValue.serverTimestamp(),
      });
    } on FirebaseException catch (e) {
      throw Failure(e.message ?? 'Could not add the item.');
    }
  }

  Future<void> removeManualItem(String hid, String itemId) async {
    try {
      await _household(hid).collection('manualItems').doc(itemId).delete();
    } on FirebaseException catch (e) {
      throw Failure(e.message ?? 'Could not remove the item.');
    }
  }

  // ---- Check marks (shared in real time) ----

  Stream<Map<String, GroceryCheck>> watchChecks(String hid, String weekId) {
    return _household(hid)
        .collection('groceryChecks')
        .where('weekId', isEqualTo: weekId)
        .snapshots()
        .map((snap) {
      final map = <String, GroceryCheck>{};
      for (final doc in snap.docs) {
        final check = GroceryCheck.fromDoc(doc);
        if (check.normalizedName.isNotEmpty) {
          map[check.normalizedName] = check;
        }
      }
      return map;
    });
  }

  Future<void> setCheck({
    required String hid,
    required String weekId,
    required String normalizedName,
    required bool checked,
  }) async {
    final user = _auth.currentUser;
    final docId = '${weekId}_${_sanitize(normalizedName)}';
    try {
      await _household(hid).collection('groceryChecks').doc(docId).set({
        'weekId': weekId,
        'normalizedName': normalizedName,
        'checked': checked,
        'checkedBy': user?.uid,
        'checkedByName': user?.displayName ?? 'Member',
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } on FirebaseException catch (e) {
      throw Failure(e.message ?? 'Could not update the item.');
    }
  }

  /// Firestore doc ids can't contain "/" and shouldn't have spaces.
  static String _sanitize(String name) =>
      name.replaceAll(RegExp(r'[^a-z0-9]'), '_');
}
