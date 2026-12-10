import 'dart:async';
import '../../utils/result.dart';
import '../model/user_model.dart';
import '../services/auth_service.dart';
import '../services/fcm_notification_service.dart';
import '../services/local_storage_service.dart';

/// Kontrak Repository Autentikasi (SSOT sesi pengguna).
abstract interface class AuthRepository {
  UserModel? get currentUser;

  Future<bool> isLoggedIn();

  Future<Result<UserModel>> login({
    required String nim,
    required String kataSandi,
  });

  Future<Result<UserModel>> register({
    required String nim,
    required String namaPengguna,
    required String email,
    required String kataSandi,
    required String kataSandiKonfirmasi,
  });

  Future<void> logout();
}

/// Implementasi Remote + LocalStorage untuk AuthRepository.
class AuthRepositoryRemote implements AuthRepository {
  AuthRepositoryRemote({
    required AuthService authService,
    required LocalStorageService storageService,
    FcmNotificationService? fcmService,
  })  : _authService = authService,
        _storageService = storageService,
        _fcmService = fcmService;

  final AuthService _authService;
  final LocalStorageService _storageService;
  final FcmNotificationService? _fcmService;

  UserModel? _currentUser;

  @override
  UserModel? get currentUser => _currentUser;

  @override
  Future<bool> isLoggedIn() => _storageService.isLoggedIn();

  @override
  Future<Result<UserModel>> login({
    required String nim,
    required String kataSandi,
  }) async {
    final result = await _authService.login(nim: nim, kataSandi: kataSandi);
    if (result is Ok<UserModel>) {
      final user = result.value;
      _currentUser = user;
      await _storageService.saveUserSession(
        idPengguna: user.idPengguna,
        nim: user.nim,
        namaPengguna: user.namaPengguna,
        token: user.token,
        fotoProfil: user.fotoProfil,
      );
      unawaited(_fcmService?.syncDeviceRegistration(force: true));
    }
    return result;
  }

  @override
  Future<Result<UserModel>> register({
    required String nim,
    required String namaPengguna,
    required String email,
    required String kataSandi,
    required String kataSandiKonfirmasi,
  }) async {
    final result = await _authService.register(
      nim: nim,
      namaPengguna: namaPengguna,
      email: email,
      kataSandi: kataSandi,
      kataSandiKonfirmasi: kataSandiKonfirmasi,
    );
    if (result is Ok<UserModel>) {
      final user = result.value;
      _currentUser = user;
      await _storageService.saveUserSession(
        idPengguna: user.idPengguna,
        nim: user.nim,
        namaPengguna: user.namaPengguna,
        token: user.token,
        fotoProfil: user.fotoProfil,
      );
      unawaited(_fcmService?.syncDeviceRegistration(force: true));
    }
    return result;
  }

  @override
  Future<void> logout() async {
    await _fcmService?.unregisterCurrentDevice();
    _currentUser = null;
    await _storageService.clearSession();
  }
}
