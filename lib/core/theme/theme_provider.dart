import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../features/substitution_engine/presentation/providers/engine_providers.dart';

const String _themeStorageKey = 'al_israa_theme_mode_v1';

/// Preloaded at startup in `main.dart` so Dark Mode applies on frame 0 with zero flash.
final initialThemeModeProvider = Provider<ThemeMode>((ref) => ThemeMode.light);

class ThemeModeNotifier extends StateNotifier<ThemeMode> {
  ThemeModeNotifier(this._prefs, super.initial);

  final SharedPreferences _prefs;

  Future<void> toggle() async {
    final next = state == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    await setMode(next);
  }

  Future<void> setMode(ThemeMode mode) async {
    if (state == mode) return;
    state = mode;
    await _prefs.setString(_themeStorageKey, mode.name);
  }

  static ThemeMode readSaved(SharedPreferences prefs) {
    final saved = prefs.getString(_themeStorageKey);
    switch (saved) {
      case 'dark':
        return ThemeMode.dark;
      case 'light':
        return ThemeMode.light;
      case 'system':
        return ThemeMode.system;
      default:
        return ThemeMode.light;
    }
  }
}

final themeModeProvider = StateNotifierProvider<ThemeModeNotifier, ThemeMode>((
  ref,
) {
  final prefs = ref.watch(sharedPreferencesProvider);
  final initial = ref.watch(initialThemeModeProvider);
  return ThemeModeNotifier(prefs, initial);
});
