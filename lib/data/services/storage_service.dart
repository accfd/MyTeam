import 'package:shared_preferences/shared_preferences.dart';
import 'local_cache_service.dart';

/// Service untuk menyimpan dan membaca sesi pengguna (JWT token) secara lokal.
class StorageService {
  static const String _keyToken = 'myteam_token';
  static const String _keyUserId = 'myteam_user_id';
  static const String _keyNim = 'myteam_nim';
  static const String _keyNama = 'myteam_nama';
  static const String _keyFoto = 'myteam_foto';
  static const String _keyProfileCachePrefix = 'myteam_profile_cache_';

  /// Simpan JWT token ke storage
  static Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyToken, token);
  }

  /// Ambil JWT token dari storage (null jika belum login)
  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyToken);
  }

  /// Simpan data sesi pengguna setelah login berhasil
  static Future<void> saveUserSession({
    required String idPengguna,
    required String nim,
    required String namaPengguna,
    required String token,
    String? fotoProfil,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await Future.wait([
      prefs.setString(_keyToken, token),
      prefs.setString(_keyUserId, idPengguna),
      prefs.setString(_keyNim, nim),
      prefs.setString(_keyNama, namaPengguna),
      if (fotoProfil != null)
        prefs.setString(_keyFoto, fotoProfil)
      else
        prefs.remove(_keyFoto),
    ]);
  }

  /// Cek apakah pengguna sudah login (token tersedia)
  static Future<bool> isLoggedIn() async {
    final token = await getToken();
    return token != null && token.isNotEmpty;
  }

  /// Ambil ID pengguna dari storage
  static Future<String?> getUserId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyUserId);
  }

  /// Ambil nama pengguna dari storage
  static Future<String?> getNama() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyNama);
  }

  /// Ambil NIM pengguna dari storage
  static Future<String?> getNim() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyNim);
  }

  /// Ambil foto profil pengguna dari storage
  static Future<String?> getFoto() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyFoto);
  }

  /// Simpan atau perbarui foto profil pengguna di storage lokal
  static Future<void> saveFoto(String? fotoProfil) async {
    final prefs = await SharedPreferences.getInstance();
    if (fotoProfil != null && fotoProfil.isNotEmpty) {
      await prefs.setString(_keyFoto, fotoProfil);
    } else {
      await prefs.remove(_keyFoto);
    }
  }

  /// Simpan cache JSON profil pengguna di storage lokal (Stale-While-Revalidate)
  static Future<void> saveProfileCache(String userId, String rawJson) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('$_keyProfileCachePrefix$userId', rawJson);
  }

  /// Ambil cache JSON profil pengguna dari storage lokal (null jika belum ada)
  static Future<String?> getProfileCache(String userId) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('$_keyProfileCachePrefix$userId');
  }

  /// Hapus semua data sesi (logout) beserta cache profil lokal
  static Future<void> clearSession() async {
    final prefs = await SharedPreferences.getInstance();
    final cacheKeys = prefs
        .getKeys()
        .where((k) => k.startsWith(_keyProfileCachePrefix))
        .toList();
    await Future.wait([
      prefs.remove(_keyToken),
      prefs.remove(_keyUserId),
      prefs.remove(_keyNim),
      prefs.remove(_keyNama),
      prefs.remove(_keyFoto),
      ...cacheKeys.map(prefs.remove),
      LocalCacheService.instance.clearAll(),
    ]);
  }
}
