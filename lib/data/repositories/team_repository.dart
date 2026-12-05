import '../model/platform_upload_file.dart';
import '../model/team_model.dart';
import '../../utils/result.dart';
import '../services/team_service.dart';

/// Kontrak Repository Manajemen Tim (SSOT daftar & detail tim).
abstract interface class TeamRepository {
  Future<Result<List<TeamModel>>> getMyTeams({bool forceRefresh = false});

  Future<Result<TeamModel>> getTeamDetail(String idTim);

  Future<Result<TeamModel>> createTeam({
    required String namaTim,
    required String namaKegiatan,
    required String kategoriKegiatan,
    required String deskripsi,
    required List<KebutuhanTimModel> kebutuhan,
    List<PlatformUploadFile>? dokumenFiles,
  });

  Future<Result<TeamModel>> updateTeam({
    required String idTim,
    required String namaTim,
    required String namaKegiatan,
    required String deskripsi,
    required String statusTim,
    required List<KebutuhanTimModel> kebutuhan,
    List<PlatformUploadFile>? dokumenFiles,
    List<String>? deletedDokumenIds,
  });

  Future<Result<void>> deleteTeam(String idTim);

  void invalidateCache();
}

/// Implementasi Remote + In-Memory Cache untuk TeamRepository.
class TeamRepositoryRemote implements TeamRepository {
  TeamRepositoryRemote({required TeamService teamService})
      : _teamService = teamService;

  final TeamService _teamService;
  List<TeamModel>? _cachedMyTeams;

  @override
  Future<Result<List<TeamModel>>> getMyTeams({
    bool forceRefresh = false,
  }) async {
    if (!forceRefresh && _cachedMyTeams != null) {
      return Result.ok(List.unmodifiable(_cachedMyTeams!));
    }
    final result = await _teamService.getMyTeams();
    if (result is Ok<List<TeamModel>>) {
      _cachedMyTeams = result.value;
    }
    return result;
  }

  @override
  Future<Result<TeamModel>> getTeamDetail(String idTim) =>
      _teamService.getTeamDetail(idTim);

  @override
  Future<Result<TeamModel>> createTeam({
    required String namaTim,
    required String namaKegiatan,
    required String kategoriKegiatan,
    required String deskripsi,
    required List<KebutuhanTimModel> kebutuhan,
    List<PlatformUploadFile>? dokumenFiles,
  }) async {
    final result = await _teamService.createTeam(
      namaTim: namaTim,
      namaKegiatan: namaKegiatan,
      kategoriKegiatan: kategoriKegiatan,
      deskripsi: deskripsi,
      kebutuhan: kebutuhan,
      dokumenFiles: dokumenFiles,
    );
    if (result is Ok<TeamModel> && _cachedMyTeams != null) {
      _cachedMyTeams = [result.value, ..._cachedMyTeams!];
    }
    return result;
  }

  @override
  Future<Result<TeamModel>> updateTeam({
    required String idTim,
    required String namaTim,
    required String namaKegiatan,
    required String deskripsi,
    required String statusTim,
    required List<KebutuhanTimModel> kebutuhan,
    List<PlatformUploadFile>? dokumenFiles,
    List<String>? deletedDokumenIds,
  }) async {
    final result = await _teamService.updateTeam(
      idTim: idTim,
      namaTim: namaTim,
      namaKegiatan: namaKegiatan,
      deskripsi: deskripsi,
      statusTim: statusTim,
      kebutuhan: kebutuhan,
      dokumenFiles: dokumenFiles,
      deletedDokumenIds: deletedDokumenIds,
    );
    if (result is Ok<TeamModel> && _cachedMyTeams != null) {
      final idx = _cachedMyTeams!.indexWhere((t) => t.idTim == idTim);
      if (idx != -1) {
        final next = List<TeamModel>.from(_cachedMyTeams!);
        next[idx] = result.value;
        _cachedMyTeams = next;
      }
    }
    return result;
  }

  @override
  Future<Result<void>> deleteTeam(String idTim) async {
    final result = await _teamService.deleteTeam(idTim);
    if (result is Ok<void> && _cachedMyTeams != null) {
      _cachedMyTeams =
          _cachedMyTeams!.where((t) => t.idTim != idTim).toList();
    }
    return result;
  }

  @override
  void invalidateCache() {
    _cachedMyTeams = null;
  }
}
