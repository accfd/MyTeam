import 'dart:convert';
import '../../config/api_endpoints.dart';
import 'legacy_api_client.dart';
import 'storage_service.dart';
import '../model/auth_user_model.dart';

class AuthService {
  static Future<AuthUserModel> login({
    required String nim,
    required String kataSandi,
  }) async {
    final response = await ApiClient.post(
      ApiEndpoints.login,
      body: {
        'nim': nim.trim(),
        'kata_sandi': kataSandi,
      },
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 200 && data['success'] == true) {
      final user = AuthUserModel.fromJson(data);
      await StorageService.saveUserSession(
        idPengguna: user.idPengguna,
        nim: user.nim,
        namaPengguna: user.namaPengguna,
        token: user.token,
        fotoProfil: user.fotoProfil,
      );
      return user;
    } else {
      throw Exception(data['message'] ?? 'Login gagal. Periksa NIM/Email dan kata sandi.');
    }
  }

  static Future<AuthUserModel> register({
    required String nim,
    required String namaPengguna,
    required String email,
    required String kataSandi,
    required String kataSandiKonfirmasi,
  }) async {
    final response = await ApiClient.post(
      ApiEndpoints.register,
      body: {
        'nim': nim.trim(),
        'nama_pengguna': namaPengguna.trim(),
        'email': email.trim().toLowerCase(),
        'kata_sandi': kataSandi,
        'kata_sandi_konfirmasi': kataSandiKonfirmasi,
      },
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 201 && data['success'] == true) {
      final user = AuthUserModel.fromJson(data);
      await StorageService.saveUserSession(
        idPengguna: user.idPengguna,
        nim: user.nim,
        namaPengguna: user.namaPengguna,
        token: user.token,
        fotoProfil: user.fotoProfil,
      );
      return user;
    } else {
      throw Exception(data['message'] ?? 'Registrasi gagal.');
    }
  }

  static Future<void> logout() async {
    await StorageService.clearSession();
  }
}
