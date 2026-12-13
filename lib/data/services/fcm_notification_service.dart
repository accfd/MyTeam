import 'dart:async';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../firebase_options.dart';
import '../../routing/app_router.dart';
import '../../ui/notifications/widgets/notifications_modal.dart';
import '../../ui/team_feed/widgets/home_feed_screen.dart';
import '../../ui/team_feed/widgets/team_applications_screen.dart';
import '../../ui/team_feed/widgets/team_feed_detail_screen.dart';
import '../../utils/app_logger.dart';
import '../../utils/result.dart';
import 'local_storage_service.dart';
import 'notification_service.dart';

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

  final ValueNotifier<int> incomingMessageSignal = ValueNotifier<int>(0);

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

  void attachBackendSync({
    required NotificationService notificationService,
    required LocalStorageService storageService,
  }) {
    _notificationApiService = notificationService;
    _storageService = storageService;
    unawaited(syncDeviceRegistration());
  }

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

  void _listenMessages() {
    _onMessageSub?.cancel();
    _onMessageSub = FirebaseMessaging.onMessage.listen(_handleForegroundMessage);

    _onMessageOpenedSub?.cancel();
    _onMessageOpenedSub =
        FirebaseMessaging.onMessageOpenedApp.listen(_handleMessageNavigation);
  }

  Future<void> _handleInitialMessage() async {
    final initialMessage = await _messaging.getInitialMessage();
    if (initialMessage != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _handleMessageNavigation(initialMessage);
      });
    }
  }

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

  Future<void> _handleForegroundMessage(RemoteMessage message) async {
    incomingMessageSignal.value++;

    // Untuk payload interactive=true, MyTeamFcmActionReceiver.kt sudah menampilkan
    // notifikasi interaktif (Terima/Tolak) di bar atas HP secara langsung.
    if (message.data['interactive']?.toString() == 'true') return;

    final title = message.notification?.title ??
        message.data['title']?.toString() ??
        'Notifikasi MyTeam';
    final body = message.notification?.body ??
        message.data['body']?.toString() ??
        'Ada pembaruan terbaru pada tim Anda.';

    try {
      await _interactiveChannel.invokeMethod('showForegroundNotification', {
        'title': title,
        'body': body,
        'type': message.data['type']?.toString() ?? '',
        'team_id': message.data['team_id']?.toString() ?? '',
        'team_name': message.data['team_name']?.toString() ?? '',
        'application_id': message.data['application_id']?.toString() ?? '',
        'invitation_id': message.data['invitation_id']?.toString() ?? '',
      });
    } catch (e) {
      AppLogger.log(
        'Gagal menampilkan heads-up notification foreground',
        module: 'fcm',
        error: e,
      );
    }
  }

  void _handleMessageNavigation(RemoteMessage message) {
    final nav = navigatorKey.currentState;
    if (nav == null) return;

    final data = message.data;
    final type = data['type']?.toString().trim() ?? '';
    final teamId = data['team_id']?.toString().trim() ?? '';
    final teamName = data['team_name']?.toString().trim();
    final applicationId = data['application_id']?.toString().trim();
    final invitationId = data['invitation_id']?.toString().trim();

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
        HomeScreen.navigateToTab(
          nav,
          HomeTabTarget(
            tabIndex: 2,
            teamRoleFilter: 'Diikuti',
            teamStatusFilter: 'Semua',
            highlightTeamId: teamId.isNotEmpty ? teamId : null,
            highlightTeamName: teamName,
            highlightApplicationId:
                (applicationId != null && applicationId.isNotEmpty)
                    ? applicationId
                    : null,
          ),
        );
        return;
      case 'undangan_masuk':
      case 'undangan_tim':
        HomeScreen.navigateToTab(
          nav,
          HomeTabTarget(
            tabIndex: 3,
            statusSubTab: 1,
            highlightTeamId: teamId.isNotEmpty ? teamId : null,
            highlightTeamName: teamName,
            highlightInvitationId:
                (invitationId != null && invitationId.isNotEmpty)
                    ? invitationId
                    : null,
          ),
        );
        return;
      case 'undangan_diterima':
      case 'undangan_ditolak':
      case 'respon_undangan':
        HomeScreen.navigateToTab(
          nav,
          HomeTabTarget(
            tabIndex: 3,
            statusSubTab: 0,
            highlightTeamId: teamId.isNotEmpty ? teamId : null,
            highlightTeamName: teamName,
            highlightInvitationId:
                (invitationId != null && invitationId.isNotEmpty)
                    ? invitationId
                    : null,
          ),
        );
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
