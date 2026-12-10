import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../data/services/fcm_notification_service.dart';
import '../../../data/services/storage_service.dart';
import '../../../routing/app_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/clay_widgets.dart';

/// Splash Screen — MyTeam Claymorphism
/// Mengecek status sesi login lalu mengarahkan ke Beranda atau Welcome Screen.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fadeAnim;
  late final Animation<double> _scaleAnim;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );

    _fadeAnim = CurvedAnimation(parent: _controller, curve: Curves.easeOut);
    _scaleAnim = Tween<double>(begin: 0.88, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutBack),
    );

    _controller.forward();
    _checkSessionAndNavigate();
  }

  Future<void> _checkSessionAndNavigate() async {
    await Future.delayed(const Duration(milliseconds: 1600));
    final loggedIn = await StorageService.isLoggedIn();
    if (!mounted) return;
    if (loggedIn) {
      try {
        unawaited(
          context.read<FcmNotificationService?>()?.syncDeviceRegistration(),
        );
      } catch (_) {}
    }
    Navigator.of(context).pushReplacementNamed(
      loggedIn ? AppRouter.home : AppRouter.welcome,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: ClayBackground(
        child: SafeArea(
          child: Center(
            child: FadeTransition(
              opacity: _fadeAnim,
              child: ScaleTransition(
                scale: _scaleAnim,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 36),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Logo card dengan dekorasi bola 3D Claymorphism
                      Stack(
                        clipBehavior: Clip.none,
                        alignment: Alignment.center,
                        children: [
                          const Positioned(
                            top: -22,
                            left: -26,
                            child: ClayOrb(size: 56),
                          ),
                          const Positioned(
                            top: -14,
                            right: -20,
                            child: ClayOrb(size: 38, isGold: true),
                          ),
                          const Positioned(
                            bottom: -16,
                            left: -18,
                            child: ClayOrb(size: 30, isGold: true),
                          ),
                          const Positioned(
                            bottom: -20,
                            right: -24,
                            child: ClayOrb(
                              size: 46,
                              borderRadius: 16,
                              rotationAngle: 0.24,
                            ),
                          ),
                          ClayCard(
                            borderRadius: 36,
                            padding: const EdgeInsets.all(14),
                            gradient: const LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [Colors.white, Colors.white],
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(24),
                              child: Image.asset(
                                'assets/images/logo-MyTeam.png',
                                width: 132,
                                height: 132,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) =>
                                    const SizedBox(
                                  width: 132,
                                  height: 132,
                                  child: Icon(
                                    Icons.groups_rounded,
                                    color: AppColors.primary,
                                    size: 76,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 28),
                      Text(
                        'MyTeam',
                        style: AppTextStyles.displayLg.copyWith(
                          color: AppColors.primary,
                          letterSpacing: -0.6,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Pencarian dan Pembentukan Tim\nMahasiswa Universitas Andalas',
                        textAlign: TextAlign.center,
                        style: AppTextStyles.bodyMd.copyWith(
                          color: AppColors.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 22),
                      ClayInsetBox(
                        borderRadius: 999,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.auto_awesome_rounded,
                              size: 16,
                              color: AppColors.secondary,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Universitas Andalas',
                              style: AppTextStyles.labelSm.copyWith(
                                color: AppColors.primary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
