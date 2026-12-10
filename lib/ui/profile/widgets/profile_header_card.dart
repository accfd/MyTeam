import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/clay_widgets.dart';
import '../../../config/app_config.dart';
import '../../../data/model/auth_user_model.dart';

/// Kartu Ringkasan Profil Mahasiswa — Stitch "MyTeam — Profil Saya" (FR-01)
class ProfileHeaderCard extends StatelessWidget {
  final AuthUserModel user;
  final VoidCallback? onGantiFoto;
  final VoidCallback? onSettings;

  const ProfileHeaderCard({
    super.key,
    required this.user,
    this.onGantiFoto,
    this.onSettings,
  });

  String? _resolveAvatarSource(String? foto) {
    if (foto == null || foto.trim().isEmpty) return null;
    final trimmed = foto.trim();
    if (trimmed.startsWith('assets/')) return trimmed;
    if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
      return trimmed;
    }
    if (trimmed.startsWith('profiles/') || trimmed.startsWith('storage/')) {
      final cleanPath =
          trimmed.startsWith('storage/') ? trimmed : 'storage/$trimmed';
      final rootUrl = AppConfig.baseUrl.replaceAll('/api/v1', '');
      return '$rootUrl/$cleanPath';
    }
    return null;
  }

  Widget _buildAvatarFallback(String initial) {
    return Center(
      child: Text(
        initial,
        style: AppTextStyles.headlineMd.copyWith(
          color: AppColors.primary,
        ),
      ),
    );
  }

  Widget _buildAvatarContent(String? resolvedSource, String initial) {
    if (resolvedSource == null) return _buildAvatarFallback(initial);
    if (resolvedSource.startsWith('assets/')) {
      return ClipOval(
        child: Image.asset(
          resolvedSource,
          width: 64,
          height: 64,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => _buildAvatarFallback(initial),
        ),
      );
    }
    return ClipOval(
      child: Image.network(
        resolvedSource,
        width: 64,
        height: 64,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => _buildAvatarFallback(initial),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final resolvedSource = _resolveAvatarSource(user.fotoProfil);
    final initial = user.namaPengguna.trim().isNotEmpty
        ? user.namaPengguna.trim()[0].toUpperCase()
        : '?';

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 14),
      child: ClayCard(
        padding: const EdgeInsets.all(16),
        borderRadius: 28,
        child: Row(
          children: [
            // Avatar + Camera Badge
            Stack(
              clipBehavior: Clip.none,
              children: [
                GestureDetector(
                  onTap: onGantiFoto,
                  child: Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.primaryContainer,
                      border: Border.all(color: Colors.white, width: 2.5),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primary.withValues(alpha: 0.14),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: _buildAvatarContent(resolvedSource, initial),
                  ),
                ),
                if (onGantiFoto != null)
                  Positioned(
                    bottom: -2,
                    right: -2,
                    child: GestureDetector(
                      onTap: onGantiFoto,
                      child: Container(
                        width: 24,
                        height: 24,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: const LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [AppColors.primaryStart, AppColors.primary],
                          ),
                          border: Border.all(color: Colors.white, width: 2),
                        ),
                        child: const Icon(
                          Icons.photo_camera_rounded,
                          size: 12,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(width: 14),

            // Name + NIM + Mahasiswa Aktif chip
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    user.namaPengguna,
                    style: AppTextStyles.titleMd,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'NIM: ${user.nim}',
                    style: AppTextStyles.labelSm.copyWith(
                      color: AppColors.onSurfaceVariant,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primaryContainer,
                      borderRadius: BorderRadius.circular(9999),
                    ),
                    child: Text(
                      'Mahasiswa Aktif',
                      style: AppTextStyles.labelSm.copyWith(
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            if (onSettings != null) ...[
              const SizedBox(width: 8),
              ClayIconButton(
                icon: Icons.settings_rounded,
                tooltip: 'Pengaturan profil',
                onPressed: onSettings,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
