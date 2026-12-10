import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../data/services/fcm_notification_service.dart';
import '../../../routing/app_router.dart';
import '../../../utils/validators.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/clay_widgets.dart';
import '../view_models/auth_viewmodel.dart';
import 'auth_text_field.dart';

/// Halaman Masuk / Login Akun Mahasiswa UNAND — mengikuti desain Stitch ("MyTeam — Login")
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _identifierCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _viewModel = AuthViewModel();
  bool _obscurePass = true;

  @override
  void dispose() {
    _identifierCtrl.dispose();
    _passCtrl.dispose();
    _viewModel.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    if (!_formKey.currentState!.validate()) return;

    final success = await _viewModel.login(
      _identifierCtrl.text.trim(),
      _passCtrl.text,
    );

    if (!mounted) return;
    if (success) {
      try {
        unawaited(
          context.read<FcmNotificationService?>()?.syncDeviceRegistration(
                force: true,
              ),
        );
      } catch (_) {}
      Navigator.pushNamedAndRemoveUntil(context, AppRouter.home, (_) => false);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _viewModel.errorMessage ??
                'Login gagal. Periksa NIM/Email dan kata sandi.',
          ),
          backgroundColor: AppColors.dangerEnd,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: ClayBackground(
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    // 3D decorative clay spheres behind the card (exact Stitch layout)
                    const Positioned(
                      top: -40,
                      left: -24,
                      child: ClayOrb(size: 96),
                    ),
                    const Positioned(
                      top: -24,
                      right: 8,
                      child: ClayOrb(size: 64, isGold: true),
                    ),
                    const Positioned(
                      bottom: -32,
                      left: -16,
                      child: ClayOrb(size: 80, isGold: true),
                    ),
                    const Positioned(
                      bottom: -24,
                      right: -12,
                      child: ClayOrb(
                        size: 56,
                        borderRadius: 20,
                        rotationAngle: 0.21,
                      ),
                    ),

                    // Main elevated clay card
                    ClayCard(
                      borderRadius: 28,
                      padding: const EdgeInsets.all(24),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'Masuk',
                              style: AppTextStyles.headlineLg,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Gunakan NIM dan kata sandi akunmu',
                              style: AppTextStyles.bodyMd.copyWith(
                                color: AppColors.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(height: 24),

                            // Input 1: NIM
                            AuthTextField(
                              hint: 'NIM',
                              controller: _identifierCtrl,
                              prefixIcon: Icons.badge_outlined,
                              validator: Validators.validateNimOrEmail,
                              keyboardType: TextInputType.emailAddress,
                            ),
                            const SizedBox(height: 16),

                            // Input 2: Kata Sandi
                            AuthTextField(
                              hint: 'Kata Sandi',
                              controller: _passCtrl,
                              prefixIcon: Icons.lock_outline_rounded,
                              isPassword: true,
                              obscureText: _obscurePass,
                              onToggleVisibility: () =>
                                  setState(() => _obscurePass = !_obscurePass),
                              validator: (v) => (v == null || v.isEmpty)
                                  ? 'Kata sandi wajib diisi'
                                  : null,
                            ),
                            const SizedBox(height: 20),

                            // Primary navy gradient pill button
                            ListenableBuilder(
                              listenable: _viewModel,
                              builder: (context, _) => ClayButton(
                                label: 'Masuk',
                                isLoading: _viewModel.isLoading,
                                onPressed: _handleLogin,
                              ),
                            ),
                            const SizedBox(height: 20),

                            // Footer link
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  'Belum punya akun?',
                                  style: AppTextStyles.bodyMd.copyWith(
                                    color: AppColors.onSurfaceVariant,
                                  ),
                                ),
                                const SizedBox(width: 4),
                                GestureDetector(
                                  onTap: () => Navigator.pushNamed(
                                    context,
                                    AppRouter.register,
                                  ),
                                  child: Text(
                                    'Daftar',
                                    style: AppTextStyles.labelMd.copyWith(
                                      color: AppColors.primary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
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
