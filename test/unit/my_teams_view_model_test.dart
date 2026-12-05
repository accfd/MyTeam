import 'package:flutter_test/flutter_test.dart';
import 'package:myteam/ui/team_management/view_models/my_teams_view_model.dart';
import '../../testing/fakes/fake_team_repository.dart';

void main() {
  group('MyTeamsViewModel Unit Tests', () {
    test('loadTeams succeeds and roleFilter filters owned vs joined teams', () async {
      final repo = FakeTeamRepository();
      final vm = MyTeamsViewModel(teamRepository: repo);

      await vm.loadTeams.execute(false);

      expect(vm.loadTeams.completed, isTrue);
      expect(vm.teams.length, 2);
      expect(vm.filteredTeams.length, 2);

      vm.setRoleFilter('Dibuat');
      expect(vm.filteredTeams.length, 1);
      expect(vm.filteredTeams.first.namaTim, 'Garuda AI');

      vm.setRoleFilter('Diikuti');
      expect(vm.filteredTeams.length, 1);
      expect(vm.filteredTeams.first.namaTim, 'Andalas Robotics');
    });

    test('loadTeams error state is exposed when repository fails', () async {
      final repo = FakeTeamRepository(shouldFail: true);
      final vm = MyTeamsViewModel(teamRepository: repo);

      await vm.loadTeams.execute(true);

      expect(vm.loadTeams.error, isTrue);
      expect(vm.loadTeams.errorMessage, 'Gagal memuat daftar tim.');
      expect(vm.teams, isEmpty);
    });
  });
}
