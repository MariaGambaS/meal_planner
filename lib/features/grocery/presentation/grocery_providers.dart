import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/presentation/auth_providers.dart';
import '../../household/presentation/household_providers.dart';
import '../../plan/presentation/plan_providers.dart';
import '../data/grocery_repository.dart';
import '../domain/grocery_list_builder.dart';
import '../domain/grocery_models.dart';

final groceryRepositoryProvider = Provider<GroceryRepository>(
  (ref) => GroceryRepository(
    ref.read(firebaseAuthProvider),
    ref.read(firestoreProvider),
  ),
);

final manualItemsProvider =
    StreamProvider.family<List<ManualItem>, String>((ref, weekId) {
  final household = ref.watch(currentHouseholdProvider).value;
  if (household == null) return Stream.value(const []);
  return ref
      .read(groceryRepositoryProvider)
      .watchManualItems(household.id, weekId);
});

final groceryChecksProvider =
    StreamProvider.family<Map<String, GroceryCheck>, String>((ref, weekId) {
  final household = ref.watch(currentHouseholdProvider).value;
  if (household == null) return Stream.value(const {});
  return ref.read(groceryRepositoryProvider).watchChecks(household.id, weekId);
});

/// The merged grocery list for a week, combining plan entries, manual items
/// and shared check marks.
final groceryListProvider =
    Provider.family<AsyncValue<List<GroceryItem>>, String>((ref, weekId) {
  final entries = ref.watch(weekEntriesProvider(weekId));
  final manual = ref.watch(manualItemsProvider(weekId));
  final checks = ref.watch(groceryChecksProvider(weekId));

  if (entries.isLoading || manual.isLoading || checks.isLoading) {
    return const AsyncValue.loading();
  }
  final error = entries.error ?? manual.error ?? checks.error;
  if (error != null) {
    return AsyncValue.error(error, StackTrace.current);
  }

  final items = GroceryListBuilder.build(
    entries: entries.value ?? const [],
    manualItems: manual.value ?? const [],
    checksByName: checks.value ?? const {},
  );
  return AsyncValue.data(items);
});
