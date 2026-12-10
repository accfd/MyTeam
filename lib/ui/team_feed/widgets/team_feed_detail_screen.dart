import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../config/app_config.dart';
import '../../../data/services/team_feed_service.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/clay_widgets.dart';
import '../../profile/widgets/profile_screen.dart';
import 'team_application_bottom_sheet.dart';

/// Halaman Detail Tim untuk Pencari Tim — mengikuti desain Stitch ("MyTeam — Detail Tim")
class TeamFeedDetailScreen extends StatefulWidget {
  final String idTim;
  final String? namaTim;

  const TeamFeedDetailScreen({
    super.key,
    required this.idTim,
    this.namaTim,
  });

  @override
  State<TeamFeedDetailScreen> createState() => _TeamFeedDetailScreenState();
}

class _TeamFeedDetailScreenState extends State<TeamFeedDetailScreen> {
  Map<String, dynamic>? _team;
  bool _isLoading = true;
  String? _errorMessage;
  int _posterPage = 0;

  @override
  void initState() {
    super.initState();
    _fetchDetail();
  }

  Future<void> _fetchDetail() async {
    if (!mounted) return;
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final data = await TeamFeedService.getTeamDetail(widget.idTim);
      if (mounted) {
        setState(() {
          _team = data;
          _isLoading = false;
        });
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

  String _resolveFileUrl(String path) {
    if (path.isEmpty) return '';
    if (path.startsWith('http://') || path.startsWith('https://')) return path;
    final cleanPath = path.startsWith('/') ? path.substring(1) : path;
    final rootUrl = AppConfig.baseUrl.replaceAll('/api/v1', '');
    if (cleanPath.startsWith('storage/')) {
      return '$rootUrl/$cleanPath';
    }
    return '$rootUrl/storage/$cleanPath';
  }

  ImageProvider? _getAvatarImage(String? foto) {
    if (foto == null || foto.trim().isEmpty) return null;
    final trimmed = foto.trim();
    if (trimmed.startsWith('assets/')) return AssetImage(trimmed);
    if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
      return NetworkImage(trimmed);
    }
    final cleanPath = trimmed.startsWith('/') ? trimmed.substring(1) : trimmed;
    final rootUrl = AppConfig.baseUrl.replaceAll('/api/v1', '');
    if (cleanPath.startsWith('storage/')) {
      return NetworkImage('$rootUrl/$cleanPath');
    }
    return NetworkImage('$rootUrl/storage/$cleanPath');
  }

  String _getInitials(String name) {
    final clean = name.trim();
    if (clean.isEmpty) return 'U';
    final parts = clean.split(' ').where((p) => p.isNotEmpty).toList();
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return clean.substring(0, clean.length.clamp(0, 2)).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: ClayBackground(
        child: SafeArea(
          bottom: false,
          child: Stack(
            children: [
              Column(
                children: [
                  ClaySubPageHeader(
                    title: 'Detail Tim',
                    actions: [
                      ClayIconButton(
                        icon: Icons.refresh_rounded,
                        size: 40,
                        iconSize: 20,
                        tooltip: 'Segarkan',
                        onPressed: _fetchDetail,
                      ),
                    ],
                  ),
                  Expanded(child: _buildBody()),
                ],
              ),
              if (!_isLoading && _team != null)
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: _buildStickyBottomBar(),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) return _buildSkeletonLoading();
    if (_errorMessage != null) return _buildErrorState();
    if (_team == null) return const SizedBox.shrink();

    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: _fetchDetail,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(
          parent: BouncingScrollPhysics(),
        ),
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 116),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildPosterCard(),
            const SizedBox(height: 16),
            _buildMetaSection(),
            const SizedBox(height: 16),
            _buildDescriptionSection(),
            const SizedBox(height: 16),
            _buildPositionsSection(),
            const SizedBox(height: 16),
            _buildMembersSection(),
            const SizedBox(height: 16),
            _buildDocumentsSection(),
          ],
        ),
      ),
    );
  }

  Widget _buildPosterCard() {
    final t = _team!;
    final dokumenList = (t['dokumen_pendukung'] as List<dynamic>? ?? []);
    final posters = dokumenList.where((d) {
      final jenis = (d['jenis_dokumen'] ?? '').toString().toLowerCase();
      final path = (d['path_file'] ?? '').toString().toLowerCase();
      return jenis == 'poster' ||
          path.endsWith('.jpg') ||
          path.endsWith('.jpeg') ||
          path.endsWith('.png') ||
          path.endsWith('.webp');
    }).toList();

    final posterUrls = posters
        .map((p) => _resolveFileUrl((p['path_file'] ?? '').toString()))
        .where((u) => u.isNotEmpty)
        .toList();

    final dotCount = posterUrls.isNotEmpty ? posterUrls.length : 1;

    return ClayCard(
      borderRadius: 28,
      padding: const EdgeInsets.all(12),
      child: Column(
        children: [
          AspectRatio(
            aspectRatio: 4 / 3,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Container(
                color: AppColors.surfaceCard,
                child: posterUrls.isEmpty
                    ? Image.asset(
                        'assets/images/default_poster.png',
                        fit: BoxFit.cover,
                      )
                    : PageView.builder(
                        itemCount: posterUrls.length,
                        onPageChanged: (i) => setState(() => _posterPage = i),
                        itemBuilder: (context, index) {
                          final url = posterUrls[index];
                          return GestureDetector(
                            onTap: () =>
                                _showImagePreviewDialog(url, 'Poster Tim'),
                            child: Image.network(
                              url,
                              fit: BoxFit.cover,
                              errorBuilder: (_, _, _) => Image.asset(
                                'assets/images/default_poster.png',
                                fit: BoxFit.cover,
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ),
          ),
          if (dotCount > 1) ...[
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(dotCount, (i) {
                final active = _posterPage == i;
                return AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  width: active ? 20 : 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: active ? AppColors.primary : AppColors.outline,
                    borderRadius: BorderRadius.circular(999),
                  ),
                );
              }),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildMetaSection() {
    final t = _team!;
    final namaTim = t['nama_tim'] as String? ?? '';
    final namaKegiatan = t['nama_kegiatan'] as String? ?? '';
    final kategori =
        t['kategori_kegiatan'] as String? ?? t['kategori'] as String? ?? 'Lainnya';
    final status = (t['status_tim'] as String? ?? 'terbuka').toLowerCase();
    final isOpen = status == 'terbuka';

    final pembuat = t['pembuat_tim'] as Map<String, dynamic>? ?? {};
    final namaKetua =
        (pembuat['nama_pengguna'] ?? t['nama_pengguna'] ?? 'Ketua Tim')
            .toString();
    final fotoKetua = (pembuat['foto_profil'] ?? t['foto_profil'])?.toString();
    final prodiKetua =
        (pembuat['program_studi'] ?? t['program_studi'])?.toString();
    final avatar = _getAvatarImage(fotoKetua);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            ClayChip(
              label: kategori,
              backgroundColor: AppColors.tertiaryContainer,
              textColor: AppColors.onTertiaryContainer,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
            ),
            ClayChip(
              icon: isOpen ? Icons.check_circle_rounded : Icons.lock_rounded,
              label: isOpen ? 'Membuka Rekrutmen' : 'Rekrutmen Ditutup',
              backgroundColor: isOpen
                  ? AppColors.primaryContainer
                  : AppColors.statusDangerBg,
              textColor: isOpen
                  ? AppColors.onPrimaryContainer
                  : AppColors.statusDangerText,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Text(namaTim, style: AppTextStyles.headlineLg),
        const SizedBox(height: 4),
        Text(
          namaKegiatan,
          style: AppTextStyles.bodyMd.copyWith(
            color: AppColors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 12),

        // Creator clay card
        ClayCard(
          borderRadius: 28,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2),
                  color: AppColors.primaryContainer,
                ),
                child: ClipOval(
                  child: avatar != null
                      ? Image(
                          image: avatar,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) =>
                              _initialsAvatar(namaKetua),
                        )
                      : _initialsAvatar(namaKetua),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(namaKetua, style: AppTextStyles.titleMd),
                    Text(
                      (prodiKetua != null && prodiKetua.isNotEmpty)
                          ? '$prodiKetua · Ketua Tim'
                          : 'Ketua Tim',
                      style: AppTextStyles.bodyMd.copyWith(
                        color: AppColors.onSurfaceVariant,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _initialsAvatar(String nama) {
    return Center(
      child: Text(
        _getInitials(nama),
        style: AppTextStyles.labelMd.copyWith(color: AppColors.primary),
      ),
    );
  }

  Widget _buildDescriptionSection() {
    final deskripsi = (_team?['deskripsi'] ?? '').toString().trim();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Divider(height: 1, color: AppColors.outlineVariant),
        const SizedBox(height: 16),
        Text('Deskripsi', style: AppTextStyles.titleMd),
        const SizedBox(height: 6),
        Text(
          deskripsi.isNotEmpty ? deskripsi : 'Belum ada deskripsi tim.',
          style: AppTextStyles.bodyMd.copyWith(
            color: AppColors.onSurfaceVariant,
            height: 1.55,
          ),
        ),
      ],
    );
  }

  int _quotaForPosition(dynamic k) {
    if (k is Map) {
      return (k['jumlah_anggota_dibutuhkan'] as num?)?.toInt() ?? 1;
    }
    return 1;
  }

  int _filledCountForPosition(Map<String, dynamic> t, dynamic k) {
    if (k is! Map) return 0;
    final posisi = (k['posisi_dibutuhkan'] ?? k['posisi'] ?? '')
        .toString()
        .trim()
        .toLowerCase();
    final backendFilled = (k['jumlah_terisi'] as num?)?.toInt() ?? 0;
    if (posisi.isEmpty) return backendFilled;

    final anggota = (t['anggota_tim'] as List<dynamic>? ?? []);
    var counted = 0;
    for (final a in anggota) {
      if (a is Map) {
        final memberPos = (a['posisi'] ?? '').toString().trim().toLowerCase();
        if (memberPos == posisi) counted++;
      }
    }
    return counted > backendFilled ? counted : backendFilled;
  }

  bool _areAllPositionsFull(Map<String, dynamic> t) {
    final kebutuhan = (t['kebutuhan_tim'] as List<dynamic>? ?? []);
    if (kebutuhan.isEmpty) return false;
    return kebutuhan.every(
      (k) => _filledCountForPosition(t, k) >= _quotaForPosition(k),
    );
  }

  Widget _buildPositionsSection() {
    final t = _team!;
    final kebutuhan = (t['kebutuhan_tim'] as List<dynamic>? ?? []);
    final userStatus = t['user_status'] as Map<String, dynamic>? ?? {};
    final isDisabled = userStatus['is_pembuat'] == true ||
        userStatus['is_anggota'] == true ||
        userStatus['has_pending_application'] == true ||
        (t['status_tim'] as String? ?? 'terbuka').toLowerCase() == 'ditutup';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Divider(height: 1, color: AppColors.outlineVariant),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Kebutuhan Posisi', style: AppTextStyles.titleMd),
            Text(
              '${kebutuhan.length} posisi',
              style: AppTextStyles.labelSm.copyWith(
                color: AppColors.onSurfaceVariant,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        if (kebutuhan.isEmpty)
          Text(
            'Belum ada rincian posisi yang dibutuhkan.',
            style: AppTextStyles.bodyMd.copyWith(
              color: AppColors.onSurfaceVariant,
            ),
          )
        else
          ...kebutuhan.map((k) {
            final posisi =
                (k['posisi_dibutuhkan'] ?? k['posisi'] ?? 'Anggota').toString();
            final jumlah = _quotaForPosition(k);
            final terisi = _filledCountForPosition(t, k);
            final isFull = jumlah > 0 && terisi >= jumlah;
            final progress =
                jumlah > 0 ? (terisi / jumlah).clamp(0.0, 1.0) : 0.0;
            final skills = (k['keahlian_dibutuhkan'] ?? '')
                .toString()
                .split(',')
                .map((s) => s.trim())
                .where((s) => s.isNotEmpty)
                .toList();

            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: ClayCard(
                borderRadius: 28,
                padding: const EdgeInsets.all(16),
                onTap: (isDisabled || isFull)
                    ? null
                    : () => _handleAjukanBergabung(initialPosisi: posisi),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(posisi, style: AppTextStyles.titleMd),
                        ),
                        if (isFull) ...[
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.primaryContainer,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.check_circle_rounded,
                                  size: 13,
                                  color: AppColors.primary,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  'Terisi ($terisi/$jumlah)',
                                  style: AppTextStyles.labelSm.copyWith(
                                    color: AppColors.primary,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ] else
                          Text(
                            '$terisi/$jumlah terisi',
                            style: AppTextStyles.labelSm.copyWith(
                              color: AppColors.primary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                      ],
                    ),
                    if (skills.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: skills
                            .map(
                              (s) => ClayChip(
                                label: s,
                                backgroundColor: AppColors.primaryContainer,
                                textColor: AppColors.onPrimaryContainer,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 4,
                                ),
                              ),
                            )
                            .toList(),
                      ),
                    ],
                    const SizedBox(height: 10),
                    // Clay progress track & fill
                    Container(
                      height: 8,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: AppColors.surfaceVariant,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: FractionallySizedBox(
                        alignment: Alignment.centerLeft,
                        widthFactor: progress,
                        child: Container(
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFF60A5FA), AppColors.primaryMid],
                            ),
                            borderRadius: BorderRadius.circular(999),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
      ],
    );
  }

  Widget _buildMembersSection() {
    final t = _team!;
    final pembuat = t['pembuat_tim'] as Map<String, dynamic>? ?? {};
    final namaKetua =
        (pembuat['nama_pengguna'] ?? t['nama_pengguna'] ?? 'Ketua Tim')
            .toString();
    final fotoKetua = (pembuat['foto_profil'] ?? t['foto_profil'])?.toString();
    final prodiKetua =
        (pembuat['program_studi'] ?? t['program_studi'])?.toString();

    final anggotaList = (t['anggota_tim'] as List<dynamic>? ?? []);
    final totalCount = anggotaList.length + 1;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Divider(height: 1, color: AppColors.outlineVariant),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Anggota Terdaftar', style: AppTextStyles.titleMd),
            Text(
              '$totalCount anggota',
              style: AppTextStyles.labelSm.copyWith(
                color: AppColors.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        ClayCard(
          borderRadius: 28,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Column(
            children: [
              _buildMemberRow(
                idPengguna:
                    (pembuat['id_pengguna'] ?? t['id_pengguna'])?.toString(),
                nama: namaKetua,
                posisi: 'Ketua Tim',
                prodi: prodiKetua,
                foto: fotoKetua,
                isLeader: true,
              ),
              ...anggotaList.map((a) {
                return Column(
                  children: [
                    const Divider(height: 1, color: AppColors.outlineVariant),
                    _buildMemberRow(
                      idPengguna: a['id_pengguna']?.toString(),
                      nama: (a['nama_pengguna'] ?? 'Anggota').toString(),
                      posisi: (a['posisi'] ?? 'Anggota Tim').toString(),
                      prodi: a['program_studi']?.toString(),
                      foto: a['foto_profil']?.toString(),
                      isLeader: false,
                    ),
                  ],
                );
              }),
            ],
          ),
        ),
      ],
    );
  }

  void _openMemberProfile(String? idPengguna) {
    final cleanId = idPengguna?.trim();
    if (cleanId == null || cleanId.isEmpty) return;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ProfileScreen(idPenggunaOverride: cleanId),
      ),
    );
  }

  Widget _buildMemberRow({
    String? idPengguna,
    required String nama,
    required String posisi,
    String? prodi,
    String? foto,
    required bool isLeader,
  }) {
    final avatar = _getAvatarImage(foto);
    final canViewProfile = idPengguna != null && idPengguna.trim().isNotEmpty;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2),
                  color: AppColors.primaryContainer,
                ),
                child: ClipOval(
                  child: avatar != null
                      ? Image(
                          image: avatar,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => _initialsAvatar(nama),
                        )
                      : _initialsAvatar(nama),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      nama,
                      style: AppTextStyles.labelLg.copyWith(
                        color: AppColors.onSurface,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      (prodi != null && prodi.isNotEmpty)
                          ? prodi
                          : (isLeader ? 'Pemilik Tim' : 'Anggota Tim'),
                      style: AppTextStyles.labelSm.copyWith(
                        color: AppColors.onSurfaceVariant,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              ClayChip(
                label: posisi,
                backgroundColor: isLeader
                    ? AppColors.tertiaryContainer
                    : AppColors.primaryContainer,
                textColor: isLeader
                    ? AppColors.onTertiaryContainer
                    : AppColors.onPrimaryContainer,
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              ),
            ],
          ),
          if (canViewProfile) ...[
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: GestureDetector(
                onTap: () => _openMemberProfile(idPengguna),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primaryContainer.withValues(alpha: 0.7),
                    borderRadius: BorderRadius.circular(9999),
                  ),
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
                      const SizedBox(width: 4),
                      const Icon(
                        Icons.arrow_forward_rounded,
                        size: 13,
                        color: AppColors.primary,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildDocumentsSection() {
    final t = _team!;
    final dokumen = (t['dokumen_pendukung'] as List<dynamic>? ?? []);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Divider(height: 1, color: AppColors.outlineVariant),
        const SizedBox(height: 16),
        Text('Dokumen Pendukung', style: AppTextStyles.titleMd),
        const SizedBox(height: 10),
        if (dokumen.isEmpty)
          ClayCard(
            borderRadius: 28,
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                const Icon(
                  Icons.insert_drive_file_outlined,
                  size: 18,
                  color: AppColors.textMuted,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Tidak ada dokumen pendukung dilampirkan.',
                    style: AppTextStyles.bodyMd.copyWith(
                      color: AppColors.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
          )
        else
          ...dokumen.map((d) {
            final namaFile = (d['nama_file'] ?? 'Berkas Pendukung').toString();
            final pathFile = (d['path_file'] ?? '').toString();
            final jenis =
                (d['jenis_dokumen'] ?? 'dokumen').toString().toLowerCase();
            final fileUrl = _resolveFileUrl(pathFile);
            final isImage = jenis == 'poster' ||
                pathFile.endsWith('.jpg') ||
                pathFile.endsWith('.jpeg') ||
                pathFile.endsWith('.png') ||
                pathFile.endsWith('.webp');

            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: ClayCard(
                borderRadius: 28,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
                child: Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: AppColors.tertiaryContainer,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        isImage
                            ? Icons.image_outlined
                            : Icons.description_outlined,
                        color: AppColors.onTertiaryContainer,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            namaFile,
                            style: AppTextStyles.labelMd,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            isImage ? 'Gambar Poster' : 'Dokumen PDF',
                            style: AppTextStyles.labelSm.copyWith(
                              color: AppColors.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    ClayIconButton(
                      icon: Icons.download_rounded,
                      iconColor: AppColors.primary,
                      tooltip: 'Buka Dokumen',
                      onPressed: () {
                        if (isImage && fileUrl.isNotEmpty) {
                          _showImagePreviewDialog(fileUrl, namaFile);
                        } else {
                          _openExternalFile(namaFile, fileUrl);
                        }
                      },
                    ),
                  ],
                ),
              ),
            );
          }),
      ],
    );
  }

  Future<void> _openExternalFile(String namaFile, String url) async {
    final uri = Uri.tryParse(url);
    if (uri != null && await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
      return;
    }
    if (!mounted) return;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Dokumen Pendukung'),
        content: Text('$namaFile\n\n$url'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  Widget _buildStickyBottomBar() {
    final t = _team!;
    final userStatus = t['user_status'] as Map<String, dynamic>? ?? {};
    final isPembuat = userStatus['is_pembuat'] == true;
    final isAnggota = userStatus['is_anggota'] == true;
    final hasPending = userStatus['has_pending_application'] == true;
    final statusTim = (t['status_tim'] as String? ?? 'terbuka').toLowerCase();
    final isClosed = statusTim == 'ditutup';
    final allPositionsFull = _areAllPositionsFull(t);

    final isDisabled =
        isPembuat || isAnggota || hasPending || isClosed || allPositionsFull;

    String buttonLabel = 'Ajukan Bergabung';
    if (isPembuat) {
      buttonLabel = 'Anda adalah Pembuat Tim';
    } else if (isAnggota) {
      buttonLabel = 'Anda Sudah Bergabung';
    } else if (hasPending) {
      buttonLabel = 'Menunggu Konfirmasi';
    } else if (isClosed) {
      buttonLabel = 'Perekrutan Telah Ditutup';
    } else if (allPositionsFull) {
      buttonLabel = 'Semua Posisi Telah Terisi';
    }

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            AppColors.surfaceAlt.withValues(alpha: 0),
            AppColors.surfaceAlt.withValues(alpha: 0.94),
            AppColors.surfaceAlt,
          ],
        ),
      ),
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 20),
      child: SafeArea(
        top: false,
        child: ClayButton(
          label: buttonLabel,
          variant: isDisabled
              ? ClayButtonVariant.secondary
              : ClayButtonVariant.primary,
          onPressed: isDisabled ? null : () => _handleAjukanBergabung(),
        ),
      ),
    );
  }

  void _handleAjukanBergabung({String? initialPosisi}) {
    if (_team == null) return;
    final t = _team!;
    final rawKebutuhan = (t['kebutuhan_tim'] as List<dynamic>? ?? []);
    final availableKebutuhan = rawKebutuhan.where((k) {
      final quota = _quotaForPosition(k);
      final filled = _filledCountForPosition(t, k);
      return filled < quota;
    }).toList();
    final kebutuhan =
        availableKebutuhan.isNotEmpty ? availableKebutuhan : rawKebutuhan;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return TeamApplicationBottomSheet(
          idTim: widget.idTim,
          namaTim: (t['nama_tim'] ?? 'Tim').toString(),
          kebutuhanTim: kebutuhan,
          initialPosisi: initialPosisi,
          onSuccess: (posisi) {
            setState(() {
              if (_team != null && _team!['user_status'] is Map) {
                (_team!['user_status'] as Map)['has_pending_application'] =
                    true;
              }
            });
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  'Lamaran untuk posisi "$posisi" berhasil dikirim!',
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _showImagePreviewDialog(String url, String title) {
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.all(16),
        child: Stack(
          alignment: Alignment.center,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: Image.network(
                url,
                fit: BoxFit.contain,
                errorBuilder: (_, _, _) => ClayCard(
                  child: const Text('Gagal menampilkan poster.'),
                ),
              ),
            ),
            Positioned(
              top: 8,
              right: 8,
              child: ClayIconButton(
                icon: Icons.close_rounded,
                onPressed: () => Navigator.pop(ctx),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSkeletonLoading() {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          ClayCard(
            borderRadius: 28,
            padding: const EdgeInsets.all(16),
            child: const SizedBox(
              height: 200,
              child: Center(
                child: CircularProgressIndicator(color: AppColors.primary),
              ),
            ),
          ),
          const SizedBox(height: 16),
          ClayCard(
            borderRadius: 28,
            padding: const EdgeInsets.all(16),
            child: const SizedBox(height: 80),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: ClayCard(
          borderRadius: 28,
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Clay3DBadgeIcon(
                icon: Icons.cloud_off_rounded,
                isDanger: true,
                size: 64,
              ),
              const SizedBox(height: 14),
              Text('Gagal Memuat Detail Tim', style: AppTextStyles.headlineMd),
              const SizedBox(height: 6),
              Text(
                _errorMessage ?? 'Terjadi kesalahan pada jaringan server.',
                style: AppTextStyles.bodyMd.copyWith(
                  color: AppColors.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 18),
              ClayButton(
                label: 'Coba Lagi',
                icon: Icons.refresh_rounded,
                onPressed: _fetchDetail,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
