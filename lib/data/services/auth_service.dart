import '../../config/api_endpoints.dart';
import '../../utils/result.dart';
import '../model/user_model.dart';
import 'api_client.dart';

/// Stateless service untuk endpoint autentikasi (`/auth`).
class AuthService {
  const AuthService(this._apiClient);

  final DataApiClient _apiClient;

  Future<Result<UserModel>> login({
    required String nim,
    required String kataSandi,
  }) async {
    final result = await _apiClient.post(
      ApiEndpoints.login,
      body: {'nim': nim.trim(), 'kata_sandi': kataSandi},
    );
    if (result is Error<Map<String, dynamic>>) {
      return Result.error(result.error);
    }
    return Result.ok(UserModel.fromJson(result.asOk.value));
  }

  Future<Result<UserModel>> register({
    required String nim,
    required String namaPengguna,
    required String email,
    required String kataSandi,
    required String kataSandiKonfirmasi,
  }) async {
    final result = await _apiClient.post(
      ApiEndpoints.register,
      body: {
        'nim': nim.trim(),
        'nama_pengguna': namaPengguna.trim(),
        'email': email.trim().toLowerCase(),
        'kata_sandi': kataSandi,
        'kata_sandi_konfirmasi': kataSandiKonfirmasi,
      },
    );
    if (result is Error<Map<String, dynamic>>) {
      return Result.error(result.error);
    }
    return Result.ok(UserModel.fromJson(result.asOk.value));
  }
}
