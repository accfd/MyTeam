import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'ui/core/theme/app_theme.dart';
import 'data/services/local_notification_service.dart';
import 'data/services/storage_service.dart';
import 'data/repositories/application_repository.dart';
import 'data/repositories/auth_repository.dart';
import 'data/repositories/notification_repository.dart';
import 'data/repositories/profile_repository.dart';
import 'data/repositories/talent_repository.dart';
import 'data/repositories/team_repository.dart';
import 'data/services/api_client.dart';
import 'data/services/auth_service.dart';
import 'data/services/local_storage_service.dart';
import 'data/services/notification_service.dart';
import 'data/services/team_service.dart';
import 'routing/app_router.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await LocalNotificationService.init();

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
        // 1. Services (stateless)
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
          create: (context) =>
              NotificationService(context.read<DataApiClient>()),
        ),

        // 2. Repositories (SSOT + Cache)
        Provider<AuthRepository>(
          create: (context) => AuthRepositoryRemote(
            authService: context.read<AuthService>(),
            storageService: context.read<LocalStorageService>(),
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
      child: MyTeamApp(isLoggedIn: isLoggedIn),
    ),
  );
}

class MyTeamApp extends StatelessWidget {
  final bool isLoggedIn;

  const MyTeamApp({super.key, required this.isLoggedIn});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MyTeam',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      initialRoute: AppRouter.splash,
      routes: AppRouter.routes,
    );
  }
}
