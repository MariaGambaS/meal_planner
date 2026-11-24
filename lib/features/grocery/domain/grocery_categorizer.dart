import 'grocery_models.dart';

/// Assigns a [GroceryCategory] from a small local keyword map, so the grocery
/// list is grouped by aisle without any network calls.
///
/// Categories are checked in priority order and the first keyword found as a
/// word inside the (normalized) name wins.
class GroceryCategorizer {
  const GroceryCategorizer._();

  static const Map<GroceryCategory, List<String>> _keywords = {
    GroceryCategory.meatFish: [
      'chicken', 'beef', 'pork', 'lamb', 'bacon', 'sausage', 'fish',
      'salmon', 'tuna', 'shrimp', 'prawn', 'turkey', 'steak', 'ham',
      'cod', 'mince', 'meat', 'duck', 'anchovy', 'crab',
    ],
    GroceryCategory.dairyEggs: [
      'milk', 'cheese', 'butter', 'cream', 'yogurt', 'yoghurt', 'egg',
      'parmesan', 'mozzarella', 'cheddar', 'feta', 'ricotta',
    ],
    GroceryCategory.produce: [
      'tomato', 'onion', 'garlic', 'potato', 'carrot', 'lettuce', 'apple',
      'banana', 'lemon', 'lime', 'spinach', 'broccoli', 'mushroom',
      'cucumber', 'celery', 'ginger', 'basil', 'cilantro', 'coriander',
      'parsley', 'avocado', 'corn', 'pea', 'bean', 'pepper', 'chilli',
      'chili', 'cabbage', 'zucchini', 'courgette', 'orange', 'berry',
      'lime', 'scallion', 'leek', 'kale', 'herb', 'lettuce',
    ],
    GroceryCategory.bakery: [
      'bread', 'tortilla', 'bun', 'baguette', 'roll', 'pastry', 'croissant',
      'pita', 'naan',
    ],
    GroceryCategory.spices: [
      'salt', 'cumin', 'paprika', 'cinnamon', 'oregano', 'thyme', 'curry',
      'nutmeg', 'turmeric', 'cardamom', 'clove', 'bay', 'saffron', 'vanilla',
      'rosemary', 'sage', 'spice', 'seasoning',
    ],
    GroceryCategory.pantry: [
      'flour', 'sugar', 'rice', 'pasta', 'oil', 'vinegar', 'sauce', 'stock',
      'broth', 'lentil', 'honey', 'noodle', 'oat', 'cornflour', 'baking',
      'tin', 'can', 'syrup', 'mustard', 'ketchup', 'mayonnaise', 'yeast',
      'wine', 'water', 'juice', 'coconut', 'nut', 'seed', 'chocolate',
      'paste', 'powder',
    ],
  };

  static GroceryCategory categoryFor(String normalizedName) {
    final words = normalizedName.split(' ');
    for (final entry in _keywords.entries) {
      for (final keyword in entry.value) {
        // Match a keyword as a whole word or as a substring of a word.
        if (words.any((w) => w == keyword || w.contains(keyword))) {
          return entry.key;
        }
      }
    }
    return GroceryCategory.other;
  }
}
