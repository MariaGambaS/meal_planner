import '../../recipes/domain/meal.dart';
import 'plan_entry.dart';

/// Contract for the household's weekly meal plan.
abstract class PlanRepository {
  /// Real-time entries for one week.
  Stream<List<PlanEntry>> watchWeek(String householdId, String weekId);

  /// Adds [meal] to [date] in [slot]. Returns the new entry id.
  Future<String> addMeal({
    required String householdId,
    required DateTime date,
    required MealSlot slot,
    required Meal meal,
  });

  Future<void> removeEntry(String householdId, String entryId);

  /// Re-creates a previously removed entry (for undo). Returns the new id.
  Future<String> restoreEntry(String householdId, PlanEntry entry);
}
