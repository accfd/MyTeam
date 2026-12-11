import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'data/repositories/application_repository.dart';
import 'data/repositories/auth_repository.dart';
import 'data/repositories/notification_repository.dart';
import 'data/repositories/profile_repository.dart';
import 'data/repositories/talent_repository.dart';
import 'data/repositories/team_repository.dart';
import 'data/services/api_client.dart';
import 'data/services/auth_service.dart';
import 'data/services/fcm_notification_service.dart';
import 'data/services/local_storage_service.dart';
import 'data/services/notification_service.dart';
import 'data/services/storage_service.dart';
import 'data/services/team_service.dart';
import 'firebase_options.dart';
import 'routing/app_router.dart';
import 'ui/core/theme/app_theme.dart';
import 'ui/core/widgets/offline_status_banner.dart';
import 'utils/app_logger.dart';

final GlobalKey<NavigatorState> appNavigatorKey = GlobalKey<NavigatorState>();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  FcmNotificationService? fcmService;
  if (!kIsWeb) {
    try {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
      // Wajib didaftarkan SETELAH Firebase.initializeApp() dan SEBELUM runApp()
      FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

      fcmService = FcmNotificationService(navigatorKey: appNavigatorKey);
      await fcmService.init();
    } catch (e, st) {
      AppLogger.log(
        'Firebase belum siap (jalankan flutterfire configure --platforms=android)',
        module: 'fcm',
        error: e,
        stackTrace: st,
      );
    }
  }

  // Lock orientasi ke portrait
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Cek status sesi (apakah sudah login)
  final bool isLoggedIn = await StorageService.isLoggedIn();

  runApp(
    MultiProvider(
      providers: [
        // 1. Services (stateless / platform)
        Provider<FcmNotificationService?>(
          create: (_) => fcmService,
          dispose: (_, service) => service?.dispose(),
        ),
        Provider<LocalStorageService>(
          create: (_) => const LocalStorageService(),
        ),
        Provider<DataApiClient>(
          create: (context) => DataApiClient(
            storageService: context.read<LocalStorageService>(),
          ),
          dispose: (_, client) => client.dispose(),
        ),
        Provider<AuthService>(
          create: (context) => AuthService(context.read<DataApiClient>()),
        ),
        Provider<TeamService>(
          create: (context) => TeamService(context.read<DataApiClient>()),
        ),
        Provider<NotificationService>(
          lazy: false,
          create: (context) {
            final service = NotificationService(context.read<DataApiClient>());
            fcmService?.attachBackendSync(
              notificationService: service,
              storageService: context.read<LocalStorageService>(),
            );
            return service;
          },
        ),

        // 2. Repositories (SSOT + Cache)
        Provider<AuthRepository>(
          create: (context) => AuthRepositoryRemote(
            authService: context.read<AuthService>(),
            storageService: context.read<LocalStorageService>(),
            fcmService: context.read<FcmNotificationService?>(),
          ),
        ),
        Provider<TeamRepository>(
          create: (context) => TeamRepositoryRemote(
            teamService: context.read<TeamService>(),
          ),
        ),
        Provider<NotificationRepository>(
          create: (context) => NotificationRepositoryRemote(
            notificationService: context.read<NotificationService>(),
          ),
        ),
        Provider<ProfileRepository>(
          create: (context) => ProfileRepositoryRemote(
            apiClient: context.read<DataApiClient>(),
          ),
        ),
        Provider<ApplicationRepository>(
          create: (context) => ApplicationRepositoryRemote(
            apiClient: context.read<DataApiClient>(),
          ),
        ),
        Provider<TalentRepository>(
          create: (context) => TalentRepositoryRemote(
            apiClient: context.read<DataApiClient>(),
          ),
        ),
      ],
      child: MyTeamApp(
        isLoggedIn: isLoggedIn,
        navigatorKey: appNavigatorKey,
      ),
    ),
  );
}

class MyTeamApp extends StatelessWidget {
  final bool isLoggedIn;
  final GlobalKey<NavigatorState>? navigatorKey;

  const MyTeamApp({
    super.key,
    required this.isLoggedIn,
    this.navigatorKey,
  });

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MyTeam',
      navigatorKey: navigatorKey,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      initialRoute: AppRouter.splash,
      routes: AppRouter.routes,
      builder: (context, child) {
        return Stack(
          children: [
            ?child,
            const Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: OfflineStatusBanner(),
            ),
          ],
        );
      },
    );
  }
}
