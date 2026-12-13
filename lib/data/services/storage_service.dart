import 'package:shared_preferences/shared_preferences.dart';
import 'local_cache_service.dart';

class StorageService {
  static const String _keyToken = 'myteam_token';
  static const String _keyUserId = 'myteam_user_id';
  static const String _keyNim = 'myteam_nim';
  static const String _keyNama = 'myteam_nama';
  static const String _keyFoto = 'myteam_foto';
  static const String _keyProfileCachePrefix = 'myteam_profile_cache_';

  static Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyToken, token);
  }

  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyToken);
  }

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

  static Future<bool> isLoggedIn() async {
    final token = await getToken();
    return token != null && token.isNotEmpty;
  }

  static Future<String?> getUserId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyUserId);
  }

  static Future<String?> getNama() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyNama);
  }

  static Future<void> saveNama(String namaPengguna) async {
    final clean = namaPengguna.trim();
    if (clean.isEmpty) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyNama, clean);
  }

  static Future<String?> getNim() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyNim);
  }

  static Future<String?> getFoto() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyFoto);
  }

  static Future<void> saveFoto(String? fotoProfil) async {
    final prefs = await SharedPreferences.getInstance();
    if (fotoProfil != null && fotoProfil.isNotEmpty) {
      await prefs.setString(_keyFoto, fotoProfil);
    } else {
      await prefs.remove(_keyFoto);
    }
  }

  static Future<void> saveProfileCache(String userId, String rawJson) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('$_keyProfileCachePrefix$userId', rawJson);
  }

  static Future<String?> getProfileCache(String userId) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('$_keyProfileCachePrefix$userId');
  }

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
