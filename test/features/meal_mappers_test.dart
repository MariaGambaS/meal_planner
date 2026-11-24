import 'package:flutter_test/flutter_test.dart';
import 'package:meal_planner/features/recipes/data/meal_mappers.dart';

void main() {
  group('MealMappers.mealsList', () {
    test('treats null meals as an empty list', () {
      expect(MealMappers.mealsList({'meals': null}), isEmpty);
      expect(MealMappers.mealsList({}), isEmpty);
    });

    test('returns the list when present', () {
      final list = MealMappers.mealsList({
        'meals': [
          {'idMeal': '1'},
          {'idMeal': '2'},
        ],
      });
      expect(list.length, 2);
    });
  });

  group('MealMappers.meal', () {
    test('collects ingredients 1..20 and skips empty/null ones', () {
      final json = <String, dynamic>{
        'idMeal': '52772',
        'strMeal': 'Teriyaki Chicken',
        'strMealThumb': 'http://img/teriyaki.jpg',
        'strCategory': 'Chicken',
        'strArea': 'Japanese',
        'strInstructions': 'Step 1\nStep 2',
        'strYoutube': 'https://youtu.be/abc',
        'strSource': '',
      };
      // 1: valid, 2: valid, 3: empty name (skipped), 4: null (skipped)
      json['strIngredient1'] = 'soy sauce';
      json['strMeasure1'] = '3/4 cup';
      json['strIngredient2'] = 'chicken';
      json['strMeasure2'] = '2 lbs';
      json['strIngredient3'] = '   ';
      json['strMeasure3'] = '1 cup';
      json['strIngredient4'] = null;
      json['strMeasure4'] = null;

      final meal = MealMappers.meal(json);

      expect(meal.id, '52772');
      expect(meal.name, 'Teriyaki Chicken');
      expect(meal.category, 'Chicken');
      expect(meal.area, 'Japanese');
      expect(meal.ingredients.length, 2);
      expect(meal.ingredients.first.name, 'soy sauce');
      expect(meal.ingredients.first.measure, '3/4 cup');
      expect(meal.hasYoutube, isTrue);
      expect(meal.sourceUrl, isNull); // empty string -> null
    });
  });

  group('MealMappers.summary / category', () {
    test('parses a summary', () {
      final s = MealMappers.summary({
        'idMeal': '10',
        'strMeal': 'Tacos',
        'strMealThumb': 'http://img/tacos.jpg',
      });
      expect(s.id, '10');
      expect(s.name, 'Tacos');
      expect(s.thumb, 'http://img/tacos.jpg');
    });

    test('parses a category', () {
      final c = MealMappers.category({
        'strCategory': 'Dessert',
        'strCategoryThumb': 'http://img/dessert.jpg',
        'strCategoryDescription': 'Sweet things',
      });
      expect(c.name, 'Dessert');
      expect(c.description, 'Sweet things');
    });
  });
}
