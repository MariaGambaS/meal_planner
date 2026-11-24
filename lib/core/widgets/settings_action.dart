import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Settings button shared by every tab's AppBar so settings is always one
/// tap away. It pushes `/settings` (shared axis vertical transition).
class SettingsAction extends StatelessWidget {
  const SettingsAction({super.key});

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: 'Settings',
      icon: const Icon(Icons.settings_outlined),
      onPressed: () => context.push('/settings'),
    );
  }
}
