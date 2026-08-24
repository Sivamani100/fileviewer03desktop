import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/bookmark.dart';

class BookmarksNotifier extends StateNotifier<List<Bookmark>> {
  static const String _prefsKey = 'pdf_bookmarks';
  late SharedPreferences _prefs;
  bool _initialized = false;

  BookmarksNotifier() : super([]) {
    _loadBookmarks();
  }

  Future<void> _loadBookmarks() async {
    _prefs = await SharedPreferences.getInstance();
    final jsonString = _prefs.getString(_prefsKey);
    if (jsonString != null) {
      try {
        final List<dynamic> jsonList = jsonDecode(jsonString);
        final bookmarks = jsonList
            .map((json) => Bookmark.fromJson(json as Map<String, dynamic>))
            .toList();
        state = bookmarks;
      } catch (e) {
        state = [];
      }
    }
    _initialized = true;
  }

  Future<void> _saveBookmarks() async {
    if (!_initialized) return;
    final jsonList = state.map((bookmark) => bookmark.toJson()).toList();
    final jsonString = jsonEncode(jsonList);
    await _prefs.setString(_prefsKey, jsonString);
  }

  void addBookmark(String filePath, String fileName, int pageNumber) {
    // Check if bookmark already exists
    final exists = state.any((b) => b.filePath == filePath && b.pageNumber == pageNumber);
    if (exists) return;

    final now = DateTime.now().millisecondsSinceEpoch;
    final newBookmark = Bookmark(
      filePath: filePath,
      fileName: fileName,
      pageNumber: pageNumber,
      createdAt: now,
    );

    state = [newBookmark, ...state];
    _saveBookmarks();
  }

  void removeBookmark(String filePath, int pageNumber) {
    state = state.where((b) => !(b.filePath == filePath && b.pageNumber == pageNumber)).toList();
    _saveBookmarks();
  }

  void removeBookmarkById(String uniqueKey) {
    state = state.where((b) => b.uniqueKey != uniqueKey).toList();
    _saveBookmarks();
  }

  void removeAllBookmarksForFile(String filePath) {
    state = state.where((b) => b.filePath != filePath).toList();
    _saveBookmarks();
  }

  bool isBookmarked(String filePath, int pageNumber) {
    return state.any((b) => b.filePath == filePath && b.pageNumber == pageNumber);
  }

  List<Bookmark> getBookmarksForFile(String filePath) {
    return state.where((b) => b.filePath == filePath).toList()
      ..sort((a, b) => a.pageNumber.compareTo(b.pageNumber));
  }

  void clearAllBookmarks() {
    state = [];
    _saveBookmarks();
  }
}

final bookmarksProvider = StateNotifierProvider<BookmarksNotifier, List<Bookmark>>((ref) {
  return BookmarksNotifier();
});

final fileBookmarksProvider = Provider.family<List<Bookmark>, String>((ref, filePath) {
  return ref.watch(bookmarksProvider.notifier).getBookmarksForFile(filePath);
});
