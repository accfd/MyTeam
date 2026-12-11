import 'dart:async';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../firebase_options.dart';
import '../../routing/app_router.dart';
import '../../ui/core/theme/app_colors.dart';
import '../../ui/notifications/widgets/notifications_modal.dart';
import '../../ui/status/widgets/status_hub_screen.dart';
import '../../ui/team_feed/widgets/my_applications_screen.dart';
import '../../ui/team_feed/widgets/team_applications_screen.dart';
import '../../ui/team_feed/widgets/team_feed_detail_screen.dart';
import '../../utils/app_logger.dart';
import '../../utils/result.dart';
import 'local_storage_service.dart';
import 'notification_service.dart';

/// Top-level background/terminated isolate handler untuk FCM.
/// WAJIB berada di luar class, bukan fungsi anonim, dan diberi anotasi `@pragma('vm:entry-point')`.
/// Jangan memanggil UI, `setState`, atau dialog di dalam fungsi ini.
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  AppLogger.log(
    'FCM background message diterima: id=${message.messageId}, data=${message.data}',
    module: 'fcm',
  );
}

/// Service terpusat Firebase Cloud Messaging (Modul 3 Praktikum PAM).
/// Menggunakan Firebase Installation ID (FID) melalui `onRegistered` dan `register()`.
class FcmNotificationService {
  FcmNotificationService({
    required this.navigatorKey,
    FirebaseMessaging? messaging,
  }) : _messaging = messaging ?? FirebaseMessaging.instance;

  final GlobalKey<NavigatorState> navigatorKey;
  final FirebaseMessaging _messaging;

  final ValueNotifier<String?> installationId = ValueNotifier<String?>(null);
  final ValueNotifier<AuthorizationStatus?> authorizationStatus =
      ValueNotifier<AuthorizationStatus?>(null);

  /// Sinyal untuk menyinkronkan badge notifikasi saat pesan foreground masuk.
  final ValueNotifier<int> incomingMessageSignal = ValueNotifier<int>(0);

  /// Status apakah FID perangkat sudah tersinkron dengan backend untuk sesi aktif.
  final ValueNotifier<bool> isDeviceSynced = ValueNotifier<bool>(false);

  static const MethodChannel _interactiveChannel =
      MethodChannel('com.myteam.myteam/interactive_notif');

  NotificationService? _notificationApiService;
  LocalStorageService? _storageService;
  String? _lastSyncedUserAndFid;

  StreamSubscription<String>? _registrationSub;
  StreamSubscription<RemoteMessage>? _onMessageSub;
  StreamSubscription<RemoteMessage>? _onMessageOpenedSub;
  bool _initialized = false;

  /// Inisialisasi FCM dengan urutan wajib Modul 3:
  /// 1) `_requestPermission()`
  /// 2) `_listenRegistration()` (SEBELUM `register()`)
  /// 3) `await _messaging.register()`
  /// 4) `_listenMessages()`
  /// 5) `await _handleInitialMessage()`
  Future<void> init() async {
    if (_initialized) return;
    _initialized = true;

    try {
      await _requestPermission();
      _listenRegistration();
      await _messaging.register();
      _listenMessages();
      await _handleInitialMessage();
      await _initInteractiveTapBridge();
    } catch (e, st) {
      AppLogger.log(
        'Gagal menginisialisasi FCM (pastikan flutterfire configure sudah dijalankan)',
        module: 'fcm',
        error: e,
        stackTrace: st,
      );
    }
  }

