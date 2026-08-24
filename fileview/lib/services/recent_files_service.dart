import 'dart:convert';
import 'dart:io';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/recent_file.dart';

class RecentFilesService {
  static const String _key = 'recent_files';
  static const int _maxFiles = 20;

  static Future<List<RecentFile>> getRecentFiles() async {
    final prefs = await SharedPreferences.getInstance();
    final String? jsonString = prefs.getString(_key);

    if (jsonString == null || jsonString.isEmpty) {
      return [];
    }

    try {
      final List<dynamic> jsonList = jsonDecode(jsonString);
      final List<RecentFile> files = jsonList
          .map((json) => RecentFile.fromJson(json))
          .toList();

      // Filter out files that no longer exist
      final validFiles = <RecentFile>[];
      for (final file in files) {
        if (await File(file.filePath).exists()) {
          validFiles.add(file);
        }
      }

      // If some files were removed, save the cleaned list
      if (validFiles.length < files.length) {
        await _saveRecentFiles(validFiles);
      }

      return validFiles;
    } catch (e) {
      return [];
    }
  }

  static Future<void> addRecentFile(RecentFile file) async {
    final files = await getRecentFiles();

    // Remove if already exists (to move to top)
    files.removeWhere((f) => f.filePath == file.filePath);

    // Add to beginning
    files.insert(0, file);

    // Keep only max files
    if (files.length > _maxFiles) {
      files.removeRange(_maxFiles, files.length);
    }

    await _saveRecentFiles(files);
  }

  static Future<void> removeRecentFile(String filePath) async {
    final files = await getRecentFiles();
    files.removeWhere((f) => f.filePath == filePath);
    await _saveRecentFiles(files);
  }

  static Future<void> clearRecentFiles() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }

  static Future<void> _saveRecentFiles(List<RecentFile> files) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonList = files.map((f) => f.toJson()).toList();
    await prefs.setString(_key, jsonEncode(jsonList));
  }
}
