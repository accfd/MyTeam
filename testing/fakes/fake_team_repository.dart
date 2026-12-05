import 'package:myteam/data/repositories/team_repository.dart';
import 'package:myteam/data/model/platform_upload_file.dart';
import 'package:myteam/data/model/team_model.dart';
import 'package:myteam/utils/result.dart';

/// Fake TeamRepository untuk pengujian Unit & Widget tanpa jaringan.
class FakeTeamRepository implements TeamRepository {
  FakeTeamRepository({
    List<TeamModel>? initialTeams,
    this.shouldFail = false,
  }) : _teams = List<TeamModel>.from(initialTeams ?? _defaultTeams);

  static const _defaultTeams = [
    TeamModel(
      idTim: 'tim_01',
      idPengguna: 'usr_01',
      namaTim: 'Garuda AI',
      namaKegiatan: 'Gemastik 2026',
      kategoriKegiatan: 'Lomba',
      deskripsi: 'Tim pengembangan AI untuk kompetisi nasional.',
      statusTim: 'terbuka',
      isOwner: true,
      pendingApplicationsCount: 2,
    ),
    TeamModel(
      idTim: 'tim_02',
      idPengguna: 'usr_02',
      namaTim: 'Andalas Robotics',
      namaKegiatan: 'KRI 2026',
      kategoriKegiatan: 'Proyek',
      deskripsi: 'Tim riset robotika.',
      statusTim: 'terbuka',
      isOwner: false,
    ),
  ];

  final List<TeamModel> _teams;
  bool shouldFail;

  @override
  Future<Result<List<TeamModel>>> getMyTeams({bool forceRefresh = false}) async {
    if (shouldFail) {
      return Result.error(Exception('Gagal memuat daftar tim.'));
    }
    return Result.ok(List<TeamModel>.from(_teams));
  }

  @override
  Future<Result<TeamModel>> getTeamDetail(String idTim) async {
    if (shouldFail) {
      return Result.error(Exception('Gagal memuat detail tim.'));
    }
    final found = _teams.where((t) => t.idTim == idTim).firstOrNull;
    if (found == null) {
      return Result.error(Exception('Tim tidak ditemukan.'));
    }
    return Result.ok(found);
  }

  @override
  Future<Result<TeamModel>> createTeam({
    required String namaTim,
    required String namaKegiatan,
    required String kategoriKegiatan,
    required String deskripsi,
    required List<KebutuhanTimModel> kebutuhan,
    List<PlatformUploadFile>? dokumenFiles,
  }) async {
    if (shouldFail) {
      return Result.error(Exception('Gagal membuat tim.'));
    }
    final created = TeamModel(
      idTim: 'tim_${_teams.length + 1}',
      idPengguna: 'usr_01',
      namaTim: namaTim,
      namaKegiatan: namaKegiatan,
      kategoriKegiatan: kategoriKegiatan,
      deskripsi: deskripsi,
      statusTim: 'terbuka',
      isOwner: true,
      kebutuhanTim: kebutuhan,
    );
    _teams.insert(0, created);
    return Result.ok(created);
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
    if (shouldFail) {
      return Result.error(Exception('Gagal memperbarui tim.'));
    }
    final idx = _teams.indexWhere((t) => t.idTim == idTim);
    if (idx == -1) return Result.error(Exception('Tim tidak ditemukan.'));
    final updated = _teams[idx].copyWith(
      namaTim: namaTim,
      namaKegiatan: namaKegiatan,
      deskripsi: deskripsi,
      statusTim: statusTim,
      kebutuhanTim: kebutuhan,
    );
    _teams[idx] = updated;
    return Result.ok(updated);
  }

  @override
  Future<Result<void>> deleteTeam(String idTim) async {
    if (shouldFail) {
      return Result.error(Exception('Gagal menghapus tim.'));
    }
    _teams.removeWhere((t) => t.idTim == idTim);
    return const Result.ok(null);
  }

  @override
  void invalidateCache() {}
}
