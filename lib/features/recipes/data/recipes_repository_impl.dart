import 'dart:async';

import '../domain/meal.dart';
import '../domain/meal_category.dart';
import '../domain/recipes_repository.dart';
import 'recipes_local_cache.dart';
import 'themealdb_remote.dart';

class RecipesRepositoryImpl implements RecipesRepository {
  RecipesRepositoryImpl(this._remote, this._cache);

  final TheMealDbRemote _remote;
  final RecipesLocalCache _cache;

  // ---- Categories: cache-first, refresh in the background ----
  @override
  Future<List<MealCategory>> getCategories() async {
    final cached = _cache.readCategories();
    if (cached != null && cached.isNotEmpty) {
      unawaited(_refreshCategories());
      return cached;
    }
    final fresh = await _remote.fetchCategories();
    await _cache.saveCategories(fresh);
    return fresh;
  }

  Future<void> _refreshCategories() async {
    try {
      await _cache.saveCategories(await _remote.fetchCategories());
    } catch (_) {
      // Network failed: keep the cached copy.
    }
  }

  // ---- Lists: network only (results are small and change often) ----
  @override
  Future<List<MealSummary>> getByCategory(String category) =>
      _remote.filterByCategory(category);

  @override
  Future<List<MealSummary>> searchByName(String query) =>
      _remote.searchByName(query);

  // ---- Detail: cache-first, refresh in the background ----
  @override
  Future<Meal> getMealDetail(String id) async {
    final cached = _cache.readMeal(id);
    if (cached != null) {
      unawaited(_refreshMeal(id));
      return cached;
    }
    final fresh = await _remote.lookup(id);
    await _cache.saveMeal(fresh);
    return fresh;
  }

  Future<void> _refreshMeal(String id) async {
    try {
      await _cache.saveMeal(await _remote.lookup(id));
    } catch (_) {
      // Keep the cached copy.
    }
  }

  @override
  Future<Meal> getRandomMeal() async {
    final meal = await _remote.random();
    await _cache.saveMeal(meal); // so its detail opens from cache later
    return meal;
  }
}
