import 'dart:io' show Directory, File;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:shared_preferences/shared_preferences.dart';

class LocalCacheService {
  LocalCacheService._();
  static final LocalCacheService instance = LocalCacheService._();

  static const String _webPrefix = 'myteam_file_cache_';
  static const String _cacheDirName = 'myteam_json_cache';

  final Map<String, String> _memoryCache = {};

  String _sanitizeKey(String key) =>
      key.replaceAll(RegExp(r'[^a-zA-Z0-9_\-]'), '_');

  Future<Directory?> _getCacheDir() async {
    if (kIsWeb) return null;
    try {
      final dir = Directory('${Directory.systemTemp.path}/$_cacheDirName');
      if (!await dir.exists()) {
        await dir.create(recursive: true);
      }
      return dir;
    } catch (_) {
      return null;
    }
  }

  Future<void> write(String key, String rawJson) async {
    final safeKey = _sanitizeKey(key);
    _memoryCache[safeKey] = rawJson;

    if (kIsWeb) {
      try {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('$_webPrefix$safeKey', rawJson);
      } catch (_) {}
      return;
    }

    try {
      final dir = await _getCacheDir();
      if (dir == null) return;
      final file = File('${dir.path}/$safeKey.json');
      await file.writeAsString(rawJson, flush: true);
    } catch (_) {}
  }

  Future<String?> read(String key) async {
    final safeKey = _sanitizeKey(key);
    final memHit = _memoryCache[safeKey];
    if (memHit != null && memHit.isNotEmpty) return memHit;

    if (kIsWeb) {
      try {
        final prefs = await SharedPreferences.getInstance();
        final raw = prefs.getString('$_webPrefix$safeKey');
        if (raw != null && raw.isNotEmpty) {
          _memoryCache[safeKey] = raw;
        }
        return raw;
      } catch (_) {
        return null;
      }
    }

    try {
      final dir = await _getCacheDir();
      if (dir == null) return null;
      final file = File('${dir.path}/$safeKey.json');
      if (!await file.exists()) return null;
      final raw = await file.readAsString();
      if (raw.isNotEmpty) {
        _memoryCache[safeKey] = raw;
      }
      return raw.isEmpty ? null : raw;
    } catch (_) {
      return null;
    }
  }

  Future<void> clearAll() async {
    _memoryCache.clear();

    if (kIsWeb) {
      try {
        final prefs = await SharedPreferences.getInstance();
        final keys =
            prefs.getKeys().where((k) => k.startsWith(_webPrefix)).toList();
        await Future.wait(keys.map(prefs.remove));
      } catch (_) {}
      return;
    }

    try {
      final dir = await _getCacheDir();
      if (dir != null && await dir.exists()) {
        await dir.delete(recursive: true);
      }
    } catch (_) {}
  }
}
