import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/clay_widgets.dart';
import '../../../routing/app_router.dart';

/// Halaman Welcome / Onboarding MyTeam — mengikuti desain Stitch ("MyTeam — Welcome")
class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  final PageController _pageCtrl = PageController();
  int _currentPage = 0;

  static const _slides = [
    (
      title: 'Temukan Tim, Wujudkan Kolaborasi',
      subtitle:
          'Cari tim lomba, penelitian, dan proyek sesuai minat dan keahlianmu di Universitas Andalas.',
    ),
    (
      title: 'Jangkau Talenta Terbaik Kampus',
      subtitle:
          'Temukan mahasiswa lintas jurusan dengan keahlian dan rekam jejak yang tepat untuk timmu.',
    ),
    (
      title: 'Kelola Rekrutmen & Portofolio',
      subtitle:
          'Pantau pengajuan masuk, terima undangan tim, dan lengkapi profil akademikmu dalam satu aplikasi.',
    ),
  ];

  @override
  void dispose() {
    _pageCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: ClayBackground(
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 448),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Top: Large rounded clay card containing 3D illustration
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: ClayCard(
                        borderRadius: 28,
                        padding: const EdgeInsets.all(16),
                        child: AspectRatio(
                          aspectRatio: 1,
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(20),
                            child: Container(
                              color: AppColors.surfaceCard,
                              child: Image.asset(
                                'assets/images/welcome_illustration.png',
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) =>
                                    Center(
                                  child: Image.asset(
                                    'assets/images/logo-MyTeam.png',
                                    width: 140,
                                    height: 140,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),

                    // Middle: Swipeable heading, subtitle, and page indicator dots
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Expanded(
                            child: PageView.builder(
                              controller: _pageCtrl,
                              itemCount: _slides.length,
                              onPageChanged: (index) =>
                                  setState(() => _currentPage = index),
                              itemBuilder: (context, index) {
                                final slide = _slides[index];
                                return Center(
                                  child: SingleChildScrollView(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 4,
                                      vertical: 8,
                                    ),
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Text(
                                          slide.title,
                                          textAlign: TextAlign.center,
                                          style: AppTextStyles.displayLgMobile,
                                        ),
                                        const SizedBox(height: 12),
                                        Text(
                                          slide.subtitle,
                                          textAlign: TextAlign.center,
                                          style: AppTextStyles.bodyMd.copyWith(
                                            color: AppColors.onSurfaceVariant,
                                          ),
                                          maxLines: 3,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                          const SizedBox(height: 8),
                          // Page indicator dots
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: List.generate(_slides.length, (i) {
                              final active = _currentPage == i;
                              return GestureDetector(
                                onTap: () => _pageCtrl.animateToPage(
                                  i,
                                  duration: const Duration(milliseconds: 280),
                                  curve: Curves.easeOutCubic,
                                ),
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 220),
                                  margin:
                                      const EdgeInsets.symmetric(horizontal: 4),
                                  width: active ? 24 : 8,
                                  height: 8,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(999),
                                    color: active ? null : AppColors.outline,
                                    gradient: active
                                        ? const LinearGradient(
                                            begin: Alignment.topLeft,
                                            end: Alignment.bottomRight,
                                            colors: [
                                              Color(0xFF60A5FA),
                                              AppColors.primaryMid,
                                            ],
                                          )
                                        : null,
                                    boxShadow: active
                                        ? [
                                            BoxShadow(
                                              color: AppColors.primary
                                                  .withValues(alpha: 0.35),
                                              blurRadius: 10,
                                              offset: const Offset(0, 4),
                                            ),
                                          ]
                                        : null,
                                  ),
                                ),
                              );
                            }),
                          ),
                          const SizedBox(height: 20),
                        ],
                      ),
                    ),

                    // Bottom: Two side-by-side clay pill buttons (Masuk & Daftar)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        children: [
                          Expanded(
                            child: ClayButton(
                              label: 'Masuk',
                              variant: ClayButtonVariant.secondary,
                              onPressed: () =>
                                  Navigator.pushNamed(context, AppRouter.login),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: ClayButton(
                              label: 'Daftar',
                              variant: ClayButtonVariant.primary,
                              onPressed: () => Navigator.pushNamed(
                                  context, AppRouter.register),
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
    );
  }
}
