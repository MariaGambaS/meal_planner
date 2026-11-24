import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/failure.dart';
import '../../../core/widgets/brand_logo.dart';
import '../../auth/presentation/auth_providers.dart';
import 'household_providers.dart';

/// Create a household or join one with an invite code. After either succeeds,
/// the user's `householdId` is set and the router redirects to `/plan`.
class HouseholdScreen extends ConsumerStatefulWidget {
  const HouseholdScreen({super.key});

  @override
  ConsumerState<HouseholdScreen> createState() => _HouseholdScreenState();
}

class _HouseholdScreenState extends ConsumerState<HouseholdScreen> {
  final _nameCtrl = TextEditingController();
  final _codeCtrl = TextEditingController();
  bool _loading = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _codeCtrl.dispose();
    super.dispose();
  }

  Future<void> _run(Future<void> Function() action) async {
    setState(() => _loading = true);
    try {
      await action();
      // Success: the router redirects to /plan automatically.
    } on Failure catch (e) {
      if (mounted) _showError(e.message);
    } catch (_) {
      if (mounted) _showError('Something went wrong. Please try again.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _create() async {
    final name = _nameCtrl.text.trim();
    if (name.isEmpty) {
      _showError('Please enter a household name.');
      return;
    }
    FocusScope.of(context).unfocus();
    await _run(() => ref.read(householdRepositoryProvider).createHousehold(name));
  }

  Future<void> _join() async {
    final code = _codeCtrl.text.trim();
    if (code.length != 6) {
      _showError('Enter the 6-character invite code.');
      return;
    }
    FocusScope.of(context).unfocus();
    await _run(() => ref.read(householdRepositoryProvider).joinHousehold(code));
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authNotifierProvider).user;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Your household'),
        actions: [
          IconButton(
            tooltip: 'Sign out',
            icon: const Icon(Icons.logout),
            onPressed:
                _loading ? null : () => ref.read(authRepositoryProvider).signOut(),
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const BrandLogo(size: 64, showWordmark: false),
                  const SizedBox(height: 16),
                  Text(
                    'Hi ${user?.displayName ?? 'there'}! 👋',
                    style: Theme.of(context).textTheme.headlineSmall,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Start a new household or join your family with a code.',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 28),
                  _CreateCard(
                    controller: _nameCtrl,
                    loading: _loading,
                    onCreate: _create,
                  ),
                  const SizedBox(height: 16),
                  _JoinCard(
                    controller: _codeCtrl,
                    loading: _loading,
                    onJoin: _join,
                  ),
                ],
              )
                  .animate()
                  .fadeIn(duration: 300.ms)
                  .slideY(begin: 0.06, curve: Curves.easeOutCubic),
            ),
          ),
        ),
      ),
    );
  }
}

class _CreateCard extends StatelessWidget {
  const _CreateCard({
    required this.controller,
    required this.loading,
    required this.onCreate,
  });

  final TextEditingController controller;
  final bool loading;
  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const Icon(Icons.add_home_outlined),
                const SizedBox(width: 8),
                Text('Create a household',
                    style: Theme.of(context).textTheme.titleMedium),
              ],
            ),
            const SizedBox(height: 16),
            TextField(
              controller: controller,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Household name',
                hintText: 'e.g. The Gamba House',
                prefixIcon: Icon(Icons.home_outlined),
              ),
              onSubmitted: (_) => loading ? null : onCreate(),
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: loading ? null : onCreate,
              icon: const Icon(Icons.check),
              label: const Text('Create'),
            ),
          ],
        ),
      ),
    );
  }
}

class _JoinCard extends StatelessWidget {
  const _JoinCard({
    required this.controller,
    required this.loading,
    required this.onJoin,
  });

  final TextEditingController controller;
  final bool loading;
  final VoidCallback onJoin;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const Icon(Icons.group_add_outlined),
                const SizedBox(width: 8),
                Text('Join a household',
                    style: Theme.of(context).textTheme.titleMedium),
              ],
            ),
            const SizedBox(height: 16),
            TextField(
              controller: controller,
              textCapitalization: TextCapitalization.characters,
              maxLength: 6,
              inputFormatters: [
                UpperCaseTextFormatter(),
                FilteringTextInputFormatter.allow(RegExp('[A-Z0-9]')),
              ],
              decoration: const InputDecoration(
                labelText: 'Invite code',
                hintText: 'ABC123',
                prefixIcon: Icon(Icons.vpn_key_outlined),
                counterText: '',
              ),
              onSubmitted: (_) => loading ? null : onJoin(),
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: loading ? null : onJoin,
              icon: const Icon(Icons.login),
              label: const Text('Join'),
            ),
          ],
        ),
      ),
    );
  }
}

/// Forces typed text to uppercase so invite codes always match.
class UpperCaseTextFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    return newValue.copyWith(text: newValue.text.toUpperCase());
  }
}
