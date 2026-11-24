import '../../recipes/domain/meal.dart';

/// Contract for a user's saved recipes (private to each user).
abstract class FavoritesRepository {
  /// The user's favorites, most recently saved first.
  Stream<List<MealSummary>> watchFavorites();

  /// Whether [mealId] is currently a favorite.
  Stream<bool> watchIsFavorite(String mealId);

  /// Adds the meal to favorites, or removes it if already saved.
  Future<void> toggle(Meal meal);
}
