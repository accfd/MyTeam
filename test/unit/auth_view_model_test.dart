import 'package:flutter_test/flutter_test.dart';
import 'package:myteam/ui/auth/view_models/auth_view_model.dart';
import '../../testing/fakes/fake_auth_repository.dart';

void main() {
  group('AuthViewModel Unit Tests', () {
    test('login succeeds and stores currentUser', () async {
      final repo = FakeAuthRepository();
      final vm = AuthViewModel(authRepository: repo);

      await vm.login.execute((nim: '2411521007', kataSandi: 'SandiAman123!'));

      expect(vm.login.completed, isTrue);
      expect(vm.login.error, isFalse);
      expect(vm.currentUser?.nim, '2411521007');
    });

    test('login fails and exposes error state', () async {
      final repo = FakeAuthRepository(shouldFail: true);
      final vm = AuthViewModel(authRepository: repo);

      await vm.login.execute((nim: '000', kataSandi: 'salah'));

      expect(vm.login.error, isTrue);
      expect(vm.login.errorMessage, 'NIM atau kata sandi salah.');
      expect(vm.currentUser, isNull);
    });
  });
}
