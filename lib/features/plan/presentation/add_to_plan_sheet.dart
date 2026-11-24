import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/network/failure.dart';
import '../../../core/utils/week.dart';
import '../../household/presentation/household_providers.dart';
import '../../recipes/domain/meal.dart';
import '../domain/plan_entry.dart';
import 'plan_providers.dart';

const _weekdayShort = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

/// Opens the "Add to plan" sheet for [meal].
Future<void> showAddToPlanSheet(BuildContext context, Meal meal) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => _AddToPlanSheet(meal: meal),
  );
}

class _AddToPlanSheet extends ConsumerStatefulWidget {
  const _AddToPlanSheet({required this.meal});

  final Meal meal;

  @override
  ConsumerState<_AddToPlanSheet> createState() => _AddToPlanSheetState();
}

class _AddToPlanSheetState extends ConsumerState<_AddToPlanSheet> {
  final Week _week = Week(DateTime.now());
  DateTime? _selectedDay;
  MealSlot _selectedSlot = MealSlot.dinner;
  bool _saving = false;

  /// Earliest day from today onward whose dinner is still empty.
  void _applyDefault(List<PlanEntry> entries) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    bool dinnerTaken(DateTime d) => entries.any((e) =>
        e.slot == MealSlot.dinner &&
        e.date.year == d.year &&
        e.date.month == d.month &&
        e.date.day == d.day);

    final candidate = _week.days.firstWhere(
      (d) => !d.isBefore(today) && !dinnerTaken(d),
      orElse: () => today,
    );
    _selectedDay = candidate;
  }

  Future<void> _save() async {
    final day = _selectedDay;
    final household = ref.read(currentHouseholdProvider).value;
    if (day == null || household == null) return;

    setState(() => _saving = true);
    final messenger = ScaffoldMessenger.of(context);
    final router = GoRouter.of(context);
    try {
      await ref.read(planRepositoryProvider).addMeal(
            householdId: household.id,
            date: day,
            slot: _selectedSlot,
            meal: widget.meal,
          );
      if (mounted) Navigator.of(context).pop();
      messenger.showSnackBar(
        SnackBar(
          content: Text(
              'Added to ${_weekdayShort[day.weekday - 1]} ${_selectedSlot.label}'),
          action: SnackBarAction(
            label: 'View plan',
            onPressed: () => router.go('/plan'),
          ),
        ),
      );
    } on Failure catch (e) {
      if (mounted) setState(() => _saving = false);
      messenger.showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final entriesAsync = ref.watch(weekEntriesProvider(_week.id));

    // Pick a sensible default day once the week's entries are known.
    entriesAsync.whenData((entries) {
      if (_selectedDay == null) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted && _selectedDay == null) {
            setState(() => _applyDefault(entries));
          }
        });
      }
    });

    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 8,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Add to plan', style: theme.textTheme.titleLarge),
          const SizedBox(height: 4),
          Text(widget.meal.name,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              )),
          const SizedBox(height: 20),

          Text('Day', style: theme.textTheme.titleSmall),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final d in _week.days)
                ChoiceChip(
                  label: Text('${_weekdayShort[d.weekday - 1]} ${d.day}'),
                  selected: _sameDay(_selectedDay, d),
                  onSelected: (_) => setState(() => _selectedDay = d),
                ),
            ],
          ),
          const SizedBox(height: 20),

          Text('Meal', style: theme.textTheme.titleSmall),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              for (final slot in MealSlot.values)
                ChoiceChip(
                  label: Text(slot.label),
                  selected: _selectedSlot == slot,
                  onSelected: (_) => setState(() => _selectedSlot = slot),
                ),
            ],
          ),
          const SizedBox(height: 24),

          FilledButton.icon(
            onPressed: (_saving || _selectedDay == null) ? null : _save,
            icon: _saving
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.event_available),
            label: const Text('Add to plan'),
          ),
        ],
      ),
    );
  }

  bool _sameDay(DateTime? a, DateTime b) =>
      a != null && a.year == b.year && a.month == b.month && a.day == b.day;
}
