import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/failure.dart';
import '../../household/presentation/household_providers.dart';
import 'grocery_providers.dart';

/// Opens the "add manual item" sheet for [weekId].
Future<void> showAddManualItemSheet(BuildContext context, String weekId) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => _AddManualItemSheet(weekId: weekId),
  );
}

class _AddManualItemSheet extends ConsumerStatefulWidget {
  const _AddManualItemSheet({required this.weekId});

  final String weekId;

  @override
  ConsumerState<_AddManualItemSheet> createState() => _SheetState();
}

class _SheetState extends ConsumerState<_AddManualItemSheet> {
  final _nameCtrl = TextEditingController();
  final _measureCtrl = TextEditingController();
  bool _saving = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _measureCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final name = _nameCtrl.text.trim();
    if (name.isEmpty) return;
    final household = ref.read(currentHouseholdProvider).value;
    if (household == null) return;

    setState(() => _saving = true);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref.read(groceryRepositoryProvider).addManualItem(
            household.id,
            widget.weekId,
            name,
            _measureCtrl.text.trim(),
          );
      if (mounted) Navigator.of(context).pop();
    } on Failure catch (e) {
      if (mounted) setState(() => _saving = false);
      messenger.showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 8,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Add an item', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 16),
          TextField(
            controller: _nameCtrl,
            autofocus: true,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(
              labelText: 'Item',
              hintText: 'e.g. Olive oil',
              prefixIcon: Icon(Icons.shopping_basket_outlined),
            ),
            onSubmitted: (_) => _save(),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _measureCtrl,
            decoration: const InputDecoration(
              labelText: 'Amount (optional)',
              hintText: 'e.g. 500 ml',
              prefixIcon: Icon(Icons.straighten),
            ),
            onSubmitted: (_) => _save(),
          ),
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: _saving ? null : _save,
            icon: _saving
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.add),
            label: const Text('Add'),
          ),
        ],
      ),
    );
  }
}
