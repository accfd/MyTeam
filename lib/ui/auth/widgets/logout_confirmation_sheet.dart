import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../data/services/fcm_notification_service.dart';
import '../../../data/services/legacy_auth_service.dart';
import '../../../data/services/storage_service.dart';
import '../../../routing/app_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/clay_widgets.dart';

/// Modal Bottom Sheet Konfirmasi Keluar Akun (MyTeam Claymorphism)
class LogoutConfirmationSheet extends StatefulWidget {
  final String? nama;
  final String? nim;

  const LogoutConfirmationSheet({
    super.key,
    this.nama,
    this.nim,
  });

  static Future<void> show(
    BuildContext context, {
    String? nama,
    String? nim,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => LogoutConfirmationSheet(nama: nama, nim: nim),
    );
  }

  @override
  State<LogoutConfirmationSheet> createState() =>
      _LogoutConfirmationSheetState();
}

class _LogoutConfirmationSheetState extends State<LogoutConfirmationSheet> {
  bool _isLoggingOut = false;
  String? _displayName;
  String? _displayNim;

  @override
  void initState() {
    super.initState();
    _displayName = widget.nama;
    _displayNim = widget.nim;
    if (_displayName == null || _displayNim == null) {
      _loadUserInfo();
    }
  }

  Future<void> _loadUserInfo() async {
    final nama = await StorageService.getNama();
    final nim = await StorageService.getNim();
    if (mounted) {
      setState(() {
        _displayName ??= nama;
        _displayNim ??= nim;
      });
    }
  }

  Future<void> _handleLogout() async {
    setState(() => _isLoggingOut = true);
    try {
      try {
        await context.read<FcmNotificationService?>()?.unregisterCurrentDevice();
      } catch (_) {}
      await AuthService.logout();
      if (!mounted) return;
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Anda telah berhasil keluar dari akun.'),
        ),
      );
      Navigator.pushNamedAndRemoveUntil(
        context,
        AppRouter.welcome,
        (route) => false,
      );
    } catch (e) {
      if (mounted) {
        setState(() => _isLoggingOut = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal keluar akun: $e'),
            backgroundColor: AppColors.dangerEnd,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return ClayBottomSheetContainer(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Clay3DBadgeIcon(
            icon: Icons.logout_rounded,
            isDanger: true,
            size: 68,
          ),
          const SizedBox(height: 16),
          Text(
            'Konfirmasi Keluar Akun',
            style: AppTextStyles.headlineMd,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            'Apakah Anda yakin ingin keluar dari aplikasi MyTeam? Seluruh sesi login pada perangkat ini akan dihapus.',
            style: AppTextStyles.bodyMd.copyWith(
              color: AppColors.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 18),
          if (_displayName != null || _displayNim != null)
            ClayInsetBox(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 18,
                    backgroundColor: AppColors.primaryContainer,
                    child: Text(
                      (_displayName != null && _displayName!.isNotEmpty)
                          ? _displayName![0].toUpperCase()
                          : 'M',
                      style: AppTextStyles.titleMd.copyWith(
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _displayName ?? 'Mahasiswa Universitas Andalas',
                          style: AppTextStyles.labelMd,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (_displayNim != null)
                          Text(
                            'NIM: $_displayNim',
                            style: AppTextStyles.labelSm.copyWith(
                              color: AppColors.textMuted,
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 22),
          Row(
            children: [
              Expanded(
                child: ClayButton(
                  label: 'Batal',
                  variant: ClayButtonVariant.secondary,
                  onPressed: _isLoggingOut ? null : () => Navigator.pop(context),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ClayButton(
                  label: _isLoggingOut ? 'Keluar...' : 'Ya, Keluar',
                  variant: ClayButtonVariant.danger,
                  isLoading: _isLoggingOut,
                  onPressed: _handleLogout,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
