import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/network/failure.dart';
import '../../../core/widgets/empty_view.dart';
import '../../../core/widgets/error_view.dart';
import '../../../core/widgets/settings_action.dart';
import '../../household/presentation/household_providers.dart';
import '../../plan/presentation/plan_providers.dart';
import '../domain/grocery_models.dart';
import 'add_manual_item_sheet.dart';
import 'grocery_providers.dart';

const _monthNames = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];
String _fmtDay(DateTime d) => '${_monthNames[d.month - 1]} ${d.day}';

class GroceryScreen extends ConsumerWidget {
  const GroceryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final nav = ref.watch(selectedWeekProvider);
    final week = nav.week;
    final weekLabel = '${_fmtDay(week.days.first)} – ${_fmtDay(week.days.last)}';
    final listAsync = ref.watch(groceryListProvider(week.id));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Grocery List'),
        actions: [
          IconButton(
            tooltip: 'Share',
            icon: const Icon(Icons.share),
            onPressed: () {
              final items = listAsync.value;
              if (items == null || items.isEmpty) return;
              SharePlus.instance.share(
                ShareParams(text: _buildShareText(weekLabel, items)),
              );
            },
          ),
          const SettingsAction(),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showAddManualItemSheet(context, week.id),
        icon: const Icon(Icons.add),
        label: const Text('Add item'),
      ),
      body: Column(
        children: [
          _WeekBar(label: weekLabel),
          listAsync.when(
            loading: () => const SizedBox.shrink(),
            error: (_, _) => const SizedBox.shrink(),
            data: (items) => _ProgressBar(items: items),
          ),
          const Divider(height: 1),
          Expanded(
            child: listAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => ErrorView(
                message:
                    e is Failure ? e.message : 'Could not load your list.',
                onRetry: () => ref.invalidate(groceryListProvider(week.id)),
              ),
              data: (items) {
                if (items.isEmpty) {
                  return const EmptyView(
                    icon: Icons.shopping_cart_outlined,
                    message: 'Your list is empty',
                    subtitle: 'Plan some meals or add an item below.',
                  );
                }
                return _GroceryList(weekId: week.id, items: items);
              },
            ),
          ),
        ],
      ),
    );
  }

  String _buildShareText(String weekLabel, List<GroceryItem> items) {
    final buf = StringBuffer('🛒 MealPlanner — Grocery List ($weekLabel)\n');
    for (final cat in GroceryCategory.values) {
      final catItems = items.where((i) => i.category == cat).toList();
      if (catItems.isEmpty) continue;
      buf.writeln('\n${cat.label.toUpperCase()}');
      for (final i in catItems) {
        final mark = i.checked ? '✅' : '•';
        final measure = i.measure.isEmpty ? '' : ' (${i.measure})';
        buf.writeln('$mark ${i.displayName}$measure');
      }
    }
    return buf.toString();
  }
}

class _WeekBar extends ConsumerWidget {
  const _WeekBar({required this.label});

  final String label;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(selectedWeekProvider.notifier);
    return Row(
      children: [
        IconButton(
          icon: const Icon(Icons.chevron_left),
          onPressed: notifier.previous,
        ),
        Expanded(
          child: Text(label,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium),
        ),
        IconButton(
          icon: const Icon(Icons.chevron_right),
          onPressed: notifier.next,
        ),
      ],
    );
  }
}

class _ProgressBar extends StatelessWidget {
  const _ProgressBar({required this.items});

  final List<GroceryItem> items;

  @override
  Widget build(BuildContext context) {
    final total = items.length;
    final checked = items.where((i) => i.checked).length;
    final value = total == 0 ? 0.0 : checked / total;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('$checked of $total in the cart',
              style: Theme.of(context).textTheme.labelMedium),
          const SizedBox(height: 6),
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: value),
            duration: const Duration(milliseconds: 400),
            curve: Curves.easeOutCubic,
            builder: (context, v, _) => ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(value: v, minHeight: 8),
            ),
          ),
        ],
      ),
    );
  }
}

class _GroceryList extends ConsumerWidget {
  const _GroceryList({required this.weekId, required this.items});

  final String weekId;
  final List<GroceryItem> items;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final widgets = <Widget>[];

    for (final category in GroceryCategory.values) {
      final catItems = items.where((i) => i.category == category).toList()
        // Unchecked first, then checked, each alphabetical (slide-to-bottom feel).
        ..sort((a, b) {
          if (a.checked != b.checked) return a.checked ? 1 : -1;
          return a.displayName.compareTo(b.displayName);
        });
      if (catItems.isEmpty) continue;

      widgets.add(_CategoryHeader(label: category.label));
      for (final item in catItems) {
        widgets.add(_GroceryTile(weekId: weekId, item: item));
      }
    }

    return ListView(
      padding: const EdgeInsets.only(bottom: 88),
      children: widgets,
    );
  }
}

class _CategoryHeader extends StatelessWidget {
  const _CategoryHeader({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
      child: Text(
        label.toUpperCase(),
        style: theme.textTheme.labelSmall?.copyWith(
          color: theme.colorScheme.primary,
          letterSpacing: 1.2,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

class _GroceryTile extends ConsumerWidget {
  const _GroceryTile({required this.weekId, required this.item});

  final String weekId;
  final GroceryItem item;

  Future<void> _toggle(WidgetRef ref) async {
    final household = ref.read(currentHouseholdProvider).value;
    if (household == null) return;
    await ref.read(groceryRepositoryProvider).setCheck(
          hid: household.id,
          weekId: weekId,
          normalizedName: item.normalizedName,
          checked: !item.checked,
        );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);

    return ExpansionTile(
      tilePadding: const EdgeInsets.symmetric(horizontal: 12),
      leading: Checkbox(
        value: item.checked,
        onChanged: (_) => _toggle(ref),
      ),
      title: AnimatedDefaultTextStyle(
        duration: const Duration(milliseconds: 250),
        style: theme.textTheme.bodyLarge!.copyWith(
          decoration: item.checked ? TextDecoration.lineThrough : null,
          color: item.checked ? theme.colorScheme.onSurfaceVariant : null,
        ),
        child: Text(item.displayName),
      ),
      subtitle: item.checked && item.checkedByName != null
          ? Text('✓ by ${item.checkedByName}',
              style: theme.textTheme.labelSmall)
          : null,
      trailing: item.measure.isEmpty
          ? const SizedBox(width: 0)
          : Text(item.measure,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              )),
      childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: Text(
            'From: ${item.fromMeals.join(', ')}',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      ],
    );
  }
}
