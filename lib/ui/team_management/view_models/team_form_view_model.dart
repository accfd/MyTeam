import 'package:flutter/foundation.dart';
import '../../../data/repositories/team_repository.dart';
import '../../../data/model/platform_upload_file.dart';
import '../../../data/model/team_model.dart';
import '../../../utils/command.dart';
import '../../../utils/result.dart';

typedef CreateTeamParams = ({
  String namaTim,
  String namaKegiatan,
  String kategoriKegiatan,
  String deskripsi,
  List<KebutuhanTimModel> kebutuhan,
  List<PlatformUploadFile>? dokumenFiles,
});

typedef UpdateTeamParams = ({
  String idTim,
  String namaTim,
  String namaKegiatan,
  String deskripsi,
  String statusTim,
  List<KebutuhanTimModel> kebutuhan,
  List<PlatformUploadFile>? dokumenFiles,
  List<String>? deletedDokumenIds,
});

/// ViewModel Form Buat & Edit Tim (FR-08 & FR-10) berbasis Command Pattern.
class TeamFormViewModel extends ChangeNotifier {
  TeamFormViewModel({required TeamRepository teamRepository})
      : _teamRepository = teamRepository {
    createTeam = Command1<TeamModel, CreateTeamParams>(_createTeam);
    updateTeam = Command1<TeamModel, UpdateTeamParams>(_updateTeam);
  }

  final TeamRepository _teamRepository;

  late final Command1<TeamModel, CreateTeamParams> createTeam;
  late final Command1<TeamModel, UpdateTeamParams> updateTeam;

  Future<Result<TeamModel>> _createTeam(CreateTeamParams params) {
    return _teamRepository.createTeam(
      namaTim: params.namaTim,
      namaKegiatan: params.namaKegiatan,
      kategoriKegiatan: params.kategoriKegiatan,
      deskripsi: params.deskripsi,
      kebutuhan: params.kebutuhan,
      dokumenFiles: params.dokumenFiles,
    );
  }

  Future<Result<TeamModel>> _updateTeam(UpdateTeamParams params) {
    return _teamRepository.updateTeam(
      idTim: params.idTim,
      namaTim: params.namaTim,
      namaKegiatan: params.namaKegiatan,
      deskripsi: params.deskripsi,
      statusTim: params.statusTim,
      kebutuhan: params.kebutuhan,
      dokumenFiles: params.dokumenFiles,
      deletedDokumenIds: params.deletedDokumenIds,
    );
  }
}
