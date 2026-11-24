import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../core/network/failure.dart';
import '../../../core/utils/week.dart';
import '../../recipes/domain/meal.dart';
import '../domain/plan_entry.dart';
import '../domain/plan_repository.dart';

class PlanRepositoryImpl implements PlanRepository {
  PlanRepositoryImpl(this._auth, this._firestore);

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> _entries(String hid) =>
      _firestore.collection('households').doc(hid).collection('planEntries');

  @override
  Stream<List<PlanEntry>> watchWeek(String householdId, String weekId) {
    return _entries(householdId)
        .where('weekId', isEqualTo: weekId)
        .snapshots()
        .map((snap) {
      final entries = snap.docs.map(PlanEntry.fromDoc).toList();
      // Sort by day, then by slot order (breakfast, lunch, dinner).
      entries.sort((a, b) {
        final byDate = a.date.compareTo(b.date);
        if (byDate != 0) return byDate;
        return a.slot.index.compareTo(b.slot.index);
      });
      return entries;
    });
  }

  @override
  Future<String> addMeal({
    required String householdId,
    required DateTime date,
    required MealSlot slot,
    required Meal meal,
  }) async {
    final user = _auth.currentUser;
    if (user == null) throw const Failure('You are not signed in.');

    final day = DateTime(date.year, date.month, date.day);
    final entry = PlanEntry(
      id: '',
      weekId: Week(day).id,
      date: day,
      slot: slot,
      mealId: meal.id,
      mealName: meal.name,
      thumb: meal.thumb,
      ingredients: meal.ingredients,
      addedBy: user.uid,
      addedByName: user.displayName ?? 'Member',
    );

    try {
      final ref = await _entries(householdId).add(entry.toData());
      return ref.id;
    } on FirebaseException catch (e) {
      throw Failure(e.message ?? 'Could not add the meal.');
    }
  }

  @override
  Future<void> removeEntry(String householdId, String entryId) async {
    try {
      await _entries(householdId).doc(entryId).delete();
    } on FirebaseException catch (e) {
      throw Failure(e.message ?? 'Could not remove the meal.');
    }
  }

  @override
  Future<String> restoreEntry(String householdId, PlanEntry entry) async {
    try {
      final ref = await _entries(householdId).add(entry.toData());
      return ref.id;
    } on FirebaseException catch (e) {
      throw Failure(e.message ?? 'Could not restore the meal.');
    }
  }
}