  /// 1) Minta izin notifikasi dari OS via FirebaseMessaging.
  Future<void> _requestPermission() async {
    final settings = await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );
    authorizationStatus.value = settings.authorizationStatus;
    AppLogger.log(
      'FCM AuthorizationStatus: ${settings.authorizationStatus}',
      module: 'fcm',
    );
  }

  /// Menghubungkan service backend agar FID otomatis disinkronkan dengan akun aktif.
  void attachBackendSync({
    required NotificationService notificationService,
    required LocalStorageService storageService,
  }) {
    _notificationApiService = notificationService;
    _storageService = storageService;
    unawaited(syncDeviceRegistration());
  }

  /// Sinkronkan FID perangkat ke backend apabila pengguna sudah login.
  Future<void> syncDeviceRegistration({bool force = false}) async {
    final fid = installationId.value?.trim();
    final api = _notificationApiService;
    final storage = _storageService;
    if (fid == null || fid.isEmpty || api == null || storage == null) return;

    final token = await storage.getToken();
    final userId = await storage.getUserId();
    if (token == null || token.isEmpty || userId == null || userId.isEmpty) {
      return;
    }

    final syncKey = '$userId:$fid';
    if (!force && _lastSyncedUserAndFid == syncKey && isDeviceSynced.value) {
      return;
    }

    final result = await api.registerDevice(fid: fid);
    if (result is Ok<void>) {
      _lastSyncedUserAndFid = syncKey;
      isDeviceSynced.value = true;
      AppLogger.log(
        'FID berhasil disinkronkan ke backend untuk $userId',
        module: 'fcm',
      );
    } else if (result is Error<void>) {
      AppLogger.log(
        'Gagal menyinkronkan FID ke backend',
        module: 'fcm',
        error: result.error,
      );
    }
  }

  /// Menghapus asosiasi FID di backend sebelum sesi pengguna dihapus (logout).
  Future<void> unregisterCurrentDevice() async {
    final fid = installationId.value?.trim();
    final api = _notificationApiService;
    if (fid != null && fid.isNotEmpty && api != null) {
      try {
        await api.unregisterDevice(fid: fid);
      } catch (e) {
        AppLogger.log('Gagal menghapus FID perangkat saat logout', module: 'fcm', error: e);
      }
    }
    _lastSyncedUserAndFid = null;
    isDeviceSynced.value = false;
  }

  /// 2) Dengarkan stream `onRegistered` SEBELUM memanggil `register()`.
  void _listenRegistration() {
    _registrationSub?.cancel();
    _registrationSub = _messaging.onRegistered.listen(
      (String fid) {
        installationId.value = fid;
        AppLogger.log('Firebase Installation ID (FID): $fid', module: 'fcm');
        unawaited(syncDeviceRegistration());
      },
      onError: (Object error) {
        AppLogger.log('FCM onRegistered error', module: 'fcm', error: error);
      },
    );
  }

  /// 4) Dengarkan pesan pada keadaan Foreground (`onMessage`) dan Background (`onMessageOpenedApp`).
  void _listenMessages() {
    _onMessageSub?.cancel();
    _onMessageSub = FirebaseMessaging.onMessage.listen(_handleForegroundMessage);

    _onMessageOpenedSub?.cancel();
    _onMessageOpenedSub =
        FirebaseMessaging.onMessageOpenedApp.listen(_handleMessageNavigation);
  }

  /// 5) Tangani pesan saat aplikasi dibuka dari keadaan Terminated.
  Future<void> _handleInitialMessage() async {
    final initialMessage = await _messaging.getInitialMessage();
    if (initialMessage != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _handleMessageNavigation(initialMessage);
      });
    }
  }

  /// 6) Tangani tap pada notifikasi interaktif native Android (background/terminated).
  Future<void> _initInteractiveTapBridge() async {
    try {
      _interactiveChannel.setMethodCallHandler((call) async {
        if (call.method == 'onNotificationTap' && call.arguments is Map) {
          final raw = Map<String, dynamic>.from(call.arguments as Map);
          _handleMessageNavigation(RemoteMessage(data: raw));
        }
      });

      final initialTap = await _interactiveChannel
          .invokeMapMethod<String, dynamic>('getInitialTapData');
      if (initialTap != null && initialTap.isNotEmpty) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _handleMessageNavigation(RemoteMessage(data: initialTap));
        });
      }
    } catch (e) {
      AppLogger.log(
        'Bridge notifikasi interaktif dilewati',
        module: 'fcm',
        error: e,
      );
    }
  }

  /// Foreground: tampilkan in-app banner (SnackBar) + trigger sinkronisasi badge.
  void _handleForegroundMessage(RemoteMessage message) {
    incomingMessageSignal.value++;

    final context = navigatorKey.currentContext;
    if (context == null) return;

    final title = message.notification?.title ??
        message.data['title']?.toString() ??
        'Notifikasi MyTeam';
    final body = message.notification?.body ??
        message.data['body']?.toString() ??
        'Ada pembaruan terbaru pada tim Anda.';

    final messenger = ScaffoldMessenger.maybeOf(context);
    if (messenger == null) return;

    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppColors.primaryDark,
          duration: const Duration(seconds: 5),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                body,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: Colors.white, fontSize: 12),
              ),
            ],
          ),
          action: SnackBarAction(
            label: 'Lihat',
            textColor: const Color(0xFFA7F3D0),
            onPressed: () => _handleMessageNavigation(message),
          ),
        ),
      );
  }

  /// Navigasi ke layar tujuan MyTeam berdasarkan payload `message.data`.
  /// Kunci payload yang digunakan: `type`, `team_id`, `team_name`.
  /// (Menghindari kunci terlarang FCM seperti `from`, `notification`, `message_type`, `collapse_key`).
  void _handleMessageNavigation(RemoteMessage message) {
    final nav = navigatorKey.currentState;
    if (nav == null) return;

    final data = message.data;
    final type = data['type']?.toString().trim() ?? '';
    final teamId = data['team_id']?.toString().trim() ?? '';
    final teamName = data['team_name']?.toString().trim();

    switch (type) {
      case 'pengajuan_masuk':
        if (teamId.isNotEmpty) {
          nav.push(
            MaterialPageRoute(
              builder: (_) => TeamApplicationsScreen(
                idTim: teamId,
                teamName: teamName,
              ),
            ),
          );
          return;
        }
        break;
      case 'pengajuan_diterima':
      case 'lamaran_diterima':
      case 'pengajuan_ditolak':
      case 'lamaran_ditolak':
        final expectedStatus =
            (type == 'pengajuan_diterima' || type == 'lamaran_diterima')
                ? 'diterima'
                : 'ditolak';
        nav.push(
          MaterialPageRoute(
            builder: (_) => MyApplicationsScreen(
              highlightTeamId: teamId.isNotEmpty ? teamId : null,
              highlightTeamName: teamName,
              highlightStatus: expectedStatus,
            ),
          ),
        );
        return;
      case 'undangan_masuk':
      case 'undangan_tim':
        nav.push(
          MaterialPageRoute(
            builder: (_) => StatusHubScreen(
              initialSubTab: 1,
              standalone: true,
              highlightTeamId: teamId.isNotEmpty ? teamId : null,
              highlightTeamName: teamName,
            ),
          ),
        );
        return;
      case 'respon_undangan':
        nav.push(
          MaterialPageRoute(
            builder: (_) => StatusHubScreen(
              initialSubTab: 0,
              standalone: true,
              highlightTeamId: teamId.isNotEmpty ? teamId : null,
              highlightTeamName: teamName,
            ),
          ),
        );
        return;
      case 'riwayat_diri_diperbarui':
        nav.pushNamed(AppRouter.profile);
        return;
      case 'detail_tim':
        if (teamId.isNotEmpty) {
          nav.push(
            MaterialPageRoute(
              builder: (_) => TeamFeedDetailScreen(idTim: teamId),
            ),
          );
          return;
        }
        break;
    }

    // Fallback: buka Pusat Notifikasi atau halaman beranda
    final context = navigatorKey.currentContext;
    if (context != null) {
      NotificationsModal.show(context);
    } else {
      nav.pushNamed(AppRouter.home);
    }
  }

  void dispose() {
    _registrationSub?.cancel();
    _onMessageSub?.cancel();
    _onMessageOpenedSub?.cancel();
    installationId.dispose();
    authorizationStatus.dispose();
    incomingMessageSignal.dispose();
    isDeviceSynced.dispose();
  }
}
