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

/// Halaman Registrasi Akun Mahasiswa Khusus UNAND — mengikuti desain Stitch ("MyTeam — Register")
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _nimCtrl = TextEditingController();
  final _namaCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _confirmPassCtrl = TextEditingController();
  final _viewModel = AuthViewModel();

  bool _obscurePass = true;
  bool _obscureConfirm = true;

  @override
  void initState() {
    super.initState();
    _emailCtrl.addListener(_extractNimFromEmail);
  }

  void _extractNimFromEmail() {
    final text = _emailCtrl.text.trim();
    final match = RegExp(r'(\d{10})').firstMatch(text);
    if (match != null) {
      final extractedNim = match.group(1)!;
      if (_nimCtrl.text != extractedNim) {
        setState(() {
          _nimCtrl.text = extractedNim;
        });
      }
    } else if (text.isEmpty && _nimCtrl.text.isNotEmpty) {
      setState(() {
        _nimCtrl.text = '';
      });
    }
  }

  @override
  void dispose() {
    _emailCtrl.removeListener(_extractNimFromEmail);
    _emailCtrl.dispose();
    _nimCtrl.dispose();
    _namaCtrl.dispose();
    _passCtrl.dispose();
    _confirmPassCtrl.dispose();
    _viewModel.dispose();
    super.dispose();
  }

  Future<void> _handleRegister() async {
    if (!_formKey.currentState!.validate()) return;
    if (_passCtrl.text != _confirmPassCtrl.text) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Konfirmasi kata sandi tidak cocok!'),
          backgroundColor: AppColors.dangerEnd,
        ),
      );
      return;
    }

    final success = await _viewModel.register(
      nim: _nimCtrl.text.trim(),
      namaPengguna: _namaCtrl.text.trim(),
      email: _emailCtrl.text.trim(),
      kataSandi: _passCtrl.text,
      kataSandiKonfirmasi: _confirmPassCtrl.text,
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
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Registrasi berhasil! Selamat datang di MyTeam.'),
        ),
      );
      Navigator.pushNamedAndRemoveUntil(context, AppRouter.home, (_) => false);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_viewModel.errorMessage ?? 'Registrasi gagal'),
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
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    // 3D decorative clay spheres behind the card
                    const Positioned(
                      top: -32,
                      left: -24,
                      child: ClayOrb(size: 96),
                    ),
                    const Positioned(
                      top: -20,
                      right: 8,
                      child: ClayOrb(size: 64, isGold: true),
                    ),
                    const Positioned(
                      bottom: -28,
                      left: -16,
                      child: ClayOrb(size: 80, isGold: true),
                    ),
                    const Positioned(
                      bottom: -20,
                      right: -12,
                      child: ClayOrb(
                        size: 56,
                        borderRadius: 20,
                        rotationAngle: 0.21,
                      ),
                    ),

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
                              'Buat Akun',
                              style: AppTextStyles.headlineLg,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Daftar dengan NIM mahasiswa Unand',
                              style: AppTextStyles.bodyMd.copyWith(
                                color: AppColors.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(height: 18),

                            // 1. Email Resmi UNAND
                            AuthTextField(
                              hint: 'Email Resmi UNAND',
                              controller: _emailCtrl,
                              prefixIcon: Icons.mail_outline_rounded,
                              validator: Validators.validateUnandEmail,
                              keyboardType: TextInputType.emailAddress,
                            ),
                            const SizedBox(height: 12),

                            // 2. Nama Lengkap
                            AuthTextField(
                              hint: 'Nama Lengkap',
                              controller: _namaCtrl,
                              prefixIcon: Icons.person_outline_rounded,
                              validator: (v) =>
                                  Validators.validateRequired(v, 'Nama lengkap'),
                            ),
                            const SizedBox(height: 12),

                            // 3. NIM (otomatis terisi dari email)
                            AuthTextField(
                              hint: 'NIM',
                              controller: _nimCtrl,
                              prefixIcon: Icons.badge_outlined,
                              readOnly: true,
                              validator: Validators.validateNim,
                              keyboardType: TextInputType.number,
                            ),
                            const SizedBox(height: 12),

                            // 4. Kata Sandi
                            AuthTextField(
                              hint: 'Kata Sandi',
                              controller: _passCtrl,
                              prefixIcon: Icons.lock_outline_rounded,
                              isPassword: true,
                              obscureText: _obscurePass,
                              onToggleVisibility: () =>
                                  setState(() => _obscurePass = !_obscurePass),
                              validator: (v) => (v == null || v.length < 6)
                                  ? 'Kata sandi minimal 6 karakter'
                                  : null,
                            ),
                            const SizedBox(height: 12),

                            // 5. Konfirmasi Kata Sandi
                            AuthTextField(
                              hint: 'Konfirmasi Kata Sandi',
                              controller: _confirmPassCtrl,
                              prefixIcon: Icons.lock_outline_rounded,
                              isPassword: true,
                              obscureText: _obscureConfirm,
                              onToggleVisibility: () => setState(
                                  () => _obscureConfirm = !_obscureConfirm),
                              validator: (v) => (v == null || v.isEmpty)
                                  ? 'Konfirmasi kata sandi wajib diisi'
                                  : null,
                            ),
                            const SizedBox(height: 20),

                            ListenableBuilder(
                              listenable: _viewModel,
                              builder: (context, _) => ClayButton(
                                label: 'Daftar',
                                isLoading: _viewModel.isLoading,
                                onPressed: _handleRegister,
                              ),
                            ),
                            const SizedBox(height: 16),

                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  'Sudah punya akun?',
                                  style: AppTextStyles.bodyMd.copyWith(
                                    color: AppColors.onSurfaceVariant,
                                  ),
                                ),
                                const SizedBox(width: 4),
                                GestureDetector(
                                  onTap: () => Navigator.pushReplacementNamed(
                                    context,
                                    AppRouter.login,
                                  ),
                                  child: Text(
                                    'Masuk',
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
