import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../config/app_config.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/clay_widgets.dart';
import '../../../data/model/profile_detail_model.dart';
import '../../../data/model/team_application_model.dart';
import '../../../data/services/profile_service.dart';
import '../../../data/services/team_feed_service.dart';
import '../../profile/widgets/profile_screen.dart';
import '../../team_management/widgets/team_status_badge.dart';

/// Layar Detail Pengajuan Bergabung & Profil Pelamar — Stitch "MyTeam — Detail Pengajuan" (FR-18 & FR-19)
class ApplicationDetailScreen extends StatefulWidget {
  final String idPengajuan;
  final TeamApplicationModel? initialApplication;

  const ApplicationDetailScreen({
    super.key,
    required this.idPengajuan,
    this.initialApplication,
  });

  @override
  State<ApplicationDetailScreen> createState() =>
      _ApplicationDetailScreenState();
}

class _ApplicationDetailScreenState extends State<ApplicationDetailScreen> {
  TeamApplicationModel? _application;
  ProfileDetailModel? _applicantProfile;
  bool _isLoading = true;
  String? _errorMessage;
  bool _isSubmittingDecision = false;

  @override
  void initState() {
    super.initState();
    _application = widget.initialApplication;
    _fetchDetail();
  }

  Future<void> _fetchDetail() async {
    setState(() {
      _isLoading = _application == null;
      _errorMessage = null;
    });

    try {
      final detail =
          await TeamFeedService.fetchApplicationDetail(widget.idPengajuan);
      if (!mounted) return;
      setState(() {
        _application = detail;
        _isLoading = false;
      });

      // Muat seluruh detail profil pelamar (bio, kontak, medsos, minat, keahlian, pengalaman, tim diikuti)
      if (detail.idPengguna.trim().isNotEmpty) {
        final cached =
            await ProfileService.getCachedProfileDetail(detail.idPengguna);
        if (cached != null && mounted && _applicantProfile == null) {
          setState(() => _applicantProfile = cached);
        }
        try {
          final fullProfile =
              await ProfileService.getProfileDetail(detail.idPengguna);
          if (mounted) {
            setState(() => _applicantProfile = fullProfile);
          }
        } catch (_) {}
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = e.toString().replaceFirst('Exception: ', '');
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _openUrl(String urlString) async {
    try {
      var formatted = urlString.trim();
      if (!formatted.startsWith('http://') &&
          !formatted.startsWith('https://')) {
        formatted = 'https://$formatted';
      }
      final launched = await launchUrl(
        Uri.parse(formatted),
        mode: LaunchMode.externalApplication,
      );
      if (!launched && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Tidak dapat membuka tautan: $urlString'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (_) {}
  }

  Future<void> _openWhatsApp(String rawPhone) async {
    var phone = rawPhone.replaceAll(RegExp(r'[^0-9]'), '');
    if (phone.startsWith('0')) {
      phone = '62${phone.substring(1)}';
    } else if (phone.startsWith('8')) {
      phone = '62$phone';
    }
    if (phone.isEmpty) return;
    await _openUrl('https://wa.me/$phone');
  }

  Future<void> _handleDecision(String status) async {
    if (_application == null || _isSubmittingDecision) return;

    final isAccept = status == 'diterima';
    final applicantName = _application!.namaPengguna;
    final position = _application!.posisi;

    final confirmed = isAccept
        ? await _showAcceptConfirmationDialog(applicantName, position)
        : await _showRejectConfirmationDialog(applicantName, position);

    if (confirmed != true || !mounted) return;

    setState(() => _isSubmittingDecision = true);

    try {
      await TeamFeedService.respondToApplication(
        idPengajuan: widget.idPengajuan,
        status: status,
      );

      if (!mounted) return;

      setState(() {
        _application = _application!.copyWith(statusPengajuan: status);
        _isSubmittingDecision = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isAccept
                ? 'Pengajuan berhasil diterima! $applicantName resmi menjadi anggota tim.'
                : 'Pengajuan telah ditolak.',
          ),
          backgroundColor:
              isAccept ? AppColors.primary : AppColors.statusDangerText,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _isSubmittingDecision = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceFirst('Exception: ', '')),
          backgroundColor: AppColors.statusDangerText,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Future<bool?> _showAcceptConfirmationDialog(
    String applicantName,
    String position,
  ) {
    final firstName = applicantName.split(' ').first;
    return showDialog<bool>(
      context: context,
      barrierColor: AppColors.onSurface.withValues(alpha: 0.35),
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 24),
        child: ClayCard(
          padding: const EdgeInsets.all(24),
          borderRadius: 32,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Clay3DBadgeIcon(
                icon: Icons.how_to_reg_rounded,
                size: 64,
              ),
              const SizedBox(height: 16),
              Text(
                'Terima Pengajuan?',
                style: AppTextStyles.headlineMd,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                '$firstName akan ditambahkan sebagai $position dan kuota posisi akan diperbarui.',
                style: AppTextStyles.bodyMd.copyWith(
                  color: AppColors.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 22),
              Row(
                children: [
                  Expanded(
                    child: ClayButton(
                      label: 'Batal',
                      variant: ClayButtonVariant.secondary,
                      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
                      onPressed: () => Navigator.pop(ctx, false),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ClayButton(
                      label: 'Ya, Terima',
                      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
                      onPressed: () => Navigator.pop(ctx, true),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<bool?> _showRejectConfirmationDialog(
    String applicantName,
    String position,
  ) {
    final firstName = applicantName.split(' ').first;
    return showDialog<bool>(
      context: context,
      barrierColor: AppColors.onSurface.withValues(alpha: 0.35),
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 24),
        child: ClayCard(
          padding: const EdgeInsets.all(24),
          borderRadius: 32,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Clay3DBadgeIcon(
                icon: Icons.cancel_rounded,
                isDanger: true,
                size: 64,
              ),
              const SizedBox(height: 16),
              Text(
                'Tolak Pengajuan?',
                style: AppTextStyles.headlineMd,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                'Pengajuan $firstName untuk posisi $position akan ditolak dan kuota posisi tidak berubah.',
                style: AppTextStyles.bodyMd.copyWith(
                  color: AppColors.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 22),
              Row(
                children: [
                  Expanded(
                    child: ClayButton(
                      label: 'Batal',
                      variant: ClayButtonVariant.secondary,
                      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
                      onPressed: () => Navigator.pop(ctx, false),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ClayButton(
                      label: 'Ya, Tolak',
                      variant: ClayButtonVariant.danger,
                      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
                      onPressed: () => Navigator.pop(ctx, true),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  ImageProvider? _resolveAvatar(String? foto) {
    if (foto == null || foto.trim().isEmpty) return null;
    final trimmed = foto.trim();
    if (trimmed.startsWith('assets/')) return AssetImage(trimmed);
    if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
      return NetworkImage(trimmed);
    }
    if (trimmed.startsWith('profiles/') || trimmed.startsWith('storage/')) {
      final cleanPath =
          trimmed.startsWith('storage/') ? trimmed : 'storage/$trimmed';
      final rootUrl = AppConfig.baseUrl.replaceAll('/api/v1', '');
      return NetworkImage('$rootUrl/$cleanPath');
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: ClayBackground(
        child: SafeArea(
          bottom: false,
          child: Column(
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 10),
                child: Row(
                  children: [
                    ClayIconButton(
                      icon: Icons.arrow_back_rounded,
                      tooltip: 'Kembali',
                      onPressed: () => Navigator.pop(context),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Detail Pengajuan',
                        style: AppTextStyles.headlineMd,
                      ),
                    ),
                    ClayIconButton(
                      icon: Icons.refresh_rounded,
                      tooltip: 'Muat ulang',
                      onPressed: _fetchDetail,
                    ),
                  ],
                ),
              ),

              Expanded(
                child: _isLoading
                    ? const Center(
                        child: CircularProgressIndicator(
                          color: AppColors.primary,
                        ),
                      )
                    : _errorMessage != null && _application == null
                        ? _buildErrorState(_errorMessage!)
                        : _buildContent(_application!),
              ),

              if (_application != null && _application!.isMenunggu)
                _buildBottomActionBar(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildContent(TeamApplicationModel app) {
    final full = _applicantProfile;
    final dataDiri = full?.dataDiri;
    final fotoSource = full?.pengguna.fotoProfil ?? app.fotoProfil;
    final avatar = _resolveAvatar(fotoSource);
    final initial = app.namaPengguna.isNotEmpty
        ? app.namaPengguna[0].toUpperCase()
        : '?';

    final prodi = (dataDiri?.programStudi.trim().isNotEmpty == true)
        ? dataDiri!.programStudi
        : (app.programStudi ?? '');
    final fakultas = (dataDiri?.fakultas.trim().isNotEmpty == true)
        ? dataDiri!.fakultas
        : (app.fakultas ?? '');
    final subInfo = [
      if (prodi.isNotEmpty) prodi,
      if (fakultas.isNotEmpty) fakultas,
    ].join(' · ');

    final ipkText = dataDiri != null
        ? dataDiri.ipk.toStringAsFixed(2)
        : (app.ipk ?? '');
    final bio = (dataDiri?.deskripsiSingkat.trim().isNotEmpty == true)
        ? dataDiri!.deskripsiSingkat.trim()
        : (app.deskripsiSingkat?.trim() ?? '');
    final kontak = (dataDiri?.kontak.trim().isNotEmpty == true)
        ? dataDiri!.kontak.trim()
        : (app.kontak?.trim() ?? '');

    final medsosList = full?.mediaSosial ?? const [];
    final keahlianList = full?.keahlian ?? const [];
    final minatList = full?.minat ?? const [];
    final pengalamanFull = full?.pengalaman ?? const [];
    final timDiikuti = full?.timDiikuti ?? const [];

    final totalExp =
        pengalamanFull.isNotEmpty ? pengalamanFull.length : app.pengalaman.length;

    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: _fetchDetail,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 6, 20, 24),
        children: [
          // 1. Kartu Profil Ringkas & Lengkap Calon Anggota
          ClayCard(
            padding: const EdgeInsets.all(16),
            borderRadius: 28,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 64,
                      height: 64,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.primaryContainer,
                        border: Border.all(color: Colors.white, width: 2),
                        image: avatar != null
                            ? DecorationImage(image: avatar, fit: BoxFit.cover)
                            : null,
                      ),
                      child: avatar == null
                          ? Center(
                              child: Text(
                                initial,
                                style: AppTextStyles.headlineMd.copyWith(
                                  color: AppColors.primary,
                                ),
                              ),
                            )
                          : null,
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Text(
                                  app.namaPengguna,
                                  style: AppTextStyles.titleMd,
                                ),
                              ),
                              if (ipkText.isNotEmpty) ...[
                                const SizedBox(width: 6),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.secondary,
                                    borderRadius: BorderRadius.circular(9999),
                                  ),
                                  child: Text(
                                    'IPK $ipkText',
                                    style: AppTextStyles.labelSm.copyWith(
                                      color: const Color(0xFF2A1C00),
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'NIM ${app.nim}',
                            style: AppTextStyles.labelSm.copyWith(
                              color: AppColors.primary,
                            ),
                          ),
                          if (subInfo.isNotEmpty) ...[
                            const SizedBox(height: 2),
                            Text(
                              subInfo,
                              style: AppTextStyles.bodyMd.copyWith(
                                color: AppColors.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),

                // Bio / Deskripsi Singkat
                if (bio.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  const Divider(color: AppColors.outlineVariant, height: 1),
                  const SizedBox(height: 12),
                  Text(
                    'Tentang Pelamar',
                    style: AppTextStyles.labelSm.copyWith(
                      color: AppColors.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    bio,
                    style: AppTextStyles.bodyMd.copyWith(
                      color: AppColors.onSurfaceVariant,
                      height: 1.5,
                    ),
                  ),
                ],

                // Kontak WhatsApp & Media Sosial
                if (kontak.isNotEmpty || medsosList.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  const Divider(color: AppColors.outlineVariant, height: 1),
                  const SizedBox(height: 12),
                  if (kontak.isNotEmpty)
                    GestureDetector(
                      onTap: () => _openWhatsApp(kontak),
                      child: ClayInsetBox(
                        borderRadius: 18,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.chat_rounded,
                              size: 18,
                              color: AppColors.primary,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                kontak,
                                style: AppTextStyles.labelMd,
                              ),
                            ),
                            const Icon(
                              Icons.open_in_new_rounded,
                              size: 16,
                              color: AppColors.primary,
                            ),
                          ],
                        ),
                      ),
                    ),
                  if (medsosList.isNotEmpty) ...[
                    if (kontak.isNotEmpty) const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: medsosList.map((m) {
                        return GestureDetector(
                          onTap: () => _openUrl(m.linkMediaSosial),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.surfaceCard,
                              borderRadius: BorderRadius.circular(9999),
                              border: Border.all(
                                color: AppColors.outline.withValues(alpha: 0.5),
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.link_rounded,
                                  size: 14,
                                  color: AppColors.primary,
                                ),
                                const SizedBox(width: 5),
                                Text(
                                  m.namaMediaSosial,
                                  style: AppTextStyles.labelSm.copyWith(
                                    color: AppColors.primary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ],

                // Ringkasan Keahlian, Minat, Jumlah Pengalaman & Tim
                const SizedBox(height: 14),
                const Divider(color: AppColors.outlineVariant, height: 1),
                const SizedBox(height: 12),
                if (keahlianList.isNotEmpty ||
                    minatList.isNotEmpty ||
                    app.keahlian.isNotEmpty ||
                    app.minat.isNotEmpty) ...[
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      ...(keahlianList.isNotEmpty
                              ? keahlianList.map((k) => k.keahlian)
                              : app.keahlian.map((k) => k.keahlian))
                          .map(
                        (label) => Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.primaryContainer,
                            borderRadius: BorderRadius.circular(9999),
                          ),
                          child: Text(
                            label,
                            style: AppTextStyles.labelSm.copyWith(
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                      ),
                      ...(minatList.isNotEmpty
                              ? minatList.map((m) => m.minat)
                              : app.minat.map((m) => m.minat))
                          .map(
                        (label) => Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.tertiaryContainer,
                            borderRadius: BorderRadius.circular(9999),
                          ),
                          child: Text(
                            label,
                            style: AppTextStyles.labelSm.copyWith(
                              color: AppColors.onTertiaryContainer,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                ],
                Row(
                  children: [
                    const Icon(
                      Icons.workspace_premium_rounded,
                      size: 16,
                      color: AppColors.primary,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      '$totalExp pengalaman',
                      style: AppTextStyles.labelSm.copyWith(
                        color: AppColors.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(width: 14),
                    const Icon(
                      Icons.groups_rounded,
                      size: 16,
                      color: AppColors.primary,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      '${timDiikuti.length} tim diikuti',
                      style: AppTextStyles.labelSm.copyWith(
                        color: AppColors.onSurfaceVariant,
                      ),
                    ),
                    const Spacer(),
                    GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ProfileScreen(
                              idPenggunaOverride: app.idPengguna,
                            ),
                          ),
                        );
                      },
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Lihat Profil',
                            style: AppTextStyles.labelSm.copyWith(
                              color: AppColors.primary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(width: 2),
                          const Icon(
                            Icons.arrow_forward_rounded,
                            size: 14,
                            color: AppColors.primary,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // 2. Detail Lamaran Card (Posisi Dilamar + Pesan Pengajuan)
          ClayCard(
            padding: const EdgeInsets.all(16),
            borderRadius: 28,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Posisi yang Dilamar', style: AppTextStyles.labelMd),
                    if (!app.isMenunggu)
                      TeamStatusBadge(
                        status: app.statusPengajuan,
                        compact: true,
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primaryContainer,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.work_outline_rounded,
                        size: 16,
                        color: AppColors.primary,
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          app.posisi,
                          style: AppTextStyles.labelLg.copyWith(
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                const Divider(color: AppColors.outlineVariant, height: 1),
                const SizedBox(height: 12),
                Text('Pesan Pengajuan', style: AppTextStyles.labelMd),
                const SizedBox(height: 8),
                ClayInsetBox(
                  borderRadius: 20,
                  padding: const EdgeInsets.all(14),
                  child: SizedBox(
                    width: double.infinity,
                    child: Text(
                      app.pesanPengajuan.isEmpty
                          ? 'Tidak ada pesan tambahan.'
                          : app.pesanPengajuan,
                      style: AppTextStyles.bodyMd.copyWith(height: 1.55),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomActionBar() {
    return Container(
      padding: EdgeInsets.fromLTRB(
        20,
        10,
        20,
        MediaQuery.of(context).padding.bottom + 18,
      ),
      child: Row(
        children: [
          Expanded(
            child: ClayButton(
              label: 'Tolak',
              icon: Icons.close_rounded,
              variant: ClayButtonVariant.secondary,
              onPressed: _isSubmittingDecision
                  ? null
                  : () => _handleDecision('ditolak'),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: ClayButton(
              label: 'Terima',
              icon: Icons.check_rounded,
              isLoading: _isSubmittingDecision,
              onPressed: _isSubmittingDecision
                  ? null
                  : () => _handleDecision('diterima'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(String msg) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: ClayCard(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Clay3DBadgeIcon(
                icon: Icons.error_outline_rounded,
                isDanger: true,
              ),
              const SizedBox(height: 14),
              Text(
                msg,
                style: AppTextStyles.bodyMd.copyWith(
                  color: AppColors.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              ClayButton(label: 'Coba Lagi', onPressed: _fetchDetail),
            ],
          ),
        ),
      ),
    );
  }
}
