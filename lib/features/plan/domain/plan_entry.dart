import 'package:cloud_firestore/cloud_firestore.dart';

import '../../recipes/domain/ingredient.dart';

/// The three meal slots of a day, in order.
enum MealSlot {
  breakfast,
  lunch,
  dinner;

  String get label => switch (this) {
        MealSlot.breakfast => 'Breakfast',
        MealSlot.lunch => 'Lunch',
        MealSlot.dinner => 'Dinner',
      };

  static MealSlot fromName(String name) =>
      MealSlot.values.firstWhere((s) => s.name == name,
          orElse: () => MealSlot.dinner);
}

/// One planned meal in a household's weekly plan.
class PlanEntry {
  const PlanEntry({
    required this.id,
    required this.weekId,
    required this.date,
    required this.slot,
    required this.mealId,
    required this.mealName,
    required this.thumb,
    required this.ingredients,
    required this.addedBy,
    required this.addedByName,
  });

  final String id;
  final String weekId;
  final DateTime date;
  final MealSlot slot;
  final String mealId;
  final String mealName;
  final String thumb;
  final List<Ingredient> ingredients;
  final String addedBy;
  final String addedByName;

  factory PlanEntry.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? const {};
    return PlanEntry(
      id: doc.id,
      weekId: (data['weekId'] ?? '') as String,
      date: (data['date'] as Timestamp?)?.toDate() ?? DateTime.now(),
      slot: MealSlot.fromName((data['slot'] ?? 'dinner') as String),
      mealId: (data['mealId'] ?? '') as String,
      mealName: (data['mealName'] ?? '') as String,
      thumb: (data['thumb'] ?? '') as String,
      ingredients: ((data['ingredients'] as List?) ?? const [])
          .map((e) => Ingredient.fromMap(Map<String, dynamic>.from(e as Map)))
          .toList(),
      addedBy: (data['addedBy'] ?? '') as String,
      addedByName: (data['addedByName'] ?? '') as String,
    );
  }

  /// Fields to write back to Firestore (used by add and undo).
  Map<String, dynamic> toData() => {
        'weekId': weekId,
        'date': Timestamp.fromDate(date),
        'slot': slot.name,
        'mealId': mealId,
        'mealName': mealName,
        'thumb': thumb,
        'ingredients': ingredients.map((i) => i.toMap()).toList(),
        'addedBy': addedBy,
        'addedByName': addedByName,
        'createdAt': FieldValue.serverTimestamp(),
      };
}
