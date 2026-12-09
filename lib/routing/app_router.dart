import 'package:flutter/material.dart';
import '../ui/auth/widgets/login_screen.dart';
import '../ui/auth/widgets/register_screen.dart';
import '../ui/auth/widgets/splash_screen.dart';
import '../ui/auth/widgets/welcome_screen.dart';
import '../ui/profile/widgets/profile_screen.dart';
import '../ui/team_feed/widgets/home_feed_screen.dart';
import '../ui/team_management/widgets/team_management_screen.dart';

/// Konfigurasi routing terpusat MyTeam.
class AppRouter {
  static const String splash = '/splash';
  static const String welcome = '/welcome';
  static const String login = '/login';
  static const String register = '/register';
  static const String home = '/home';
  static const String profile = '/profile';
  static const String teamManagement = '/team-management';

  static Map<String, WidgetBuilder> get routes => {
        splash: (_) => const SplashScreen(),
        welcome: (_) => const WelcomeScreen(),
        login: (_) => const LoginScreen(),
        register: (_) => const RegisterScreen(),
        home: (_) => const HomeScreen(),
        profile: (_) => const ProfileScreen(),
        teamManagement: (_) => const TeamManagementScreen(),
      };
}
