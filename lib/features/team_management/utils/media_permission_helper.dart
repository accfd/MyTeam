import 'dart:io' show Platform;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';

/// Helper pengecekan izin OS (Kamera & Penyimpanan) serta pemilih sumber unggahan
class MediaPermissionHelper {
  static bool get _isMobilePlatform =>
      !kIsWeb && (Platform.isAndroid || Platform.isIOS);

  /// Memastikan izin akses kamera OS diizinkan sebelum membuka kamera.
  static Future<bool> ensureCameraPermission(BuildContext context) async {
    if (!_isMobilePlatform) return true;

    var status = await Permission.camera.status;
    if (status.isGranted || status.isLimited) return true;

    status = await Permission.camera.request();
    if (status.isGranted || status.isLimited) return true;

    if (!context.mounted) return false;
    if (status.isPermanentlyDenied) {
      await _showSettingsDialog(
        context,
        title: 'Izin Kamera Diperlukan',
        message:
            'Akses kamera ditolak secara permanen. Aktifkan izin Kamera di Pengaturan aplikasi agar Anda dapat mengambil foto langsung.',
      );
    } else {
      _showDeniedSnackBar(
        context,
        'Izin kamera diperlukan untuk mengambil foto dokumen tim.',
      );
    }
    return false;
  }

  /// Memastikan izin akses penyimpanan / galeri OS diizinkan sebelum memilih file.
  static Future<bool> ensureStoragePermission(BuildContext context) async {
    if (!_isMobilePlatform) return true;

    var photosStatus = await Permission.photos.status;
    var storageStatus = await Permission.storage.status;
    if (photosStatus.isGranted ||
        photosStatus.isLimited ||
        storageStatus.isGranted) {
      return true;
    }

    photosStatus = await Permission.photos.request();
    if (photosStatus.isGranted || photosStatus.isLimited) return true;

    storageStatus = await Permission.storage.request();
    if (storageStatus.isGranted) return true;

    if (!context.mounted) return false;
    if (photosStatus.isPermanentlyDenied || storageStatus.isPermanentlyDenied) {
      await _showSettingsDialog(
        context,
        title: 'Izin Penyimpanan Diperlukan',
        message:
            'Akses penyimpanan/galeri ditolak secara permanen. Aktifkan izin Foto/Penyimpanan di Pengaturan aplikasi untuk mengunggah dokumen.',
      );
    } else {
      _showDeniedSnackBar(
        context,
        'Izin penyimpanan diperlukan untuk memilih file dari perangkat Anda.',
      );
    }
    return false;
  }

  /// Menampilkan bottom sheet pilihan sumber unggahan: Kamera atau File/Galeri.
  static Future<String?> showUploadSourceSheet(BuildContext context) {
    return showModalBottomSheet<String>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        decoration: const BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 14),
                  decoration: BoxDecoration(
                    color: AppColors.border,
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
              ),
              Text(
                'Pilih Sumber Dokumen',
                style: AppTextStyles.titleMd.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Ambil foto poster langsung atau pilih berkas dari penyimpanan HP.',
                style: AppTextStyles.bodySm.copyWith(color: AppColors.textMuted),
              ),
              const SizedBox(height: 14),
              _SourceOptionTile(
                icon: Icons.camera_alt_rounded,
                title: 'Ambil Foto (Kamera)',
                subtitle: 'Foto poster atau dokumen langsung dari kamera',
                onTap: () => Navigator.pop(ctx, 'camera'),
              ),
              const SizedBox(height: 10),
              _SourceOptionTile(
                icon: Icons.folder_open_rounded,
                title: 'Pilih dari Penyimpanan / Galeri',
                subtitle: 'Format PDF, JPG, atau PNG (Maks. 10 MB)',
                onTap: () => Navigator.pop(ctx, 'file'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static void _showDeniedSnackBar(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppColors.statusDangerText,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  static Future<void> _showSettingsDialog(
    BuildContext context, {
    required String title,
    required String message,
  }) async {
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(title, style: AppTextStyles.headlineMd),
        content: Text(message, style: AppTextStyles.bodyMd),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              openAppSettings();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
            ),
            child: const Text('Buka Pengaturan'),
          ),
        ],
      ),
    );
  }
}

class _SourceOptionTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _SourceOptionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.background,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: AppColors.primarySoft,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: AppColors.primary, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: AppTextStyles.titleMd.copyWith(fontSize: 14),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: AppTextStyles.bodySm.copyWith(
                        color: AppColors.textMuted,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                color: AppColors.textMuted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
