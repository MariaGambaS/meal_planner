import 'package:flutter_test/flutter_test.dart';
import 'package:meal_planner/features/grocery/domain/grocery_list_builder.dart';
import 'package:meal_planner/features/grocery/domain/grocery_models.dart';
import 'package:meal_planner/features/plan/domain/plan_entry.dart';
import 'package:meal_planner/features/recipes/domain/ingredient.dart';

PlanEntry _entry(String meal, List<Ingredient> ingredients) => PlanEntry(
      id: meal,
      weekId: '2026-W01',
      date: DateTime(2026, 1, 1),
      slot: MealSlot.dinner,
      mealId: meal,
      mealName: meal,
      thumb: '',
      ingredients: ingredients,
      addedBy: 'u1',
      addedByName: 'Maria',
    );

GroceryItem _find(List<GroceryItem> items, String normalized) =>
    items.firstWhere((i) => i.normalizedName == normalized);

void main() {
  test('groups singular/plural, sums same-unit measures, tracks meals', () {
    final items = GroceryListBuilder.build(
      entries: [
        _entry('Pasta', const [
          Ingredient(name: 'Tomatoes', measure: '200g'),
          Ingredient(name: 'Chicken', measure: '2'),
          Ingredient(name: 'Salt', measure: '1 tsp'),
        ]),
        _entry('Salad', const [
          Ingredient(name: 'tomato', measure: '100g'),
          Ingredient(name: 'Chicken', measure: '1'),
        ]),
      ],
      manualItems: const [
        ManualItem(id: 'm1', name: 'Olive oil', measure: '500 ml'),
      ],
      checksByName: const {},
    );

    final tomato = _find(items, 'tomato');
    expect(tomato.measure, '300 g'); // 200g + 100g
    expect(tomato.category, GroceryCategory.produce);
    expect(tomato.fromMeals, containsAll(['Pasta', 'Salad']));

    final chicken = _find(items, 'chicken');
    expect(chicken.measure, '3'); // 2 + 1
    expect(chicken.category, GroceryCategory.meatFish);

    final salt = _find(items, 'salt');
    expect(salt.measure, '1 tsp');
    expect(salt.category, GroceryCategory.spices);

    final oil = _find(items, 'olive oil');
    expect(oil.category, GroceryCategory.pantry);
    expect(oil.measure, '500 ml');
  });

  test('keeps mixed units as a comma-separated list', () {
    final items = GroceryListBuilder.build(
      entries: [
        _entry('A', const [Ingredient(name: 'Flour', measure: '1 cup')]),
        _entry('B', const [Ingredient(name: 'flour', measure: '2 tbsp')]),
      ],
      manualItems: const [],
      checksByName: const {},
    );
    expect(_find(items, 'flour').measure, '1 cup, 2 tbsp');
  });

  test('sums fractions into a decimal', () {
    final items = GroceryListBuilder.build(
      entries: [
        _entry('A', const [Ingredient(name: 'Sugar', measure: '1/2 cup')]),
        _entry('B', const [Ingredient(name: 'Sugar', measure: '1/4 cup')]),
      ],
      manualItems: const [],
      checksByName: const {},
    );
    expect(_find(items, 'sugar').measure, '0.75 cup');
  });

  test('applies checked state from the checks map', () {
    final items = GroceryListBuilder.build(
      entries: [
        _entry('A', const [Ingredient(name: 'Milk', measure: '1 l')]),
      ],
      manualItems: const [],
      checksByName: const {
        'milk': GroceryCheck(
          normalizedName: 'milk',
          checked: true,
          checkedByName: 'Luis',
        ),
      },
    );
    final milk = _find(items, 'milk');
    expect(milk.checked, isTrue);
    expect(milk.checkedByName, 'Luis');
    expect(milk.category, GroceryCategory.dairyEggs);
  });

  test('skips empty ingredient names and sorts by category', () {
    final items = GroceryListBuilder.build(
      entries: [
        _entry('A', const [
          Ingredient(name: '   ', measure: '1'),
          Ingredient(name: 'Beef', measure: '500 g'),
          Ingredient(name: 'Onion', measure: '1'),
        ]),
      ],
      manualItems: const [],
      checksByName: const {},
    );
    expect(items.any((i) => i.normalizedName.isEmpty), isFalse);
    // Meat & Fish (index 1) comes before Produce (index 0)? Produce is first.
    expect(items.first.category.index,
        lessThanOrEqualTo(items.last.category.index));
  });
}
