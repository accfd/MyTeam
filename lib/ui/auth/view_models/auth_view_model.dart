import 'package:flutter/foundation.dart';
import '../../../data/model/user_model.dart';
import '../../../data/repositories/auth_repository.dart';
import '../../../utils/command.dart';
import '../../../utils/result.dart';

typedef LoginParams = ({String nim, String kataSandi});
typedef RegisterParams = ({
  String nim,
  String namaPengguna,
  String email,
  String kataSandi,
  String kataSandiKonfirmasi,
});

/// ViewModel Autentikasi berbasis Command Pattern & AuthRepository (DI).
class AuthViewModel extends ChangeNotifier {
  AuthViewModel({required AuthRepository authRepository})
      : _authRepository = authRepository {
    login = Command1<UserModel, LoginParams>(_login);
    register = Command1<UserModel, RegisterParams>(_register);
    logout = Command0<void>(_logout);
  }

  final AuthRepository _authRepository;

  late final Command1<UserModel, LoginParams> login;
  late final Command1<UserModel, RegisterParams> register;
  late final Command0<void> logout;

  UserModel? get currentUser => _authRepository.currentUser;

  Future<Result<UserModel>> _login(LoginParams params) async {
    final result = await _authRepository.login(
      nim: params.nim,
      kataSandi: params.kataSandi,
    );
    notifyListeners();
    return result;
  }

  Future<Result<UserModel>> _register(RegisterParams params) async {
    final result = await _authRepository.register(
      nim: params.nim,
      namaPengguna: params.namaPengguna,
      email: params.email,
      kataSandi: params.kataSandi,
      kataSandiKonfirmasi: params.kataSandiKonfirmasi,
    );
    notifyListeners();
    return result;
  }

  Future<Result<void>> _logout() async {
    await _authRepository.logout();
    notifyListeners();
    return const Result.ok(null);
  }
}
