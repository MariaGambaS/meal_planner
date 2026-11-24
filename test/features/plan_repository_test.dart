import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meal_planner/core/utils/week.dart';
import 'package:meal_planner/features/plan/data/plan_repository_impl.dart';
import 'package:meal_planner/features/plan/domain/plan_entry.dart';
import 'package:meal_planner/features/recipes/domain/ingredient.dart';
import 'package:meal_planner/features/recipes/domain/meal.dart';
import 'package:mocktail/mocktail.dart';

class _MockFirebaseAuth extends Mock implements FirebaseAuth {}

class _MockUser extends Mock implements User {}

Meal _meal(String id, String name) => Meal(
      id: id,
      name: name,
      thumb: 'http://img/$id.jpg',
      category: 'Chicken',
      area: 'Mexican',
      instructions: 'Cook it.',
      ingredients: const [Ingredient(name: 'chicken', measure: '1 kg')],
    );

void main() {
  late FakeFirebaseFirestore firestore;
  late _MockFirebaseAuth auth;
  late _MockUser user;

  setUp(() {
    firestore = FakeFirebaseFirestore();
    auth = _MockFirebaseAuth();
    user = _MockUser();
    when(() => auth.currentUser).thenReturn(user);
    when(() => user.uid).thenReturn('u1');
    when(() => user.displayName).thenReturn('Maria');
  });

  test('addMeal stores the entry with the right week id and author', () async {
    final repo = PlanRepositoryImpl(auth, firestore);
    final date = DateTime(2026, 1, 1); // week 2026-W01

    final id = await repo.addMeal(
      householdId: 'h1',
      date: date,
      slot: MealSlot.dinner,
      meal: _meal('52772', 'Teriyaki'),
    );

    final doc = await firestore
        .collection('households')
        .doc('h1')
        .collection('planEntries')
        .doc(id)
        .get();

    expect(doc.data()!['weekId'], Week(date).id);
    expect(doc.data()!['slot'], 'dinner');
    expect(doc.data()!['mealName'], 'Teriyaki');
    expect(doc.data()!['addedBy'], 'u1');
    expect(doc.data()!['addedByName'], 'Maria');
    expect((doc.data()!['ingredients'] as List).length, 1);
  });

  test('watchWeek returns only entries for the requested week', () async {
    final repo = PlanRepositoryImpl(auth, firestore);
    await repo.addMeal(
      householdId: 'h1',
      date: DateTime(2026, 1, 1), // 2026-W01
      slot: MealSlot.dinner,
      meal: _meal('1', 'In week'),
    );
    await repo.addMeal(
      householdId: 'h1',
      date: DateTime(2026, 1, 15), // different week
      slot: MealSlot.lunch,
      meal: _meal('2', 'Other week'),
    );

    final entries = await repo.watchWeek('h1', '2026-W01').first;
    expect(entries.length, 1);
    expect(entries.single.mealName, 'In week');
  });

  test('removeEntry deletes and restoreEntry re-adds', () async {
    final repo = PlanRepositoryImpl(auth, firestore);
    final id = await repo.addMeal(
      householdId: 'h1',
      date: DateTime(2026, 1, 1),
      slot: MealSlot.dinner,
      meal: _meal('1', 'Tacos'),
    );

    final entries = await repo.watchWeek('h1', '2026-W01').first;
    final entry = entries.single;

    await repo.removeEntry('h1', id);
    expect((await repo.watchWeek('h1', '2026-W01').first), isEmpty);

    await repo.restoreEntry('h1', entry);
    final restored = await repo.watchWeek('h1', '2026-W01').first;
    expect(restored.single.mealName, 'Tacos');
  });
}
