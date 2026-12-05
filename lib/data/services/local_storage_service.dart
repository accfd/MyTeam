import 'package:shared_preferences/shared_preferences.dart';
import '../../config/storage_keys.dart';

/// Stateless wrapper untuk persistensi lokal via SharedPreferences.
class LocalStorageService {
  const LocalStorageService();

  Future<void> saveUserSession({
    required String idPengguna,
    required String nim,
    required String namaPengguna,
    required String token,
    String? fotoProfil,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await Future.wait([
      prefs.setString(StorageKeys.authToken, token),
      prefs.setString(StorageKeys.userId, idPengguna),
      prefs.setString(StorageKeys.userNim, nim),
      prefs.setString(StorageKeys.userName, namaPengguna),
      if (fotoProfil != null)
        prefs.setString(StorageKeys.userPhoto, fotoProfil)
      else
        prefs.remove(StorageKeys.userPhoto),
    ]);
  }

  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(StorageKeys.authToken);
  }

  Future<String?> getUserId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(StorageKeys.userId);
  }

  Future<String?> getNama() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(StorageKeys.userName);
  }

  Future<String?> getNim() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(StorageKeys.userNim);
  }

  Future<String?> getFoto() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(StorageKeys.userPhoto);
  }

  Future<bool> isLoggedIn() async {
    final token = await getToken();
    return token != null && token.isNotEmpty;
  }

  /// Menghapus kunci sesi auth secara selektif (tidak menggunakan prefs.clear()).
  Future<void> clearSession() async {
    final prefs = await SharedPreferences.getInstance();
    await Future.wait([
      prefs.remove(StorageKeys.authToken),
      prefs.remove(StorageKeys.userId),
      prefs.remove(StorageKeys.userNim),
      prefs.remove(StorageKeys.userName),
      prefs.remove(StorageKeys.userPhoto),
    ]);
  }

  Future<String?> getString(String key) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(key);
  }

  Future<void> setString(String key, String value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(key, value);
  }

  Future<List<String>> getStringList(String key) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(key) ?? <String>[];
  }

  Future<void> setStringList(String key, List<String> value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(key, value);
  }
}
