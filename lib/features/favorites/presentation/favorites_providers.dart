import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/presentation/auth_providers.dart';
import '../../recipes/domain/meal.dart';
import '../data/favorites_repository_impl.dart';
import '../domain/favorites_repository.dart';

final favoritesRepositoryProvider = Provider<FavoritesRepository>(
  (ref) => FavoritesRepositoryImpl(
    ref.read(firebaseAuthProvider),
    ref.read(firestoreProvider),
  ),
);

final favoritesProvider = StreamProvider<List<MealSummary>>(
  (ref) => ref.watch(favoritesRepositoryProvider).watchFavorites(),
);

final isFavoriteProvider = StreamProvider.family<bool, String>(
  (ref, mealId) =>
      ref.watch(favoritesRepositoryProvider).watchIsFavorite(mealId),
);
