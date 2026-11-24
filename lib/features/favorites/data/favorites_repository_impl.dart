import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../core/network/failure.dart';
import '../../recipes/domain/meal.dart';
import '../domain/favorites_repository.dart';

class FavoritesRepositoryImpl implements FavoritesRepository {
  FavoritesRepositoryImpl(this._auth, this._firestore);

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _favorites {
    final uid = _auth.currentUser?.uid;
    if (uid == null) throw const Failure('You are not signed in.');
    return _firestore.collection('users').doc(uid).collection('favorites');
  }

  @override
  Stream<List<MealSummary>> watchFavorites() {
    return _favorites
        .orderBy('savedAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs
            .map((doc) => MealSummary(
                  id: doc.id,
                  name: (doc.data()['name'] ?? '') as String,
                  thumb: (doc.data()['thumb'] ?? '') as String,
                ))
            .toList());
  }

  @override
  Stream<bool> watchIsFavorite(String mealId) =>
      _favorites.doc(mealId).snapshots().map((doc) => doc.exists);

  @override
  Future<void> toggle(Meal meal) async {
    final ref = _favorites.doc(meal.id);
    try {
      final snap = await ref.get();
      if (snap.exists) {
        await ref.delete();
      } else {
        await ref.set({
          'name': meal.name,
          'thumb': meal.thumb,
          'category': meal.category,
          'savedAt': FieldValue.serverTimestamp(),
        });
      }
    } on FirebaseException catch (e) {
      throw Failure(e.message ?? 'Could not update favorites.');
    }
  }
}
