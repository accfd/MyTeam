import '../../config/api_endpoints.dart';
import '../model/profile_detail_model.dart';
import '../../utils/result.dart';
import '../services/api_client.dart';

/// Kontrak Repository Profil Mahasiswa (Modul 1 — Fuadi).
abstract interface class ProfileRepository {
  Future<Result<ProfileDetailModel>> getProfileDetail(
    String idPengguna, {
    bool forceRefresh = false,
  });

  void invalidateCache();
}

/// Implementasi Remote + Cache untuk ProfileRepository.
class ProfileRepositoryRemote implements ProfileRepository {
  ProfileRepositoryRemote({required DataApiClient apiClient})
      : _apiClient = apiClient;

  final DataApiClient _apiClient;
  ProfileDetailModel? _cachedProfile;

  @override
  Future<Result<ProfileDetailModel>> getProfileDetail(
    String idPengguna, {
    bool forceRefresh = false,
  }) async {
    if (!forceRefresh && _cachedProfile != null) {
      return Result.ok(_cachedProfile!);
    }
    final result =
        await _apiClient.get('${ApiEndpoints.profileDetail}/$idPengguna');
    if (result is Error<Map<String, dynamic>>) {
      return Result.error(result.error);
    }
    final profile = ProfileDetailModel.fromJson(
      result.asOk.value['data'] as Map<String, dynamic>,
    );
    _cachedProfile = profile;
    return Result.ok(profile);
  }

  @override
  void invalidateCache() {
    _cachedProfile = null;
  }
}
