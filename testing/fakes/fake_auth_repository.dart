import 'package:myteam/data/model/user_model.dart';
import 'package:myteam/data/repositories/auth_repository.dart';
import 'package:myteam/utils/result.dart';

/// Fake AuthRepository untuk pengujian terisolasi tanpa koneksi jaringan.
class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository({this.shouldFail = false});

  bool shouldFail;
  UserModel? _user;

  @override
  UserModel? get currentUser => _user;

  @override
  Future<bool> isLoggedIn() async => _user != null;

  @override
  Future<Result<UserModel>> login({
    required String nim,
    required String kataSandi,
  }) async {
    if (shouldFail) {
      return Result.error(Exception('NIM atau kata sandi salah.'));
    }
    _user = UserModel(
      idPengguna: 'usr_test_01',
      nim: nim,
      namaPengguna: 'Mahasiswa Uji',
      token: 'fake_jwt_token',
    );
    return Result.ok(_user!);
  }

  @override
  Future<Result<UserModel>> register({
    required String nim,
    required String namaPengguna,
    required String email,
    required String kataSandi,
    required String kataSandiKonfirmasi,
  }) async {
    if (shouldFail) {
      return Result.error(Exception('Registrasi gagal.'));
    }
    _user = UserModel(
      idPengguna: 'usr_test_02',
      nim: nim,
      namaPengguna: namaPengguna,
      token: 'fake_jwt_token',
    );
    return Result.ok(_user!);
  }

  @override
  Future<void> logout() async {
    _user = null;
  }
}
