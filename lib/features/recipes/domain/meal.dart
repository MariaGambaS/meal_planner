import 'ingredient.dart';

/// Lightweight meal used in grids and lists (filter/search results).
class MealSummary {
  const MealSummary({
    required this.id,
    required this.name,
    required this.thumb,
  });

  final String id;
  final String name;
  final String thumb;
}

/// A full recipe with ingredients and instructions.
class Meal {
  const Meal({
    required this.id,
    required this.name,
    required this.thumb,
    required this.category,
    required this.area,
    required this.instructions,
    required this.ingredients,
    this.youtubeUrl,
    this.sourceUrl,
  });

  final String id;
  final String name;
  final String thumb;
  final String category;
  final String area;
  final String instructions;
  final List<Ingredient> ingredients;
  final String? youtubeUrl;
  final String? sourceUrl;

  bool get hasYoutube => youtubeUrl != null && youtubeUrl!.isNotEmpty;

  MealSummary toSummary() =>
      MealSummary(id: id, name: name, thumb: thumb);

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'thumb': thumb,
        'category': category,
        'area': area,
        'instructions': instructions,
        'youtubeUrl': youtubeUrl,
        'sourceUrl': sourceUrl,
        'ingredients': ingredients.map((i) => i.toMap()).toList(),
      };

  factory Meal.fromMap(Map<String, dynamic> map) => Meal(
        id: (map['id'] ?? '') as String,
        name: (map['name'] ?? '') as String,
        thumb: (map['thumb'] ?? '') as String,
        category: (map['category'] ?? '') as String,
        area: (map['area'] ?? '') as String,
        instructions: (map['instructions'] ?? '') as String,
        youtubeUrl: map['youtubeUrl'] as String?,
        sourceUrl: map['sourceUrl'] as String?,
        ingredients: ((map['ingredients'] as List?) ?? const [])
            .map((e) => Ingredient.fromMap(
                  Map<String, dynamic>.from(e as Map),
                ))
            .toList(),
      );
}
