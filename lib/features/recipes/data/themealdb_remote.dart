import 'package:dio/dio.dart';

import '../../../core/network/failure.dart';
import '../domain/meal.dart';
import '../domain/meal_category.dart';
import 'meal_mappers.dart';

/// Talks to TheMealDB over Dio. The interceptor already maps transport errors
/// to [Failure]; this layer just unwraps them and parses the JSON.
class TheMealDbRemote {
  TheMealDbRemote(this._dio);

  final Dio _dio;

  Future<List<MealCategory>> fetchCategories() => _guard(() async {
        final res = await _dio.get<Map<String, dynamic>>('categories.php');
        final list = (res.data?['categories'] as List?)
                ?.cast<Map<String, dynamic>>() ??
            const [];
        return list.map(MealMappers.category).toList();
      });

  Future<List<MealSummary>> filterByCategory(String category) =>
      _guard(() async {
        final res = await _dio.get<Map<String, dynamic>>(
          'filter.php',
          queryParameters: {'c': category},
        );
        return MealMappers.mealsList(res.data ?? const {})
            .map(MealMappers.summary)
            .toList();
      });

  Future<List<MealSummary>> searchByName(String query) => _guard(() async {
        final res = await _dio.get<Map<String, dynamic>>(
          'search.php',
          queryParameters: {'s': query},
        );
        return MealMappers.mealsList(res.data ?? const {})
            .map(MealMappers.summary)
            .toList();
      });

  Future<Meal> lookup(String id) => _guard(() async {
        final res = await _dio.get<Map<String, dynamic>>(
          'lookup.php',
          queryParameters: {'i': id},
        );
        final meals = MealMappers.mealsList(res.data ?? const {});
        if (meals.isEmpty) throw const Failure('Recipe not found.');
        return MealMappers.meal(meals.first);
      });

  Future<Meal> random() => _guard(() async {
        final res = await _dio.get<Map<String, dynamic>>('random.php');
        final meals = MealMappers.mealsList(res.data ?? const {});
        if (meals.isEmpty) throw const Failure('No recipe found. Try again.');
        return MealMappers.meal(meals.first);
      });

  Future<T> _guard<T>(Future<T> Function() run) async {
    try {
      return await run();
    } on DioException catch (e) {
      final err = e.error;
      throw err is Failure ? err : const Failure('Network error.');
    }
  }
}
