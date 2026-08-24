import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/bookmark.dart';

class BookmarkService {
  static const String _key = 'bookmarks';

  static Future<List<Bookmark>> getBookmarks() async {
    final prefs = await SharedPreferences.getInstance();
    final String? jsonString = prefs.getString(_key);

    if (jsonString == null || jsonString.isEmpty) {
      return [];
    }

    try {
      final List<dynamic> jsonList = jsonDecode(jsonString);
      return jsonList.map((json) => Bookmark.fromJson(json)).toList();
    } catch (e) {
      return [];
    }
  }

  static Future<List<Bookmark>> getBookmarksForFile(String filePath) async {
    final allBookmarks = await getBookmarks();
    return allBookmarks
        .where((b) => b.filePath == filePath)
        .toList()
      ..sort((a, b) => a.pageNumber.compareTo(b.pageNumber));
  }

  static Future<Bookmark?> getBookmarkForPage(
      String filePath, int pageNumber) async {
    final bookmarks = await getBookmarks();
    try {
      return bookmarks.firstWhere(
        (b) => b.filePath == filePath && b.pageNumber == pageNumber,
      );
    } catch (e) {
      return null;
    }
  }

  static Future<bool> isPageBookmarked(String filePath, int pageNumber) async {
    final bookmark = await getBookmarkForPage(filePath, pageNumber);
    return bookmark != null;
  }

  static Future<void> addBookmark(Bookmark bookmark) async {
    final bookmarks = await getBookmarks();

    // Remove existing bookmark for same file/page if exists
    bookmarks.removeWhere(
      (b) => b.filePath == bookmark.filePath && b.pageNumber == bookmark.pageNumber,
    );

    bookmarks.add(bookmark);
    await _saveBookmarks(bookmarks);
  }

  static Future<void> removeBookmark(String bookmarkId) async {
    final bookmarks = await getBookmarks();
    bookmarks.removeWhere((b) => b.id == bookmarkId);
    await _saveBookmarks(bookmarks);
  }

  static Future<void> removeBookmarkForPage(String filePath, int pageNumber) async {
    final bookmarks = await getBookmarks();
    bookmarks.removeWhere(
      (b) => b.filePath == filePath && b.pageNumber == pageNumber,
    );
    await _saveBookmarks(bookmarks);
  }

  static Future<void> toggleBookmark(String fileName, String filePath, int pageNumber) async {
    final isBookmarked = await isPageBookmarked(filePath, pageNumber);

    if (isBookmarked) {
      await removeBookmarkForPage(filePath, pageNumber);
    } else {
      final bookmark = Bookmark(
        id: '${filePath}_$pageNumber',
        fileName: fileName,
        filePath: filePath,
        pageNumber: pageNumber,
        timestamp: DateTime.now(),
      );
      await addBookmark(bookmark);
    }
  }

  static Future<void> clearBookmarks() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }

  static Future<void> _saveBookmarks(List<Bookmark> bookmarks) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonList = bookmarks.map((b) => b.toJson()).toList();
    await prefs.setString(_key, jsonEncode(jsonList));
  }
}
