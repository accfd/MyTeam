import 'dart:io' show Directory, File;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:shared_preferences/shared_preferences.dart';

/// Singleton File Cache Service untuk menyimpan payload JSON list berukuran besar
/// (Feed Tim, Tim Saya, Cari Anggota) secara terisolasi dari UI & aman saat offline.
/// Mengikuti praktik terbaik Local Storage (File Storage untuk JSON list, bukan SharedPreferences
/// pada perangkat mobile/desktop; fallback SharedPreferences hanya untuk Web).
class LocalCacheService {
  LocalCacheService._();
  static final LocalCacheService instance = LocalCacheService._();

  static const String _webPrefix = 'myteam_file_cache_';
  static const String _cacheDirName = 'myteam_json_cache';

  // Memory cache (L1) agar pembacaan ulang dalam satu sesi berlangsung ~0ms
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

  /// Simpan payload JSON string ke L1 (RAM) dan L2 (File Storage / Web Prefs).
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

  /// Baca payload JSON string dari L1 (RAM) atau L2 (File Storage / Web Prefs).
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

  /// Hapus seluruh cache lokal (dipanggil saat logout agar data tidak bocor antar akun).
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
