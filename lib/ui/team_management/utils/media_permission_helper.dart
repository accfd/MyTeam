import 'dart:io' show File, Platform;
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../../data/model/platform_upload_file.dart';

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
    final isPermanent = Platform.isAndroid
        ? (photosStatus.isPermanentlyDenied &&
            storageStatus.isPermanentlyDenied)
        : photosStatus.isPermanentlyDenied;
    if (isPermanent) {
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

  /// Menampilkan bottom sheet pilihan sumber unggahan:
  /// - Poster: hanya foto (Kamera atau Galeri JPG/PNG/WEBP)
  /// - Panduan: hanya PDF atau foto langsung dari Kamera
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
                'Pilih Jenis & Sumber Dokumen',
                style: AppTextStyles.titleMd.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Poster hanya menerima foto (JPG/PNG/WEBP). Panduan hanya menerima file PDF atau foto kamera (maks. 5 MB).',
                style: AppTextStyles.bodySm.copyWith(color: AppColors.textMuted),
              ),
              const SizedBox(height: 14),
              _SourceOptionTile(
                icon: Icons.camera_alt_rounded,
                title: 'Poster Tim — Foto Kamera',
                subtitle: 'Ambil foto poster langsung dengan kamera',
                onTap: () => Navigator.pop(ctx, 'camera_poster'),
              ),
              const SizedBox(height: 10),
              _SourceOptionTile(
                icon: Icons.photo_library_rounded,
                title: 'Poster Tim — Pilih Foto Galeri',
                subtitle: 'Hanya gambar JPG, PNG, atau WEBP (maks. 5 MB)',
                onTap: () => Navigator.pop(ctx, 'gallery_poster'),
              ),
              const SizedBox(height: 10),
              _SourceOptionTile(
                icon: Icons.picture_as_pdf_rounded,
                title: 'Buku Panduan — Dokumen PDF',
                subtitle: 'Hanya file .pdf yang terverifikasi (maks. 5 MB)',
                onTap: () => Navigator.pop(ctx, 'pdf_panduan'),
              ),
              const SizedBox(height: 10),
              _SourceOptionTile(
                icon: Icons.document_scanner_rounded,
                title: 'Buku Panduan — Foto Kamera',
                subtitle: 'Foto halaman panduan langsung dari kamera',
                onTap: () => Navigator.pop(ctx, 'camera_panduan'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Memilih dokumen dengan validasi izin OS, magic bytes, dan batas 5 MB.
  static Future<List<PlatformUploadFile>> pickDocuments(
    BuildContext context,
  ) async {
    final source = await showUploadSourceSheet(context);
    if (source == null || !context.mounted) return const [];

    if (source == 'camera_poster') {
      final photo = await _pickFromCamera(context, jenis: 'poster');
      return photo != null ? [photo] : const [];
    }
    if (source == 'camera_panduan') {
      final photo = await _pickFromCamera(context, jenis: 'panduan');
      return photo != null ? [photo] : const [];
    }
    if (source == 'pdf_panduan') {
      return _pickPdfFromStorage(context);
    }

    return _pickPosterFromGallery(context);
  }

  /// Memilih satu gambar (Kamera / Galeri) dengan pengecekan izin OS & kompresi 1080px,
  /// mengembalikan [PlatformUploadFile] berbasis bytes (aman untuk Android 13+, iOS, & Web).
  static Future<PlatformUploadFile?> pickSingleImage(
    BuildContext context,
    ImageSource source,
  ) async {
    final hasPermission = source == ImageSource.camera
        ? await ensureCameraPermission(context)
        : await ensureStoragePermission(context);
    if (!hasPermission || !context.mounted) return null;

    try {
      final picker = ImagePicker();
      final photo = await picker.pickImage(
        source: source,
        maxWidth: 1080,
        maxHeight: 1080,
        imageQuality: 85,
      );
      if (photo == null || !context.mounted) return null;

      final bytes = await photo.readAsBytes();
      if (bytes.isEmpty || !context.mounted) return null;

      const maxProfileBytes = 5 * 1024 * 1024;
      if (bytes.length > maxProfileBytes) {
        _showDeniedSnackBar(
          context,
          'Ukuran foto profil melebihi batas maksimal 5 MB.',
        );
        return null;
      }

      final rawName = photo.name.trim();
      final lower = rawName.toLowerCase();
      final hasSupportedExt = lower.endsWith('.jpg') ||
          lower.endsWith('.jpeg') ||
          lower.endsWith('.png') ||
          lower.endsWith('.webp');
      final normalizedName = hasSupportedExt
          ? rawName
          : 'avatar_${DateTime.now().millisecondsSinceEpoch}.jpg';

      return PlatformUploadFile(
        name: normalizedName,
        bytes: bytes,
        path: kIsWeb ? null : photo.path,
        jenis: 'foto_profil',
      );
    } catch (e) {
      if (context.mounted) {
        _showDeniedSnackBar(context, 'Gagal mengambil foto: $e');
      }
      return null;
    }
  }

  static Future<PlatformUploadFile?> _pickFromCamera(
    BuildContext context, {
    String jenis = 'poster',
  }) async {
    final hasPermission = await ensureCameraPermission(context);
    if (!hasPermission || !context.mounted) return null;

    try {
      final picker = ImagePicker();
      final photo = await picker.pickImage(
        source: ImageSource.camera,
        imageQuality: 85,
      );
      if (photo == null || !context.mounted) return null;

      final bytes = await photo.readAsBytes();
      if (bytes.isEmpty || !context.mounted) return null;
      if (!_validateMaxSize(context, photo.name, bytes.length)) return null;
      if (!_validateImageMagicBytes(context, photo.name, bytes)) return null;

      final confirmed = await showFilePreviewDialog(
        context,
        fileName: photo.name,
        bytes: bytes,
        isPdf: false,
        sizeBytes: bytes.length,
      );
      if (confirmed != true) return null;

      return PlatformUploadFile(
        name: photo.name,
        bytes: bytes,
        path: kIsWeb ? null : photo.path,
        jenis: jenis,
      );
    } catch (e) {
      if (context.mounted) {
        _showDeniedSnackBar(context, 'Gagal mengambil foto dari kamera: $e');
      }
      return null;
    }
  }

  static Future<List<PlatformUploadFile>> _pickPdfFromStorage(
    BuildContext context,
  ) async {
    final hasPermission = await ensureStoragePermission(context);
    if (!hasPermission || !context.mounted) return const [];

    final pickedFiles = <PlatformUploadFile>[];
    try {
      FilePickerResult? result;
      try {
        result = await FilePicker.platform.pickFiles(
          type: FileType.custom,
          allowedExtensions: ['pdf'],
          allowMultiple: true,
          withData: true,
        );
      } catch (_) {
        // Beberapa file manager Android lama menolak filter MIME custom; fallback ke FileType.any
        result = await FilePicker.platform.pickFiles(
          type: FileType.any,
          allowMultiple: true,
          withData: true,
        );
      }
      if (result == null || result.files.isEmpty) return const [];

      for (final f in result.files) {
        final isPdf = f.name.toLowerCase().endsWith('.pdf') ||
            (f.extension ?? '').toLowerCase() == 'pdf';
        if (!isPdf) {
          if (context.mounted) {
            _showDeniedSnackBar(
              context,
              'Berkas "${f.name}" bukan file PDF.',
            );
          }
          continue;
        }

        Uint8List? bytes = f.bytes;
        String? filePath;
        if (!kIsWeb) {
          try {
            filePath = f.path;
            if (bytes == null && filePath != null) {
              final ioFile = File(filePath);
              if (await ioFile.exists()) bytes = await ioFile.readAsBytes();
            }
          } catch (e) {
            debugPrint('Error membaca file PDF path: $e');
          }
        }

        if (bytes == null || bytes.isEmpty) continue;
        if (!context.mounted) break;
        if (!_validateMaxSize(context, f.name, bytes.length)) continue;
        if (!_validatePdfMagicBytes(context, f.name, bytes)) continue;

        final confirmed = await showFilePreviewDialog(
          context,
          fileName: f.name,
          bytes: bytes,
          isPdf: true,
          sizeBytes: bytes.length,
        );
        if (confirmed == true) {
          pickedFiles.add(PlatformUploadFile(
            name: f.name,
            bytes: bytes,
            path: kIsWeb ? null : filePath,
            jenis: 'panduan',
          ));
        }
      }
    } catch (e) {
      if (context.mounted) {
        _showDeniedSnackBar(context, 'Gagal memilih file PDF: $e');
      }
    }
    return pickedFiles;
  }

  static Future<List<PlatformUploadFile>> _pickPosterFromGallery(
    BuildContext context,
  ) async {
    final hasPermission = await ensureStoragePermission(context);
    if (!hasPermission || !context.mounted) return const [];

    final pickedFiles = <PlatformUploadFile>[];
    try {
      final picker = ImagePicker();
      final images = await picker.pickMultiImage(imageQuality: 85);
      for (final img in images) {
        final bytes = await img.readAsBytes();
        if (bytes.isEmpty || !context.mounted) continue;
        if (!_validateMaxSize(context, img.name, bytes.length)) continue;
        if (!_validateImageMagicBytes(context, img.name, bytes)) continue;

        final confirmed = await showFilePreviewDialog(
          context,
          fileName: img.name,
          bytes: bytes,
          isPdf: false,
          sizeBytes: bytes.length,
        );
        if (confirmed == true) {
          pickedFiles.add(PlatformUploadFile(
            name: img.name,
            bytes: bytes,
            path: kIsWeb ? null : img.path,
            jenis: 'poster',
          ));
        }
      }
      return pickedFiles;
    } catch (e) {
      if (context.mounted) {
        _showDeniedSnackBar(context, 'Gagal memilih foto poster: $e');
      }
      return pickedFiles;
    }
  }

  static bool _isValidImageSignature(Uint8List bytes) {
    if (bytes.length < 4) return false;
    // JPEG: FF D8 FF
    if (bytes[0] == 0xFF && bytes[1] == 0xD8 && bytes[2] == 0xFF) return true;
    // PNG: 89 50 4E 47 0D 0A 1A 0A
    if (bytes.length >= 8 &&
        bytes[0] == 0x89 &&
        bytes[1] == 0x50 &&
        bytes[2] == 0x4E &&
        bytes[3] == 0x47 &&
        bytes[4] == 0x0D &&
        bytes[5] == 0x0A &&
        bytes[6] == 0x1A &&
        bytes[7] == 0x0A) {
      return true;
    }
    // WEBP: RIFF....WEBP
    if (bytes.length >= 12 &&
        bytes[0] == 0x52 &&
        bytes[1] == 0x49 &&
        bytes[2] == 0x46 &&
        bytes[3] == 0x46 &&
        bytes[8] == 0x57 &&
        bytes[9] == 0x45 &&
        bytes[10] == 0x42 &&
        bytes[11] == 0x50) {
      return true;
    }
    return false;
  }

  static bool _isValidPdfSignature(Uint8List bytes) {
    if (bytes.length < 5) return false;
    final limit = bytes.length < 16 ? bytes.length : 16;
    for (int i = 0; i <= limit - 5; i++) {
      if (bytes[i] == 0x25 && // %
          bytes[i + 1] == 0x50 && // P
          bytes[i + 2] == 0x44 && // D
          bytes[i + 3] == 0x46 && // F
          bytes[i + 4] == 0x2D) { // -
        return true;
      }
    }
    return false;
  }

  static bool _validateImageMagicBytes(
    BuildContext context,
    String fileName,
    Uint8List bytes,
  ) {
    if (_isValidImageSignature(bytes)) return true;
    if (context.mounted) {
      _showDeniedSnackBar(
        context,
        'Berkas "$fileName" ditolak karena bukan file foto JPG, PNG, atau WEBP yang valid.',
      );
    }
    return false;
  }

  static bool _validatePdfMagicBytes(
    BuildContext context,
    String fileName,
    Uint8List bytes,
  ) {
    if (_isValidPdfSignature(bytes)) return true;
    if (context.mounted) {
      _showDeniedSnackBar(
        context,
        'Berkas "$fileName" ditolak karena bukan dokumen PDF yang valid.',
      );
    }
    return false;
  }

  static bool _validateMaxSize(
    BuildContext context,
    String fileName,
    int sizeBytes,
  ) {
    const maxBytes = 5 * 1024 * 1024;
    if (sizeBytes <= maxBytes) return true;
    if (context.mounted) {
      final sizeInMb = (sizeBytes / (1024 * 1024)).toStringAsFixed(1);
      _showDeniedSnackBar(
        context,
        'Berkas "$fileName" ($sizeInMb MB) melebihi batas maksimal 5 MB.',
      );
    }
    return false;
  }

  /// Dialog pratinjau file sebelum ditambahkan ke daftar unggahan.
  static Future<bool?> showFilePreviewDialog(
    BuildContext context, {
    required String fileName,
    required Uint8List bytes,
    required bool isPdf,
    required int sizeBytes,
  }) {
    final sizeLabel = sizeBytes < 1024 * 1024
        ? '${(sizeBytes / 1024).toStringAsFixed(1)} KB'
        : '${(sizeBytes / (1024 * 1024)).toStringAsFixed(1)} MB';

    return showDialog<bool>(
      context: context,
      barrierDismissible: true,
      builder: (ctx) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 14),
              decoration: const BoxDecoration(
                color: Color(0xFFF0FDF4),
                borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                border: Border(bottom: BorderSide(color: Color(0xFFBBF7D0))),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: isPdf
                          ? const Color(0xFFFEE2E2)
                          : const Color(0xFFE0F2FE),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      isPdf ? Icons.picture_as_pdf_rounded : Icons.image_rounded,
                      size: 20,
                      color: isPdf
                          ? const Color(0xFFDC2626)
                          : const Color(0xFF0284C7),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Preview Berkas',
                          style: GoogleFonts.inter(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF14532D),
                          ),
                        ),
                        Text(
                          isPdf ? 'Dokumen PDF' : 'Gambar Poster',
                          style: GoogleFonts.inter(
                            fontSize: 11,
                            color: const Color(0xFF166534),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Container(
              width: double.infinity,
              constraints: const BoxConstraints(maxHeight: 280),
              color: const Color(0xFFF8FAFC),
              child: isPdf
                  ? Padding(
                      padding: const EdgeInsets.all(32),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFEE2E2),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: const Icon(
                              Icons.picture_as_pdf_rounded,
                              size: 48,
                              color: Color(0xFFDC2626),
                            ),
                          ),
                          const SizedBox(height: 14),
                          Text(
                            'Berkas PDF tidak dapat dipratinjau.',
                            style: GoogleFonts.inter(
                              fontSize: 12,
                              color: const Color(0xFF64748B),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Berkas akan ditambahkan sebagai panduan tim.',
                            style: GoogleFonts.inter(
                              fontSize: 11,
                              color: const Color(0xFF94A3B8),
                            ),
                          ),
                        ],
                      ),
                    )
                  : Image.memory(
                      bytes,
                      fit: BoxFit.contain,
                      errorBuilder: (_, _, _) => const Icon(
                        Icons.broken_image_rounded,
                        size: 48,
                        color: AppColors.textMuted,
                      ),
                    ),
            ),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              color: const Color(0xFFF1F5F9),
              child: Row(
                children: [
                  const Icon(
                    Icons.insert_drive_file_outlined,
                    size: 14,
                    color: AppColors.textMuted,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      fileName,
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF334155),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    sizeLabel,
                    style: GoogleFonts.inter(
                      fontSize: 11,
                      color: AppColors.textMuted,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(ctx, false),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        side: const BorderSide(color: AppColors.border),
                      ),
                      child: Text(
                        'Batal',
                        style: GoogleFonts.inter(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(ctx, true),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF008744),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 0,
                      ),
                      child: Text(
                        'Tambahkan',
                        style: GoogleFonts.inter(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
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
