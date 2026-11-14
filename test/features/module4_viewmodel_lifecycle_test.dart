import 'package:flutter_test/flutter_test.dart';
import 'package:myteam/features/status/viewmodels/status_viewmodel.dart';
import 'package:myteam/features/talent_search/viewmodels/talent_search_viewmodel.dart';

void main() {
  test('talent search view model ignores loads after disposal', () async {
    final viewModel = TalentSearchViewModel();
    viewModel.dispose();

    await expectLater(viewModel.loadMembers(), completes);
  });

  test('status view model does not notify listeners after disposal', () {
    final viewModel = StatusViewModel();
    viewModel.dispose();

    expect(
      () => viewModel.setSentInvitationFilter('diterima'),
      returnsNormally,
    );
  });
}
