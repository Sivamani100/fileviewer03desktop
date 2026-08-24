import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/constants/file_types.dart';
import '../models/file_item.dart';
import '../models/recent_file.dart';

class RecentsNotifier extends StateNotifier<List<RecentFile>> {
  static const String _prefsKey = 'recent_files';
  static const int _maxRecents = 50;
  late SharedPreferences _prefs;
  bool _initialized = false;

  RecentsNotifier() : super([]) {
    _loadRecents();
  }

  Future<void> _loadRecents() async {
    _prefs = await SharedPreferences.getInstance();
    final jsonString = _prefs.getString(_prefsKey);
    if (jsonString != null) {
      try {
        final List<dynamic> jsonList = jsonDecode(jsonString);
        final recents = jsonList
            .map((json) => RecentFile.fromJson(json as Map<String, dynamic>))
            .toList();
        state = recents;
      } catch (e) {
        state = [];
      }
    }
    _initialized = true;
  }

  Future<void> _saveRecents() async {
    if (!_initialized) return;
    final jsonList = state.map((recent) => recent.toJson()).toList();
    final jsonString = jsonEncode(jsonList);
    await _prefs.setString(_prefsKey, jsonString);
  }

  void addRecent(FileItem fileItem) {
    final now = DateTime.now().millisecondsSinceEpoch;
    
    // Remove existing entry if present (to move it to top)
    final existingIndex = state.indexWhere((recent) => recent.path == fileItem.path);
    
    final newRecent = RecentFile(
      path: fileItem.path,
      name: fileItem.name,
      type: fileItem.type,
      openedAt: now,
      size: fileItem.size,
    );

    if (existingIndex != -1) {
      // Remove existing and add new at top
      final newState = List<RecentFile>.from(state);
      newState.removeAt(existingIndex);
      newState.insert(0, newRecent);
      state = newState;
    } else {
      // Add new at top
      state = [newRecent, ...state];
    }

    // Keep only max recents
    if (state.length > _maxRecents) {
      state = state.sublist(0, _maxRecents);
    }

    _saveRecents();
  }

  void removeRecent(String path) {
    state = state.where((recent) => recent.path != path).toList();
    _saveRecents();
  }

  void clearAll() {
    state = [];
    _saveRecents();
  }

  bool isRecent(String path) {
    return state.any((recent) => recent.path == path);
  }

  List<RecentFile> getRecentsByDate() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final weekAgo = today.subtract(const Duration(days: 7));

    return state.where((recent) {
      final openedDate = recent.openedDateTime;
      return openedDate.isAfter(weekAgo);
    }).toList();
  }

  Map<String, List<RecentFile>> getRecentsGroupedByDate() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final weekAgo = today.subtract(const Duration(days: 7));

    final Map<String, List<RecentFile>> grouped = {
      'Today': [],
      'Yesterday': [],
      'This Week': [],
      'Earlier': [],
    };

    for (final recent in state) {
      final openedDate = recent.openedDateTime;
      final openedDay = DateTime(openedDate.year, openedDate.month, openedDate.day);

      if (openedDay == today) {
        grouped['Today']!.add(recent);
      } else if (openedDay == yesterday) {
        grouped['Yesterday']!.add(recent);
      } else if (openedDay.isAfter(weekAgo)) {
        grouped['This Week']!.add(recent);
      } else {
        grouped['Earlier']!.add(recent);
      }
    }

    // Remove empty groups
    grouped.removeWhere((key, value) => value.isEmpty);

    return grouped;
  }
}

final recentsProvider = StateNotifierProvider<RecentsNotifier, List<RecentFile>>((ref) {
  return RecentsNotifier();
});

final recentFilesGroupedProvider = Provider<Map<String, List<RecentFile>>>((ref) {
  return ref.watch(recentsProvider.notifier).getRecentsGroupedByDate();
});
