import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/week.dart';
import '../../auth/presentation/auth_providers.dart';
import '../../household/presentation/household_providers.dart';
import '../data/plan_repository_impl.dart';
import '../domain/plan_entry.dart';
import '../domain/plan_repository.dart';

final planRepositoryProvider = Provider<PlanRepository>(
  (ref) => PlanRepositoryImpl(
    ref.read(firebaseAuthProvider),
    ref.read(firestoreProvider),
  ),
);

/// The week shown in the plan, plus the direction of the last change so the
/// screen can slide content left or right.
class WeekNav {
  const WeekNav(this.week, {this.forward = true});

  final Week week;
  final bool forward;
}

class SelectedWeekNotifier extends Notifier<WeekNav> {
  @override
  WeekNav build() => WeekNav(Week(DateTime.now()));

  void next() => state = WeekNav(state.week.next, forward: true);
  void previous() => state = WeekNav(state.week.previous, forward: false);
  void thisWeek() => state = WeekNav(Week(DateTime.now()));
}

final selectedWeekProvider =
    NotifierProvider<SelectedWeekNotifier, WeekNav>(SelectedWeekNotifier.new);

/// Real-time plan entries for a given week id.
final weekEntriesProvider =
    StreamProvider.family<List<PlanEntry>, String>((ref, weekId) {
  final household = ref.watch(currentHouseholdProvider).value;
  if (household == null) return Stream.value(const <PlanEntry>[]);
  return ref.read(planRepositoryProvider).watchWeek(household.id, weekId);
});
