import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum ViewMode { list, grid }
enum SortOption { name, date, size, type }
enum ScrollDirection { vertical, horizontal }

class AppSettings {
  final ViewMode defaultView;
  final SortOption defaultSort;
  final bool showHiddenFiles;
  final ScrollDirection pdfScrollDirection;
  final bool pdfNightModeDefault;

  const AppSettings({
    this.defaultView = ViewMode.list,
    this.defaultSort = SortOption.name,
    this.showHiddenFiles = false,
    this.pdfScrollDirection = ScrollDirection.vertical,
    this.pdfNightModeDefault = false,
  });

  AppSettings copyWith({
    ViewMode? defaultView,
    SortOption? defaultSort,
    bool? showHiddenFiles,
    ScrollDirection? pdfScrollDirection,
    bool? pdfNightModeDefault,
  }) {
    return AppSettings(
      defaultView: defaultView ?? this.defaultView,
      defaultSort: defaultSort ?? this.defaultSort,
      showHiddenFiles: showHiddenFiles ?? this.showHiddenFiles,
      pdfScrollDirection: pdfScrollDirection ?? this.pdfScrollDirection,
      pdfNightModeDefault: pdfNightModeDefault ?? this.pdfNightModeDefault,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'defaultView': defaultView.toString().split('.').last,
      'defaultSort': defaultSort.toString().split('.').last,
      'showHiddenFiles': showHiddenFiles,
      'pdfScrollDirection': pdfScrollDirection.toString().split('.').last,
      'pdfNightModeDefault': pdfNightModeDefault,
    };
  }

  factory AppSettings.fromJson(Map<String, dynamic> json) {
    return AppSettings(
      defaultView: ViewMode.values.firstWhere(
        (e) => e.toString().split('.').last == json['defaultView'],
        orElse: () => ViewMode.list,
      ),
      defaultSort: SortOption.values.firstWhere(
        (e) => e.toString().split('.').last == json['defaultSort'],
        orElse: () => SortOption.name,
      ),
      showHiddenFiles: json['showHiddenFiles'] as bool? ?? false,
      pdfScrollDirection: ScrollDirection.values.firstWhere(
        (e) => e.toString().split('.').last == json['pdfScrollDirection'],
        orElse: () => ScrollDirection.vertical,
      ),
      pdfNightModeDefault: json['pdfNightModeDefault'] as bool? ?? false,
    );
  }
}

class SettingsNotifier extends StateNotifier<AppSettings> {
  static const String _prefsKey = 'app_settings';
  late SharedPreferences _prefs;
  bool _initialized = false;

  SettingsNotifier() : super(const AppSettings()) {
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    _prefs = await SharedPreferences.getInstance();
    final jsonString = _prefs.getString(_prefsKey);
    if (jsonString != null) {
      try {
        final json = jsonDecode(jsonString) as Map<String, dynamic>;
        state = AppSettings.fromJson(json);
      } catch (e) {
        state = const AppSettings();
      }
    }
    _initialized = true;
  }

  Future<void> _saveSettings() async {
    if (!_initialized) return;
    final jsonString = jsonEncode(state.toJson());
    await _prefs.setString(_prefsKey, jsonString);
  }

  Future<void> setDefaultView(ViewMode view) async {
    state = state.copyWith(defaultView: view);
    await _saveSettings();
  }

  Future<void> setDefaultSort(SortOption sort) async {
    state = state.copyWith(defaultSort: sort);
    await _saveSettings();
  }

  Future<void> toggleShowHiddenFiles() async {
    state = state.copyWith(showHiddenFiles: !state.showHiddenFiles);
    await _saveSettings();
  }

  Future<void> setPdfScrollDirection(ScrollDirection direction) async {
    state = state.copyWith(pdfScrollDirection: direction);
    await _saveSettings();
  }

  Future<void> togglePdfNightModeDefault() async {
    state = state.copyWith(pdfNightModeDefault: !state.pdfNightModeDefault);
    await _saveSettings();
  }

  String getViewLabel(ViewMode view) {
    switch (view) {
      case ViewMode.list:
        return 'List';
      case ViewMode.grid:
        return 'Grid';
    }
  }

  String getSortLabel(SortOption sort) {
    switch (sort) {
      case SortOption.name:
        return 'Name';
      case SortOption.date:
        return 'Date';
      case SortOption.size:
        return 'Size';
      case SortOption.type:
        return 'Type';
    }
  }

  String getScrollDirectionLabel(ScrollDirection direction) {
    switch (direction) {
      case ScrollDirection.vertical:
        return 'Vertical';
      case ScrollDirection.horizontal:
        return 'Horizontal';
    }
  }
}

final settingsProvider = StateNotifierProvider<SettingsNotifier, AppSettings>((ref) {
  return SettingsNotifier();
});
