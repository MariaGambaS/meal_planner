import '../domain/ingredient.dart';
import '../domain/meal.dart';
import '../domain/meal_category.dart';

/// Pure functions that turn TheMealDB JSON into domain models.
/// Kept separate so DTO parsing can be unit tested.
class MealMappers {
  const MealMappers._();

  static MealCategory category(Map<String, dynamic> json) => MealCategory(
        name: (json['strCategory'] ?? '') as String,
        thumb: (json['strCategoryThumb'] ?? '') as String,
        description: (json['strCategoryDescription'] ?? '') as String,
      );

  static MealSummary summary(Map<String, dynamic> json) => MealSummary(
        id: (json['idMeal'] ?? '') as String,
        name: (json['strMeal'] ?? '') as String,
        thumb: (json['strMealThumb'] ?? '') as String,
      );

  /// Builds a full [Meal], collecting ingredients 1..20 and skipping the
  /// empty/null ones.
  static Meal meal(Map<String, dynamic> json) {
    final ingredients = <Ingredient>[];
    for (var i = 1; i <= 20; i++) {
      final name = (json['strIngredient$i'] ?? '').toString().trim();
      final measure = (json['strMeasure$i'] ?? '').toString().trim();
      if (name.isNotEmpty) {
        ingredients.add(Ingredient(name: name, measure: measure));
      }
    }

    String? nonEmpty(String? value) =>
        (value == null || value.trim().isEmpty) ? null : value.trim();

    return Meal(
      id: (json['idMeal'] ?? '') as String,
      name: (json['strMeal'] ?? '') as String,
      thumb: (json['strMealThumb'] ?? '') as String,
      category: (json['strCategory'] ?? '') as String,
      area: (json['strArea'] ?? '') as String,
      instructions: (json['strInstructions'] ?? '') as String,
      ingredients: ingredients,
      youtubeUrl: nonEmpty(json['strYoutube'] as String?),
      sourceUrl: nonEmpty(json['strSource'] as String?),
    );
  }

  /// TheMealDB returns `"meals": null` when there are no results; treat that
  /// as an empty list rather than an error.
  static List<Map<String, dynamic>> mealsList(Map<String, dynamic> body) {
    final meals = body['meals'];
    if (meals == null) return const [];
    return (meals as List).cast<Map<String, dynamic>>();
  }
}
