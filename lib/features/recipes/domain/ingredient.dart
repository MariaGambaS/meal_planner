/// A single ingredient line from a recipe: a name and its measure.
class Ingredient {
  const Ingredient({required this.name, required this.measure});

  final String name;

  /// Free-text amount, e.g. "200g", "1 cup", or "" when the API gave none.
  final String measure;

  Map<String, dynamic> toMap() => {'name': name, 'measure': measure};

  factory Ingredient.fromMap(Map<String, dynamic> map) => Ingredient(
        name: (map['name'] ?? '') as String,
        measure: (map['measure'] ?? '') as String,
      );
}
