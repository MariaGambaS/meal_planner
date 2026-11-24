import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';

/// Holds the chosen [ThemeMode] and persists it in Hive so the choice survives
/// restarts.
class ThemeModeNotifier extends Notifier<ThemeMode> {
  static const boxName = 'settings';
  static const _key = 'themeMode';

  @override
  ThemeMode build() {
    final stored = Hive.box<String>(boxName).get(_key);
    return switch (stored) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
  }

  void set(ThemeMode mode) {
    state = mode;
    Hive.box<String>(boxName).put(_key, mode.name);
  }
}

final themeModeProvider =
    NotifierProvider<ThemeModeNotifier, ThemeMode>(ThemeModeNotifier.new);
