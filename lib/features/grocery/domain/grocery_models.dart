import 'package:cloud_firestore/cloud_firestore.dart';

/// Aisle-style categories for the grocery list.
enum GroceryCategory {
  produce('Produce'),
  meatFish('Meat & Fish'),
  dairyEggs('Dairy & Eggs'),
  bakery('Bakery'),
  pantry('Pantry'),
  spices('Spices'),
  other('Other');

  const GroceryCategory(this.label);
  final String label;
}

/// One merged line in the grocery list.
class GroceryItem {
  const GroceryItem({
    required this.normalizedName,
    required this.displayName,
    required this.measure,
    required this.category,
    required this.fromMeals,
    required this.checked,
    this.checkedByName,
  });

  /// Key used for grouping and for the groceryChecks doc.
  final String normalizedName;

  /// Nicely cased name shown to the user (first occurrence).
  final String displayName;

  /// Merged measure, e.g. "350 g" or "1 cup, 2 tbsp" (may be empty).
  final String measure;

  final GroceryCategory category;

  /// Meal names this ingredient came from (for the expandable tile).
  final List<String> fromMeals;

  final bool checked;
  final String? checkedByName;

  GroceryItem copyWith({bool? checked, String? checkedByName}) => GroceryItem(
        normalizedName: normalizedName,
        displayName: displayName,
        measure: measure,
        category: category,
        fromMeals: fromMeals,
        checked: checked ?? this.checked,
        checkedByName: checkedByName ?? this.checkedByName,
      );
}

/// A manually-added grocery item (not from a recipe).
class ManualItem {
  const ManualItem({
    required this.id,
    required this.name,
    required this.measure,
  });

  final String id;
  final String name;
  final String measure;

  factory ManualItem.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? const {};
    return ManualItem(
      id: doc.id,
      name: (data['name'] ?? '') as String,
      measure: (data['measure'] ?? '') as String,
    );
  }
}

/// A check mark on a grocery item, shared across the household in real time.
class GroceryCheck {
  const GroceryCheck({
    required this.normalizedName,
    required this.checked,
    this.checkedByName,
  });

  final String normalizedName;
  final bool checked;
  final String? checkedByName;

  factory GroceryCheck.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? const {};
    return GroceryCheck(
      normalizedName: (data['normalizedName'] ?? '') as String,
      checked: (data['checked'] ?? false) as bool,
      checkedByName: data['checkedByName'] as String?,
    );
  }
}
