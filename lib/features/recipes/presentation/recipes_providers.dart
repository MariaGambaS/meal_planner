import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';

import '../../../core/network/dio_client.dart';
import '../data/recipes_local_cache.dart';
import '../data/recipes_repository_impl.dart';
import '../data/themealdb_remote.dart';
import '../domain/meal.dart';
import '../domain/meal_category.dart';
import '../domain/recipes_repository.dart';

final _dioProvider = Provider<Dio>((ref) {
  final dio = buildMealDbDio();
  ref.onDispose(dio.close);
  return dio;
});

final recipesRepositoryProvider = Provider<RecipesRepository>((ref) {
  final remote = TheMealDbRemote(ref.read(_dioProvider));
  final cache = RecipesLocalCache(
    Hive.box<String>(RecipesLocalCache.categoriesBoxName),
    Hive.box<String>(RecipesLocalCache.mealsBoxName),
  );
  return RecipesRepositoryImpl(remote, cache);
});

final categoriesProvider = FutureProvider<List<MealCategory>>(
  (ref) => ref.read(recipesRepositoryProvider).getCategories(),
);

/// Detail for one meal id (family provider, used by the detail screen).
final mealDetailProvider = FutureProvider.family<Meal, String>(
  (ref, id) => ref.read(recipesRepositoryProvider).getMealDetail(id),
);

// ---- Explore state: either a selected category or a search query ----

class ExploreState {
  const ExploreState({this.category = 'Beef', this.query = ''});

  final String category;
  final String query;

  bool get isSearching => query.trim().isNotEmpty;

  ExploreState copyWith({String? category, String? query}) => ExploreState(
        category: category ?? this.category,
        query: query ?? this.query,
      );
}

class ExploreNotifier extends Notifier<ExploreState> {
  @override
  ExploreState build() => const ExploreState();

  /// Picking a category also clears any active search.
  void selectCategory(String category) =>
      state = ExploreState(category: category);

  void setQuery(String query) => state = state.copyWith(query: query);

  void clearQuery() => state = state.copyWith(query: '');
}

final exploreNotifierProvider =
    NotifierProvider<ExploreNotifier, ExploreState>(ExploreNotifier.new);

/// The grid results: search results when searching, otherwise the selected
/// category.
final exploreResultsProvider = FutureProvider<List<MealSummary>>((ref) async {
  final explore = ref.watch(exploreNotifierProvider);
  final repo = ref.read(recipesRepositoryProvider);
  if (explore.isSearching) {
    return repo.searchByName(explore.query.trim());
  }
  return repo.getByCategory(explore.category);
});
