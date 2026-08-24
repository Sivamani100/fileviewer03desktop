import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum AppThemeMode { light, dark, system }

class ThemeNotifier extends StateNotifier<ThemeMode> {
  static const String _prefsKey = 'theme_mode';
  late SharedPreferences _prefs;

  ThemeNotifier() : super(ThemeMode.system) {
    _loadTheme();
  }

  Future<void> _loadTheme() async {
    _prefs = await SharedPreferences.getInstance();
    final savedTheme = _prefs.getString(_prefsKey);
    if (savedTheme != null) {
      state = _themeModeFromString(savedTheme);
    }
  }

  Future<void> setThemeMode(AppThemeMode mode) async {
    state = _convertToThemeMode(mode);
    await _prefs.setString(_prefsKey, mode.toString().split('.').last);
  }

  AppThemeMode get currentMode {
    if (state == ThemeMode.light) return AppThemeMode.light;
    if (state == ThemeMode.dark) return AppThemeMode.dark;
    return AppThemeMode.system;
  }

  ThemeMode _convertToThemeMode(AppThemeMode mode) {
    switch (mode) {
      case AppThemeMode.light:
        return ThemeMode.light;
      case AppThemeMode.dark:
        return ThemeMode.dark;
      case AppThemeMode.system:
        return ThemeMode.system;
    }
  }

  ThemeMode _themeModeFromString(String value) {
    switch (value) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      default:
        return ThemeMode.system;
    }
  }
}

final themeProvider = StateNotifierProvider<ThemeNotifier, ThemeMode>((ref) {
  return ThemeNotifier();
});

final currentThemeModeProvider = Provider<AppThemeMode>((ref) {
  return ref.watch(themeProvider.notifier).currentMode;
});
