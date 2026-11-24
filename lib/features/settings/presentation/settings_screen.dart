import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/network/failure.dart';
import '../../../core/theme/theme_provider.dart';
import '../../auth/presentation/auth_providers.dart';
import '../../household/domain/household.dart';
import '../../household/presentation/household_providers.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authNotifierProvider).user;
    final householdAsync = ref.watch(currentHouseholdProvider);
    final uid = user?.uid;

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        children: [
          // ---- Profile ----
          ListTile(
            leading: const CircleAvatar(child: Icon(Icons.person_outline)),
            title: Text(user?.displayName ?? 'Member'),
            subtitle: Text(user?.email ?? ''),
          ),
          const Divider(),

          // ---- Household ----
          householdAsync.when(
            loading: () => const Padding(
              padding: EdgeInsets.all(24),
              child: Center(child: CircularProgressIndicator()),
            ),
            error: (e, _) => Padding(
              padding: const EdgeInsets.all(16),
              child: Text('Could not load your household: $e'),
            ),
            data: (household) {
              if (household == null) {
                return const Padding(
                  padding: EdgeInsets.all(16),
                  child: Text('You are not in a household.'),
                );
              }
              return _HouseholdSection(household: household, uid: uid);
            },
          ),

          const Divider(),

          // ---- Appearance ----
          const _ThemeSelector(),

          const Divider(),
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.red),
            title: const Text('Sign out',
                style: TextStyle(color: Colors.red)),
            onTap: () => ref.read(authRepositoryProvider).signOut(),
          ),
        ],
      ),
    );
  }
}

class _ThemeSelector extends ConsumerWidget {
  const _ThemeSelector();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mode = ref.watch(themeModeProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: Text('APPEARANCE',
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: Theme.of(context).colorScheme.primary,
                    letterSpacing: 1,
                  )),
        ),
        ListTile(
          leading: const Icon(Icons.brightness_6_outlined),
          title: const Text('Theme'),
          subtitle: SegmentedButton<ThemeMode>(
            showSelectedIcon: false,
            segments: const [
              ButtonSegment(value: ThemeMode.system, label: Text('System')),
              ButtonSegment(value: ThemeMode.light, label: Text('Light')),
              ButtonSegment(value: ThemeMode.dark, label: Text('Dark')),
            ],
            selected: {mode},
            onSelectionChanged: (set) =>
                ref.read(themeModeProvider.notifier).set(set.first),
          ),
        ),
      ],
    );
  }
}

class _HouseholdSection extends ConsumerWidget {
  const _HouseholdSection({required this.household, required this.uid});

  final Household household;
  final String? uid;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: Text('HOUSEHOLD',
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.primary,
                letterSpacing: 1,
              )),
        ),
        ListTile(
          leading: const Icon(Icons.home_outlined),
          title: Text(household.name),
          subtitle: Text('${household.memberIds.length} member(s)'),
        ),

        // Invite code with copy + share.
        ListTile(
          leading: const Icon(Icons.vpn_key_outlined),
          title: const Text('Invite code'),
          subtitle: Text(
            household.inviteCode,
            style: theme.textTheme.titleMedium?.copyWith(
              fontFeatures: const [FontFeature.tabularFigures()],
              letterSpacing: 2,
              fontWeight: FontWeight.bold,
            ),
          ),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                tooltip: 'Copy',
                icon: const Icon(Icons.copy),
                onPressed: () => _copyCode(context),
              ),
              IconButton(
                tooltip: 'Share',
                icon: const Icon(Icons.share),
                onPressed: () => _shareCode(),
              ),
            ],
          ),
        ),

        // Members.
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
          child: Text('Members', style: theme.textTheme.titleSmall),
        ),
        ...household.memberList.map(
          (m) => ListTile(
            dense: true,
            leading: CircleAvatar(
              radius: 16,
              child: Text(_initials(m.value)),
            ),
            title: Text(m.value),
            trailing: household.isOwner(m.key)
                ? Chip(
                    label: const Text('Owner'),
                    visualDensity: VisualDensity.compact,
                    backgroundColor: theme.colorScheme.primaryContainer,
                  )
                : (m.key == uid ? const Text('You') : null),
          ),
        ),

        const SizedBox(height: 8),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: OutlinedButton.icon(
            onPressed: () => _confirmLeave(context, ref),
            style: OutlinedButton.styleFrom(foregroundColor: Colors.red),
            icon: const Icon(Icons.exit_to_app),
            label: const Text('Leave household'),
          ),
        ),
      ],
    );
  }

  String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return (parts.first[0] + parts.last[0]).toUpperCase();
  }

  void _copyCode(BuildContext context) {
    Clipboard.setData(ClipboardData(text: household.inviteCode));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Invite code copied')),
    );
  }

  Future<void> _shareCode() async {
    await SharePlus.instance.share(
      ShareParams(
        text: 'Join our MealPlanner household "${household.name}" '
            'with this invite code: ${household.inviteCode}',
      ),
    );
  }

  Future<void> _confirmLeave(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Leave household?'),
        content: const Text(
          'You will stop sharing this meal plan and grocery list. '
          'You can join again later with the invite code.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Leave'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    try {
      await ref.read(householdRepositoryProvider).leaveHousehold();
      // The router redirects to /household automatically.
    } on Failure catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.message)));
      }
    }
  }
}
