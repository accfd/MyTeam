import 'package:flutter/foundation.dart';
import '../../../data/repositories/team_repository.dart';
import '../../../data/model/team_model.dart';
import '../../../utils/command.dart';
import '../../../utils/result.dart';

/// ViewModel Daftar Tim Saya (Modul 2 — FR-09 & FR-11) berbasis Command Pattern.
class MyTeamsViewModel extends ChangeNotifier {
  MyTeamsViewModel({required TeamRepository teamRepository})
      : _teamRepository = teamRepository {
    loadTeams = Command1<List<TeamModel>, bool>(_loadTeams);
    deleteTeam = Command1<void, String>(_deleteTeam);
  }

  final TeamRepository _teamRepository;

  late final Command1<List<TeamModel>, bool> loadTeams;
  late final Command1<void, String> deleteTeam;

  List<TeamModel> _teams = const [];
  String _roleFilter = 'Semua';

  List<TeamModel> get teams => _teams;
  String get roleFilter => _roleFilter;

  List<TeamModel> get filteredTeams {
    return switch (_roleFilter) {
      'Dibuat' => _teams.where((t) => t.isOwner).toList(),
      'Diikuti' => _teams.where((t) => !t.isOwner).toList(),
      _ => _teams,
    };
  }

  void setRoleFilter(String filter) {
    if (_roleFilter == filter) return;
    _roleFilter = filter;
    notifyListeners();
  }

  Future<Result<List<TeamModel>>> _loadTeams(bool forceRefresh) async {
    final result = await _teamRepository.getMyTeams(forceRefresh: forceRefresh);
    if (result is Ok<List<TeamModel>>) {
      _teams = result.value;
    }
    notifyListeners();
    return result;
  }

  Future<Result<void>> _deleteTeam(String idTim) async {
    final result = await _teamRepository.deleteTeam(idTim);
    if (result is Ok<void>) {
      _teams = _teams.where((t) => t.idTim != idTim).toList();
    }
    notifyListeners();
    return result;
  }
}
