import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/network/failure.dart';
import '../../../core/utils/week.dart';
import '../../../core/widgets/error_view.dart';
import '../../../core/widgets/settings_action.dart';
import '../../household/presentation/household_providers.dart';
import '../domain/plan_entry.dart';
import 'plan_providers.dart';

const _weekdayNames = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
const _monthNames = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];

String _fmtDay(DateTime d) => '${_monthNames[d.month - 1]} ${d.day}';

class PlanScreen extends ConsumerWidget {
  const PlanScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final nav = ref.watch(selectedWeekProvider);
    final week = nav.week;
    final noAnim = MediaQuery.of(context).disableAnimations;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Weekly Plan'),
        actions: const [SettingsAction()],
      ),
      body: Column(
        children: [
          _WeekSelector(week: week),
          const Divider(height: 1),
          Expanded(
            child: AnimatedSwitcher(
              duration:
                  noAnim ? Duration.zero : const Duration(milliseconds: 300),
              transitionBuilder: (child, animation) {
                if (noAnim) return child;
                final dx = nav.forward ? 1.0 : -1.0;
                return SlideTransition(
                  position: Tween<Offset>(
                    begin: Offset(dx, 0),
                    end: Offset.zero,
                  ).animate(CurvedAnimation(
                      parent: animation, curve: Curves.easeOutCubic)),
                  child: FadeTransition(opacity: animation, child: child),
                );
              },
              child: _WeekContent(key: ValueKey(week.id), week: week),
            ),
          ),
        ],
      ),
    );
  }
}

class _WeekSelector extends ConsumerWidget {
  const _WeekSelector({required this.week});

  final Week week;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(selectedWeekProvider.notifier);
    final days = week.days;
    final label = '${_fmtDay(days.first)} – ${_fmtDay(days.last)}';
    final isThisWeek = week == Week(DateTime.now());

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.chevron_left),
            onPressed: notifier.previous,
          ),
          Expanded(
            child: Column(
              children: [
                Text(label,
                    style: Theme.of(context).textTheme.titleMedium,
                    textAlign: TextAlign.center),
                GestureDetector(
                  onTap: isThisWeek ? null : notifier.thisWeek,
                  child: Text(
                    isThisWeek ? 'This week' : 'Tap to go to this week',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: Theme.of(context).colorScheme.primary,
                        ),
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.chevron_right),
            onPressed: notifier.next,
          ),
        ],
      ),
    );
  }
}

class _WeekContent extends ConsumerWidget {
  const _WeekContent({required this.week, super.key});

  final Week week;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final entriesAsync = ref.watch(weekEntriesProvider(week.id));

    return entriesAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => ErrorView(
        message: e is Failure ? e.message : 'Could not load your plan.',
        onRetry: () => ref.invalidate(weekEntriesProvider(week.id)),
      ),
      data: (entries) {
        // Group entries by day (yyyy-mm-dd) and slot.
        final byDaySlot = <String, Map<MealSlot, PlanEntry>>{};
        for (final e in entries) {
          final key = _dayKey(e.date);
          byDaySlot.putIfAbsent(key, () => {})[e.slot] = e;
        }

        return ListView(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 24),
          children: [
            for (final day in week.days)
              _DayCard(
                day: day,
                slots: byDaySlot[_dayKey(day)] ?? const {},
              ),
          ],
        );
      },
    );
  }

  String _dayKey(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
}

class _DayCard extends StatelessWidget {
  const _DayCard({required this.day, required this.slots});

  final DateTime day;
  final Map<MealSlot, PlanEntry> slots;

  bool get _isToday {
    final now = DateTime.now();
    return day.year == now.year && day.month == now.month && day.day == now.day;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      color: _isToday ? theme.colorScheme.primaryContainer : null,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  '${_weekdayNames[day.weekday - 1]} ${day.day}',
                  style: theme.textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
                if (_isToday) ...[
                  const SizedBox(width: 8),
                  const Chip(
                    label: Text('Today'),
                    visualDensity: VisualDensity.compact,
                    padding: EdgeInsets.zero,
                  ),
                ],
              ],
            ),
            const SizedBox(height: 4),
            for (final slot in MealSlot.values)
              _SlotRow(day: day, slot: slot, entry: slots[slot]),
          ],
        ),
      ),
    );
  }
}

class _SlotRow extends ConsumerWidget {
  const _SlotRow({required this.day, required this.slot, required this.entry});

  final DateTime day;
  final MealSlot slot;
  final PlanEntry? entry;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);

    if (entry == null) {
      return ListTile(
        contentPadding: EdgeInsets.zero,
        dense: true,
        leading: const Icon(Icons.add, size: 20),
        title: Text('Add ${slot.label.toLowerCase()}',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            )),
        onTap: () => context.go('/explore'),
      );
    }

    final e = entry!;
    return Dismissible(
      key: ValueKey(e.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 16),
        decoration: BoxDecoration(
          color: theme.colorScheme.errorContainer,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(Icons.delete, color: theme.colorScheme.onErrorContainer),
      ),
      onDismissed: (_) => _remove(context, ref, e),
      child: ListTile(
        contentPadding: EdgeInsets.zero,
        dense: true,
        leading: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: CachedNetworkImage(
            imageUrl: e.thumb,
            width: 44,
            height: 44,
            fit: BoxFit.cover,
            errorWidget: (_, _, _) => const Icon(Icons.restaurant),
          ),
        ),
        title: Text(e.mealName, maxLines: 1, overflow: TextOverflow.ellipsis),
        subtitle: Text('${slot.label} · by ${e.addedByName}'),
        onTap: () => context.push('/explore/recipe/${e.mealId}'),
      ),
    );
  }

  Future<void> _remove(BuildContext context, WidgetRef ref, PlanEntry e) async {
    final household = ref.read(currentHouseholdProvider).value;
    if (household == null) return;
    final repo = ref.read(planRepositoryProvider);
    final messenger = ScaffoldMessenger.of(context);

    try {
      await repo.removeEntry(household.id, e.id);
      messenger.showSnackBar(
        SnackBar(
          content: Text('${e.mealName} removed'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () => repo.restoreEntry(household.id, e),
          ),
        ),
      );
    } on Failure catch (f) {
      messenger.showSnackBar(SnackBar(content: Text(f.message)));
    }
  }
}
