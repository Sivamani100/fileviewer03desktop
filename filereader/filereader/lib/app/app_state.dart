import 'package:flutter/material.dart';

import '../data/recent_pdfs_store.dart';

class AppState extends ChangeNotifier {
  final RecentPdfsStore store;
  ThemeMode _themeMode;

  AppState({required this.store, required ThemeMode themeMode})
      : _themeMode = themeMode;

  ThemeMode get themeMode => _themeMode;

  Future<void> setThemeMode(ThemeMode mode) async {
    if (_themeMode == mode) return;
    _themeMode = mode;
    await store.setThemeMode(mode);
    notifyListeners();
  }

  Future<void> toggleTheme() async {
    await setThemeMode(_themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark);
  }
}

class AppStateScope extends InheritedNotifier<AppState> {
  const AppStateScope({super.key, required super.notifier, required super.child});

  static AppState of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppStateScope>();
    final state = scope?.notifier;
    if (state == null) {
      throw StateError('AppStateScope not found in widget tree.');
    }
    return state;
  }
}

