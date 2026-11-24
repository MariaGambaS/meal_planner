/// A recipe category from TheMealDB (Beef, Chicken, Dessert…).
class MealCategory {
  const MealCategory({
    required this.name,
    required this.thumb,
    required this.description,
  });

  final String name;
  final String thumb;
  final String description;

  Map<String, dynamic> toMap() =>
      {'name': name, 'thumb': thumb, 'description': description};

  factory MealCategory.fromMap(Map<String, dynamic> map) => MealCategory(
        name: (map['name'] ?? '') as String,
        thumb: (map['thumb'] ?? '') as String,
        description: (map['description'] ?? '') as String,
      );
}
