import 'dart:convert';
import 'package:flutter/material.dart';
import '../../../config/api_endpoints.dart';
import '../../../config/app_config.dart';
import '../../../data/services/legacy_api_client.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/clay_widgets.dart';
import '../../profile/widgets/profile_screen.dart';

/// Detail Tim dari Undangan Masuk — mengikuti desain Stitch ("MyTeam — Detail Tim Undangan")
class TeamDetailViewScreen extends StatefulWidget {
  final String idTim;
  final String namaTim;
  final String? offeredPosition;
  final String? inviterName;
  final String? inviterPhoto;
  final String? invitedAt;
  final bool canRespond;

  const TeamDetailViewScreen({
    super.key,
    required this.idTim,
    required this.namaTim,
    this.offeredPosition,
    this.inviterName,
    this.inviterPhoto,
    this.invitedAt,
    this.canRespond = false,
  });

  @override
  State<TeamDetailViewScreen> createState() => _TeamDetailViewScreenState();
}

class _TeamDetailViewScreenState extends State<TeamDetailViewScreen> {
  Map<String, dynamic>? _team;
  bool _isLoading = true;
  String? _errorMsg;

  @override
  void initState() {
    super.initState();
    _loadDetail();
  }

  Future<void> _loadDetail() async {
    if (!mounted) return;
    setState(() {
      _isLoading = true;
      _errorMsg = null;
    });
    try {
      final resp = await ApiClient.get(
        ApiEndpoints.teamFeedDetail(widget.idTim),
      );
      final json = jsonDecode(resp.body) as Map<String, dynamic>;
      if (resp.statusCode == 200 && json['success'] == true) {
        if (mounted) {
          setState(() => _team = json['data'] as Map<String, dynamic>);
        }
      } else {
        throw Exception(json['message'] ?? 'Gagal memuat detail tim.');
      }
    } catch (e) {
      if (mounted) {
        setState(
          () => _errorMsg = e.toString().replaceFirst('Exception: ', ''),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  String _resolveUrl(String? path) {
    if (path == null || path.trim().isEmpty) return '';
    final trimmed = path.trim();
    if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
      return trimmed;
    }
    final cleanPath = trimmed.startsWith('/') ? trimmed.substring(1) : trimmed;
    final rootUrl = AppConfig.baseUrl.replaceAll('/api/v1', '');
    if (cleanPath.startsWith('storage/')) return '$rootUrl/$cleanPath';
    return '$rootUrl/storage/$cleanPath';
  }

  @override
  Widget build(BuildContext context) {
    final title =
        _isLoading ? widget.namaTim : (_team?['nama_tim'] ?? widget.namaTim);
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: ClayBackground(
        child: SafeArea(
          bottom: false,
          child: Stack(
            children: [
              Column(
                children: [
                  ClaySubPageHeader(title: title.toString()),
                  Expanded(
                    child: _isLoading
                        ? const Center(
                            child: CircularProgressIndicator(
                              color: AppColors.primary,
                            ),
                          )
                        : _errorMsg != null
                            ? _buildError()
                            : _buildContent(),
                  ),
                ],
              ),
              if (widget.canRespond && !_isLoading && _team != null)
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: Container(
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
                    padding: const EdgeInsets.fromLTRB(24, 18, 24, 20),
                    child: SafeArea(
                      top: false,
                      child: Row(
                        children: [
                          Expanded(
                            child: ClayButton(
                              label: 'Tolak',
                              icon: Icons.close_rounded,
                              variant: ClayButtonVariant.secondary,
                              onPressed: () =>
                                  Navigator.pop(context, 'ditolak'),
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: ClayButton(
                              label: 'Terima',
                              icon: Icons.check_rounded,
                              onPressed: () =>
                                  Navigator.pop(context, 'diterima'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildContent() {
    final t = _team!;
    final kategori = t['kategori_kegiatan'] as String? ?? 'Lomba';
    final status = (t['status_tim'] as String? ?? 'terbuka').toLowerCase();
    final isOpen = status == 'terbuka';
    final namaKegiatan = t['nama_kegiatan'] as String? ?? '';
    final deskripsi = t['deskripsi'] as String? ?? '';
    final pembuat = t['pembuat_tim'] as Map<String, dynamic>? ?? {};
    final namaPembuat = (widget.inviterName ??
            pembuat['nama_pengguna'] ??
            t['nama_pengguna'] ??
            'Ketua Tim')
        .toString();
    final idPembuat =
        (pembuat['id_pengguna'] ?? t['id_pengguna'])?.toString().trim() ?? '';
    final fotoPembuat = _resolveUrl(
      widget.inviterPhoto ??
          (pembuat['foto_profil'] ?? t['foto_profil'])?.toString(),
    );
    final kebutuhan = (t['kebutuhan_tim'] as List<dynamic>? ?? [])
        .map((e) => e as Map<String, dynamic>)
        .toList();
    final anggota = (t['anggota_tim'] as List<dynamic>? ?? [])
        .map((e) => e as Map<String, dynamic>)
        .toList();

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: EdgeInsets.fromLTRB(24, 8, 24, widget.canRespond ? 112 : 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Summary Card
          ClayCard(
            borderRadius: 28,
            padding: const EdgeInsets.all(16),
            child: Column(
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
                    ),
                    ClayChip(
                      icon: isOpen
                          ? Icons.check_circle_rounded
                          : Icons.lock_rounded,
                      label: isOpen ? 'Terbuka' : 'Ditutup',
                      backgroundColor: isOpen
                          ? AppColors.primaryContainer
                          : AppColors.statusDangerBg,
                      textColor: isOpen
                          ? AppColors.onPrimaryContainer
                          : AppColors.statusDangerText,
                    ),
                    if (widget.offeredPosition != null &&
                        widget.offeredPosition!.isNotEmpty)
                      ClayChip(
                        label: 'Ditawarkan: ${widget.offeredPosition}',
                        backgroundColor: AppColors.secondaryContainer,
                        textColor: AppColors.onSecondaryContainer,
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  t['nama_tim']?.toString() ?? widget.namaTim,
                  style: AppTextStyles.headlineMd,
                ),
                if (namaKegiatan.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    namaKegiatan,
                    style: AppTextStyles.bodyMd.copyWith(
                      color: AppColors.onSurfaceVariant,
                    ),
                  ),
                ],
                const SizedBox(height: 14),
                Semantics(
                  button: idPembuat.isNotEmpty,
                  label: 'Lihat profil $namaPembuat',
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: idPembuat.isEmpty
                        ? null
                        : () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => ProfileScreen(
                                  idPenggunaOverride: idPembuat,
                                ),
                              ),
                            );
                          },
                    child: ClayInsetBox(
                      borderRadius: 20,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      child: Row(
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
                              child: fotoPembuat.isNotEmpty
                                  ? Image.network(
                                      fotoPembuat,
                                      fit: BoxFit.cover,
                                      errorBuilder: (_, _, _) =>
                                          _initial(namaPembuat),
                                    )
                                  : _initial(namaPembuat),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Pembuat Tim',
                                  style: AppTextStyles.labelSm.copyWith(
                                    color: AppColors.onSurfaceVariant,
                                  ),
                                ),
                                Text(
                                  namaPembuat,
                                  style: AppTextStyles.labelLg.copyWith(
                                    color: AppColors.onSurface,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                          if (widget.invitedAt != null &&
                              widget.invitedAt!.isNotEmpty)
                            Text(
                              widget.invitedAt!,
                              style: AppTextStyles.labelSm.copyWith(
                                color: AppColors.onSurfaceVariant,
                              ),
                            ),
                          const SizedBox(width: 8),
                          const Icon(
                            Icons.arrow_forward_ios_rounded,
                            size: 14,
                            color: AppColors.onSurfaceVariant,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          if (deskripsi.isNotEmpty) ...[
            const SizedBox(height: 16),
            ClayCard(
              borderRadius: 28,
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.info_outline_rounded,
                        size: 18,
                        color: AppColors.primary,
                      ),
                      const SizedBox(width: 8),
                      Text('Tentang Tim', style: AppTextStyles.titleMd),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    deskripsi,
                    style: AppTextStyles.bodyMd.copyWith(
                      color: AppColors.onSurfaceVariant,
                      height: 1.55,
                    ),
                  ),
                ],
              ),
            ),
          ],

          if (kebutuhan.isNotEmpty) ...[
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Posisi yang Dibutuhkan', style: AppTextStyles.titleMd),
                Text(
                  '${kebutuhan.length} posisi',
                  style: AppTextStyles.labelSm.copyWith(
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            ...kebutuhan.map((k) {
              final posisi =
                  (k['posisi_dibutuhkan'] ?? k['posisi'] ?? 'Anggota')
                      .toString();
              final jumlah =
                  (k['jumlah_anggota_dibutuhkan'] ?? k['jumlah_dibutuhkan'] ?? 1)
                      as num;
              final terisi = (k['jumlah_terisi'] as num?) ?? 0;
              final progress =
                  jumlah > 0 ? (terisi / jumlah).clamp(0.0, 1.0) : 0.0;
              final skills = (k['keahlian_dibutuhkan'] ?? '')
                  .toString()
                  .split(',')
                  .map((s) => s.trim())
                  .where((s) => s.isNotEmpty)
                  .toList();
              final isOffered = widget.offeredPosition != null &&
                  widget.offeredPosition!.trim().toLowerCase() ==
                      posisi.trim().toLowerCase();

              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: ClayCard(
                  borderRadius: 28,
                  borderColor: isOffered ? AppColors.primary : null,
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Wrap(
                              crossAxisAlignment: WrapCrossAlignment.center,
                              spacing: 8,
                              runSpacing: 4,
                              children: [
                                Text(posisi, style: AppTextStyles.titleMd),
                                if (isOffered)
                                  ClayChip(
                                    label: 'Posisi Undangan',
                                    backgroundColor: AppColors.primaryContainer,
                                    textColor: AppColors.primary,
                                  ),
                              ],
                            ),
                          ),
                          Text(
                            '$terisi/${jumlah.toInt()} terisi',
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
                                ),
                              )
                              .toList(),
                        ),
                      ],
                      const SizedBox(height: 10),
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
                                colors: [
                                  Color(0xFF60A5FA),
                                  AppColors.primaryMid,
                                ],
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

          if (anggota.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              'Anggota Tim (${anggota.length})',
              style: AppTextStyles.titleMd,
            ),
            const SizedBox(height: 10),
            ClayCard(
              borderRadius: 28,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Column(
                children: anggota.asMap().entries.map((entry) {
                  final a = entry.value;
                  final idPengguna = a['id_pengguna']?.toString().trim() ?? '';
                  final nama = a['nama_pengguna']?.toString() ?? 'Anggota';
                  final posisi = a['posisi']?.toString() ?? 'Anggota Tim';
                  return Column(
                    children: [
                      if (entry.key > 0)
                        const Divider(
                          height: 1,
                          color: AppColors.outlineVariant,
                        ),
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                CircleAvatar(
                                  radius: 18,
                                  backgroundColor: AppColors.primaryContainer,
                                  child: _initial(nama),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    nama,
                                    style: AppTextStyles.labelLg.copyWith(
                                      color: AppColors.onSurface,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                ClayChip(
                                  label: posisi,
                                  backgroundColor: AppColors.primaryContainer,
                                  textColor: AppColors.onPrimaryContainer,
                                ),
                              ],
                            ),
                            if (idPengguna.isNotEmpty) ...[
                              const SizedBox(height: 8),
                              Align(
                                alignment: Alignment.centerRight,
                                child: GestureDetector(
                                  onTap: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => ProfileScreen(
                                          idPenggunaOverride: idPengguna,
                                        ),
                                      ),
                                    );
                                  },
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 5,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.primaryContainer
                                          .withValues(alpha: 0.7),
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
                      ),
                    ],
                  );
                }).toList(),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _initial(String name) {
    final c = name.trim().isNotEmpty ? name.trim()[0].toUpperCase() : 'K';
    return Center(
      child: Text(
        c,
        style: AppTextStyles.labelMd.copyWith(color: AppColors.primary),
      ),
    );
  }

  Widget _buildError() {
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
                icon: Icons.error_outline_rounded,
                isDanger: true,
                size: 60,
              ),
              const SizedBox(height: 12),
              Text('Gagal Memuat Detail', style: AppTextStyles.titleMd),
              const SizedBox(height: 6),
              Text(
                _errorMsg!,
                style: AppTextStyles.bodyMd.copyWith(
                  color: AppColors.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              ClayButton(
                label: 'Coba Lagi',
                onPressed: _loadDetail,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
