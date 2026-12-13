import 'package:flutter/material.dart';
import '../../../data/model/platform_upload_file.dart';
import '../../../data/model/team_model.dart';
import '../../../data/services/team_management_service.dart';

class TeamManagementViewModel extends ChangeNotifier {
  bool _isLoadingList = false;
  String? _listError;
  List<TeamModel> _myTeams = [];

  bool get isLoadingList => _isLoadingList;
  String? get listError => _listError;
  List<TeamModel> get myTeams => _myTeams;

  bool _isLoadingDetail = false;
  String? _detailError;
  TeamModel? _selectedTeam;

  bool get isLoadingDetail => _isLoadingDetail;
  String? get detailError => _detailError;
  TeamModel? get selectedTeam => _selectedTeam;

  bool _isSaving = false;
  String? _saveError;

  bool get isSaving => _isSaving;
  String? get saveError => _saveError;

  Future<void> loadMyTeams() async {
    if (_myTeams.isEmpty) {
      final cached = await TeamManagementService.getCachedMyTeams();
      if (cached != null && cached.isNotEmpty) {
        _myTeams = cached;
        _listError = null;
        notifyListeners();
      }
    }

    if (_myTeams.isEmpty) {
      _setListLoading(true);
    }

    try {
      _myTeams = await TeamManagementService.getMyTeams();
      _listError = null;
    } catch (e) {
      if (_myTeams.isEmpty) {
        _listError = _clean(e);
      }
    } finally {
      _isLoadingList = false;
      notifyListeners();
    }
  }

  Future<void> loadTeamDetail(String idTim) async {
    _setDetailLoading(true);
    try {
      _selectedTeam = await TeamManagementService.getTeamDetail(idTim);
    } catch (e) {
      _detailError = _clean(e);
    } finally {
      _setDetailLoading(false);
    }
  }

  Future<bool> createTeam({
    required String namaTim,
    required String namaKegiatan,
    required String kategoriKegiatan,
    required String deskripsi,
    required List<KebutuhanTimModel> kebutuhan,
    List<PlatformUploadFile>? dokumenFiles,
  }) async {
    _setSaving(true);
    try {
      final newTeam = await TeamManagementService.createTeam(
        namaTim: namaTim,
        namaKegiatan: namaKegiatan,
        kategoriKegiatan: kategoriKegiatan,
        deskripsi: deskripsi,
        kebutuhan: kebutuhan,
        dokumenFiles: dokumenFiles,
      );
      _myTeams = [newTeam, ..._myTeams];
      return true;
    } catch (e) {
      _saveError = _clean(e);
      return false;
    } finally {
      _setSaving(false);
    }
  }

  Future<bool> updateTeam({
    required String idTim,
    required String namaTim,
    required String namaKegiatan,
    required String deskripsi,
    required String statusTim,
    required List<KebutuhanTimModel> kebutuhan,
    List<PlatformUploadFile>? dokumenFiles,
    List<String>? deletedDokumenIds,
  }) async {
    final existing = (_selectedTeam?.idTim == idTim ? _selectedTeam : null) ??
        _myTeams.where((t) => t.idTim == idTim).firstOrNull;
    if (existing != null &&
        (dokumenFiles == null || dokumenFiles.isEmpty) &&
        (deletedDokumenIds == null || deletedDokumenIds.isEmpty) &&
        _isTeamPayloadUnchanged(
          existing: existing,
          namaTim: namaTim,
          namaKegiatan: namaKegiatan,
          deskripsi: deskripsi,
          statusTim: statusTim,
          kebutuhan: kebutuhan,
        )) {
      return true;
    }

    _setSaving(true);
    try {
      final updated = await TeamManagementService.updateTeam(
        idTim: idTim,
        namaTim: namaTim,
        namaKegiatan: namaKegiatan,
        deskripsi: deskripsi,
        statusTim: statusTim,
        kebutuhan: kebutuhan,
        dokumenFiles: dokumenFiles,
        deletedDokumenIds: deletedDokumenIds,
      );
      _selectedTeam = updated;
      final idx = _myTeams.indexWhere((t) => t.idTim == idTim);
      if (idx != -1) _myTeams[idx] = updated;
      return true;
    } catch (e) {
      _saveError = _clean(e);
      return false;
    } finally {
      _setSaving(false);
    }
  }

  Future<bool> deleteTeam(String idTim) async {
    _setSaving(true);
    try {
      await TeamManagementService.deleteTeam(idTim);
      _myTeams.removeWhere((t) => t.idTim == idTim);
      return true;
    } catch (e) {
      _saveError = _clean(e);
      return false;
    } finally {
      _setSaving(false);
    }
  }

  void clearSaveError() {
    _saveError = null;
    notifyListeners();
  }

  void _setListLoading(bool value) {
    _isLoadingList = value;
    if (value) _listError = null;
    notifyListeners();
  }

  void _setDetailLoading(bool value) {
    _isLoadingDetail = value;
    if (value) _detailError = null;
    notifyListeners();
  }

  void _setSaving(bool value) {
    _isSaving = value;
    if (value) _saveError = null;
    notifyListeners();
  }

  bool _isTeamPayloadUnchanged({
    required TeamModel existing,
    required String namaTim,
    required String namaKegiatan,
    required String deskripsi,
    required String statusTim,
    required List<KebutuhanTimModel> kebutuhan,
  }) {
    if (namaTim.trim() != existing.namaTim.trim() ||
        namaKegiatan.trim() != existing.namaKegiatan.trim() ||
        deskripsi.trim() != existing.deskripsi.trim() ||
        statusTim.toLowerCase() != existing.statusTim.toLowerCase()) {
      return false;
    }
    if (kebutuhan.length != existing.kebutuhanTim.length) return false;
    for (var i = 0; i < kebutuhan.length; i++) {
      final a = kebutuhan[i];
      final b = existing.kebutuhanTim[i];
      if (a.posisiDibutuhkan.trim() != b.posisiDibutuhkan.trim() ||
          a.keahlianDibutuhkan.trim() != b.keahlianDibutuhkan.trim() ||
          a.jumlahAnggotaDibutuhkan != b.jumlahAnggotaDibutuhkan) {
        return false;
      }
    }
    return true;
  }

  String _clean(Object e) =>
      e.toString().replaceFirst('Exception: ', '');
}
