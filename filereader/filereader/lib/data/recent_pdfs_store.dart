import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'recent_pdf.dart';
import '../utils/iterable_ext.dart';

class RecentPdfsStore {
  static const _recentKey = 'recent_pdfs_v1';
  static const _themeKey = 'theme_mode_v1';
  static const _maxItems = 50;

  SharedPreferences? _prefs;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    await _purgeMissingFiles();
  }

  ThemeMode getThemeMode() {
    final raw = _prefs?.getString(_themeKey);
    return switch (raw) {
      'dark' => ThemeMode.dark,
      'light' => ThemeMode.light,
      _ => ThemeMode.system,
    };
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    final value = switch (mode) {
      ThemeMode.dark => 'dark',
      ThemeMode.light => 'light',
      ThemeMode.system => 'system',
    };
    await _prefs?.setString(_themeKey, value);
  }

  List<RecentPdf> getRecents() => _load().where((e) => !e.isFavorite).toList();

  List<RecentPdf> getFavorites() =>
      _load().where((e) => e.isFavorite).toList();

  List<RecentPdf> getAllSorted() {
    final items = _load();
    items.sort((a, b) => b.lastOpenedAtMillis.compareTo(a.lastOpenedAtMillis));
    return items;
  }

  Future<RecentPdf> upsert(RecentPdf pdf) async {
    final items = _load();
    final idx = items.indexWhere((e) => e.id == pdf.id);
    if (idx >= 0) {
      items[idx] = pdf;
    } else {
      items.add(pdf);
    }

    items.sort((a, b) => b.lastOpenedAtMillis.compareTo(a.lastOpenedAtMillis));
    if (items.length > _maxItems) {
      items.removeRange(_maxItems, items.length);
    }

    await _save(items);
    return pdf;
  }

  Future<void> removeById(String id) async {
    final items = _load()..removeWhere((e) => e.id == id);
    await _save(items);
  }

  Future<void> toggleFavorite(String id) async {
    final items = _load();
    final idx = items.indexWhere((e) => e.id == id);
    if (idx < 0) return;
    items[idx] = items[idx].copyWith(isFavorite: !items[idx].isFavorite);
    await _save(items);
  }

  Future<void> clearAll() async {
    await _prefs?.remove(_recentKey);
  }

  Future<void> deleteFileAndRemove(String id) async {
    final items = _load();
    final pdf = items.where((e) => e.id == id).cast<RecentPdf?>().firstOrNull;
    if (pdf == null) return;
    final file = File(pdf.path);
    if (await file.exists()) {
      await file.delete();
    }
    items.removeWhere((e) => e.id == id);
    await _save(items);
  }

  List<RecentPdf> _load() {
    final list = _prefs?.getStringList(_recentKey) ?? const [];
    final items = <RecentPdf>[];
    for (final json in list) {
      try {
        items.add(RecentPdf.fromJson(json));
      } catch (_) {}
    }
    return items;
  }

  Future<void> _save(List<RecentPdf> items) async {
    await _prefs?.setStringList(_recentKey, items.map((e) => e.toJson()).toList());
  }

  Future<void> _purgeMissingFiles() async {
    final items = _load();
    final kept = <RecentPdf>[];
    for (final item in items) {
      if (await File(item.path).exists()) {
        kept.add(item);
      }
    }
    if (kept.length != items.length) {
      await _save(kept);
    }
  }
}
