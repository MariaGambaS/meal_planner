import 'meal.dart';
import 'meal_category.dart';

/// Contract for fetching recipes from TheMealDB (with a local cache).
abstract class RecipesRepository {
  Future<List<MealCategory>> getCategories();

  Future<List<MealSummary>> getByCategory(String category);

  Future<List<MealSummary>> searchByName(String query);

  Future<Meal> getMealDetail(String id);

  Future<Meal> getRandomMeal();
}
