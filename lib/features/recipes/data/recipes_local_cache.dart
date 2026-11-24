import 'dart:convert';

import 'package:hive/hive.dart';

import '../domain/meal.dart';
import '../domain/meal_category.dart';

/// Hive-backed cache for categories and recipe details. Values are stored as
/// JSON strings so no Hive type adapters are needed.
class RecipesLocalCache {
  RecipesLocalCache(this._categoriesBox, this._mealsBox);

  static const categoriesBoxName = 'cache_categories';
  static const mealsBoxName = 'cache_meals';
  static const _categoriesKey = 'all';

  final Box<String> _categoriesBox;
  final Box<String> _mealsBox;

  Future<void> saveCategories(List<MealCategory> categories) {
    final json = jsonEncode(categories.map((c) => c.toMap()).toList());
    return _categoriesBox.put(_categoriesKey, json);
  }

  List<MealCategory>? readCategories() {
    final json = _categoriesBox.get(_categoriesKey);
    if (json == null) return null;
    final list = (jsonDecode(json) as List).cast<Map<String, dynamic>>();
    return list.map(MealCategory.fromMap).toList();
  }

  Future<void> saveMeal(Meal meal) =>
      _mealsBox.put(meal.id, jsonEncode(meal.toMap()));

  Meal? readMeal(String id) {
    final json = _mealsBox.get(id);
    if (json == null) return null;
    return Meal.fromMap(jsonDecode(json) as Map<String, dynamic>);
  }
}
