import 'package:flutter/material.dart';
import '../../../config/app_config.dart';
import '../../../data/model/invitation_model.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/clay_widgets.dart';
import '../../core/widgets/main_header_app_bar.dart';
import '../../talent_search/widgets/team_detail_view_screen.dart';
import '../view_models/status_viewmodel.dart';

/// Tab Status — mengikuti desain Stitch ("MyTeam — Status" & "MyTeam — Undangan Masuk")
/// Menggabungkan Undangan Terkirim & Undangan Masuk dengan segmented pill clay.
class StatusHubScreen extends StatefulWidget {
  final int initialSubTab;
  final bool standalone;
  final String? highlightTeamId;
  final String? highlightTeamName;
  final String? highlightInvitationId;

  const StatusHubScreen({
    super.key,
    this.initialSubTab = 0,
    this.standalone = false,
    this.highlightTeamId,
    this.highlightTeamName,
    this.highlightInvitationId,
  });

  @override
  State<StatusHubScreen> createState() => _StatusHubScreenState();
}

class _StatusHubScreenState extends State<StatusHubScreen> {
  late int _activeSegment; // 0 = Undangan Terkirim, 1 = Undangan Masuk
  final StatusViewModel _viewModel = StatusViewModel();

  static const _sentFilters = [
    ('semua', 'Semua'),
    ('menunggu', 'Menunggu'),
    ('diterima', 'Diterima'),
    ('ditolak', 'Ditolak'),
  ];

  @override
  void initState() {
    super.initState();
    _activeSegment = widget.initialSubTab.clamp(0, 1);
    _viewModel.loadAll();
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  Future<void> _handleRespondInvitation(
    InvitationModel invitation,
    String status,
  ) async {
    final isAccepting = status == 'diterima';
    final confirmed = await showGeneralDialog<bool>(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Tutup konfirmasi undangan',
      barrierColor: AppColors.onSurface.withValues(alpha: 0.35),
      transitionDuration: const Duration(milliseconds: 240),
      transitionBuilder: (context, animation, _, child) {
        final curved = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
        );
        return FadeTransition(
          opacity: animation,
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.94, end: 1.0).animate(curved),
            child: child,
          ),
        );
      },
      pageBuilder: (ctx, _, _) => Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Material(
            color: Colors.transparent,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 380),
              child: ClayCard(
                borderRadius: 28,
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: isAccepting
                            ? AppColors.primaryContainer.withValues(alpha: 0.6)
                            : AppColors.error.withValues(alpha: 0.2),
                      ),
                      child: Clay3DBadgeIcon(
                        icon: isAccepting
                            ? Icons.check_circle_rounded
                            : Icons.cancel_rounded,
                        isDanger: !isAccepting,
                        size: 76,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      isAccepting ? 'Terima Undangan?' : 'Tolak Undangan?',
                      style: AppTextStyles.headlineMd,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      isAccepting
                          ? 'Kamu akan bergabung sebagai ${invitation.posisiTawaran} di ${invitation.namaTim}.'
                          : 'Kamu akan menolak undangan sebagai ${invitation.posisiTawaran} di ${invitation.namaTim}.',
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
                            onPressed: () => Navigator.pop(ctx, false),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ClayButton(
                            label: isAccepting ? 'Ya, Terima' : 'Ya, Tolak',
                            variant: isAccepting
                                ? ClayButtonVariant.primary
                                : ClayButtonVariant.danger,
                            onPressed: () => Navigator.pop(ctx, true),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );

    if (confirmed != true) return;

    try {
      final msg = await _viewModel.respondInvitation(
        idUndangan: invitation.idUndangan,
        status: status,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(msg),
          backgroundColor:
              isAccepting ? AppColors.primary : AppColors.dangerEnd,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceFirst('Exception: ', '')),
          backgroundColor: AppColors.dangerEnd,
        ),
      );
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

  String _formatDate(String raw) {
    if (raw.trim().isEmpty) return '-';
    try {
      final dt = DateTime.parse(raw).toLocal();
      const months = [
        'Jan',
        'Feb',
        'Mar',
        'Apr',
        'Mei',
        'Jun',
        'Jul',
        'Agu',
        'Sep',
        'Okt',
        'Nov',
        'Des',
      ];
      return '${dt.day} ${months[dt.month - 1]} ${dt.year}';
    } catch (_) {
      return raw;
    }
  }

  /// Memilih TEPAT SATU index item yang paling cocok dengan notifikasi yang ditekan.
  int _resolveHighlightedIndex<T>(
    List<T> list, {
    required String? Function(T item) getInvitationId,
    required String? Function(T item) getTeamId,
    required String? Function(T item) getTeamName,
  }) {
    if (list.isEmpty) return -1;

    final hInv = widget.highlightInvitationId?.trim();
    if (hInv != null && hInv.isNotEmpty) {
      for (var i = 0; i < list.length; i++) {
        if (getInvitationId(list[i])?.trim() == hInv) return i;
      }
    }

    final hTeamId = widget.highlightTeamId?.trim();
    if (hTeamId != null && hTeamId.isNotEmpty) {
      for (var i = 0; i < list.length; i++) {
        if (getTeamId(list[i])?.trim() == hTeamId) return i;
      }
    }

    final hName = widget.highlightTeamName?.trim().toLowerCase();
    if (hName != null && hName.isNotEmpty) {
      for (var i = 0; i < list.length; i++) {
        if (getTeamName(list[i])?.trim().toLowerCase() == hName) return i;
      }
    }
    return -1;
  }

  @override
  Widget build(BuildContext context) {
    final content = ListenableBuilder(
      listenable: _viewModel,
      builder: (context, _) {
        final pendingInvites = _viewModel.pendingInvitationsCount;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (widget.standalone)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
                child: ClaySubPageHeader(
                  title: _activeSegment == 1
                      ? 'Undangan Masuk'
                      : 'Status Undangan',
                  actions: [
                    ClayIconButton(
                      icon: Icons.refresh_rounded,
                      tooltip: 'Segarkan',
                      onPressed: _viewModel.loadAll,
                    ),
                  ],
                ),
              )
            else
              // Header seragam (MainHeaderAppBar) sama seperti Profil
              MainHeaderAppBar(
                subtitle: 'Status Undangan',
                onRefresh: _viewModel.loadAll,
              ),
            const SizedBox(height: 6),

              // Clay segmented control (Undangan Terkirim | Undangan Masuk)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: ClayInsetBox(
                  borderRadius: 999,
                  padding: const EdgeInsets.all(6),
                  child: Row(
                    children: [
                      _buildSegmentedTab(
                        index: 0,
                        label: 'Undangan Terkirim',
                      ),
                      _buildSegmentedTab(
                        index: 1,
                        label: 'Undangan Masuk',
                        badgeCount: pendingInvites,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              Expanded(
                child: _activeSegment == 0
                    ? _buildUndanganTerkirimBody()
                    : _buildUndanganMasukBody(),
              ),
            ],
          );
        },
      );

    if (widget.standalone) {
      return Scaffold(
        backgroundColor: AppColors.surface,
        body: ClayBackground(
          child: SafeArea(
            bottom: false,
            child: content,
          ),
        ),
      );
    }
    return content;
  }

  Widget _buildSegmentedTab({
    required int index,
    required String label,
    int badgeCount = 0,
  }) {
    final active = _activeSegment == index;
    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => setState(() => _activeSegment = index),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
          decoration: BoxDecoration(
            gradient: active ? AppColors.primaryButtonGradient : null,
            borderRadius: BorderRadius.circular(999),
            boxShadow: active
                ? [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.34),
                      blurRadius: 16,
                      spreadRadius: -4,
                      offset: const Offset(0, 6),
                    ),
                  ]
                : null,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: Text(
                  label,
                  style: AppTextStyles.labelMd.copyWith(
                    color: active ? Colors.white : AppColors.onSurfaceVariant,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (badgeCount > 0) ...[
                const SizedBox(width: 6),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 7, vertical: 1),
                  decoration: BoxDecoration(
                    color: active ? Colors.white : AppColors.primary,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    '$badgeCount',
                    style: AppTextStyles.labelSm.copyWith(
                      color: active ? AppColors.primary : Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  // ── TAB 0: UNDANGAN TERKIRIM (Stitch: MyTeam — Status) ─────────────────────
  Widget _buildUndanganTerkirimBody() {
    final totalSent = _viewModel.sentInvitations.length;
    final pendingSent = _viewModel.pendingSentInvitationsCount;
    final acceptedSent = _viewModel.acceptedSentInvitationsCount;
    final rejectedSent = _viewModel.rejectedSentInvitationsCount;
    final filteredSent = _viewModel.filteredSentInvitations;

    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: _viewModel.loadSentInvitations,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(
          parent: BouncingScrollPhysics(),
        ),
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 112),
        children: [
          // 4-column summary cards
          Row(
            children: [
              _summaryBox('$totalSent', 'Total', AppColors.onSurface),
              const SizedBox(width: 8),
              _summaryBox(
                '$pendingSent',
                'Menunggu',
                AppColors.onSecondaryContainer,
              ),
              const SizedBox(width: 8),
              _summaryBox(
                '$acceptedSent',
                'Diterima',
                AppColors.primary,
              ),
              const SizedBox(width: 8),
              _summaryBox(
                '$rejectedSent',
                'Ditolak',
                AppColors.statusDangerText,
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Status Filter Chips
          SizedBox(
            height: 44,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: _sentFilters.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, idx) {
                final (key, label) = _sentFilters[idx];
                final selected = _viewModel.activeSentInvitationFilter == key;
                return GestureDetector(
                  onTap: () => _viewModel.setSentInvitationFilter(key),
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      gradient: selected
                          ? AppColors.primaryButtonGradient
                          : AppColors.cardGradient,
                      borderRadius: BorderRadius.circular(999),
                      border: selected
                          ? null
                          : Border.all(
                              color: Colors.white.withValues(alpha: 0.9),
                              width: 1.5,
                            ),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primary.withValues(
                            alpha: selected ? 0.30 : 0.10,
                          ),
                          blurRadius: 14,
                          spreadRadius: -4,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      label,
                      style: AppTextStyles.labelMd.copyWith(
                        color: selected ? Colors.white : AppColors.onSurface,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 16),

          if (_viewModel.isLoadingSentInvitations)
            const Padding(
              padding: EdgeInsets.only(top: 40),
              child: Center(
                child: CircularProgressIndicator(color: AppColors.primary),
              ),
            )
          else if (_viewModel.errorSentInvitations != null)
            ClayCard(
              borderRadius: 28,
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  const Clay3DBadgeIcon(
                    icon: Icons.error_outline_rounded,
                    isDanger: true,
                    size: 56,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Gagal Memuat Undangan Terkirim',
                    style: AppTextStyles.titleMd,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _viewModel.errorSentInvitations!,
                    style: AppTextStyles.bodyMd.copyWith(
                      color: AppColors.onSurfaceVariant,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  ClayButton(
                    label: 'Coba Lagi',
                    icon: Icons.refresh_rounded,
                    onPressed: _viewModel.loadSentInvitations,
                  ),
                ],
              ),
            )
          else if (filteredSent.isEmpty)
            ClayCard(
              borderRadius: 28,
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  const Clay3DBadgeIcon(
                    icon: Icons.send_rounded,
                    size: 64,
                  ),
                  const SizedBox(height: 14),
                  Text(
                    _viewModel.sentInvitations.isEmpty
                        ? 'Belum Ada Undangan Terkirim'
                        : 'Tidak Ada Undangan dengan Status Ini',
                    style: AppTextStyles.headlineMd,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _viewModel.sentInvitations.isEmpty
                        ? 'Undangan yang kamu kirim melalui fitur Undang ke Tim akan muncul dan terpantau di sini.'
                        : 'Coba pilih filter status lain untuk melihat daftar undangan terkirim.',
                    style: AppTextStyles.bodyMd.copyWith(
                      color: AppColors.onSurfaceVariant,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            )
          else ...() {
            final orderedSent = List<Map<String, dynamic>>.from(filteredSent);
            final matchIdx = _resolveHighlightedIndex<Map<String, dynamic>>(
              orderedSent,
              getInvitationId: (a) =>
                  (a['id_pengajuan_anggota'] ?? a['id_undangan'])?.toString(),
              getTeamId: (a) => (a['id_tim'] ?? a['tim']?['id_tim'])?.toString(),
              getTeamName: (a) =>
                  (a['nama_tim'] ?? a['tim']?['nama_tim'])?.toString(),
            );
            Map<String, dynamic>? highlightedSent;
            if (matchIdx >= 0) {
              highlightedSent = orderedSent.removeAt(matchIdx);
              orderedSent.insert(0, highlightedSent);
            }
            return orderedSent.map(
              (inv) => Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: _buildSentInvitationCard(
                  inv,
                  isHighlighted: identical(inv, highlightedSent),
                ),
              ),
            );
          }(),
        ],
      ),
    );
  }

  Widget _summaryBox(String value, String label, Color color) {
    return Expanded(
      child: ClayCard(
        borderRadius: 20,
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
        child: Column(
          children: [
            Text(
              value,
              style: AppTextStyles.headlineMd.copyWith(color: color),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: AppTextStyles.labelSm.copyWith(
                color: label == 'Total' ? AppColors.onSurfaceVariant : color,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSentInvitationCard(
    Map<String, dynamic> inv, {
    bool isHighlighted = false,
  }) {
    final idTim = (inv['id_tim'] ?? inv['tim']?['id_tim'] ?? '').toString();
    final namaTim =
        (inv['nama_tim'] ?? inv['tim']?['nama_tim'] ?? 'Tim').toString();
    final namaKegiatan =
        (inv['nama_kegiatan'] ?? inv['tim']?['nama_kegiatan'] ?? '').toString();
    final namaCalon = (inv['nama_calon'] ??
            inv['nama_pengguna'] ??
            inv['penerima']?['nama_pengguna'] ??
            'Calon Anggota')
        .toString();
    final prodiCalon = (inv['prodi_calon'] ??
            inv['program_studi'] ??
            inv['penerima']?['program_studi'] ??
            '')
        .toString();
    final fotoCalon = (inv['foto_calon'] ??
            inv['foto_profil'] ??
            inv['penerima']?['foto_profil'])
        ?.toString();
    final posisi = (inv['posisi'] ?? inv['posisi_tawaran'] ?? '-').toString();
    final pesan =
        (inv['pesan_pengajuan'] ?? inv['pesan_ajakan'] ?? '').toString();
    final waktu =
        (inv['waktu_pengajuan'] ?? inv['created_at'] ?? '').toString();
    final status =
        (inv['status_pengajuan'] ?? 'menunggu').toString().toLowerCase();

    final isDiterima = status == 'diterima';
    final isDitolak = status == 'ditolak';
    final Color badgeBg;
    final Color badgeFg;
    final IconData badgeIcon;
    final String badgeText;

    if (isDiterima) {
      badgeBg = AppColors.primary;
      badgeFg = Colors.white;
      badgeIcon = Icons.check_rounded;
      badgeText = 'Diterima';
    } else if (isDitolak) {
      badgeBg = AppColors.error;
      badgeFg = AppColors.onError;
      badgeIcon = Icons.close_rounded;
      badgeText = 'Ditolak';
    } else {
      badgeBg = AppColors.secondary;
      badgeFg = AppColors.onSecondary;
      badgeIcon = Icons.schedule_rounded;
      badgeText = 'Menunggu';
    }

    final fotoUrl = _resolveUrl(fotoCalon);

    return ClayCard(
      borderRadius: 28,
      padding: const EdgeInsets.all(16),
      borderColor: isHighlighted ? AppColors.primary : null,
      onTap: idTim.isNotEmpty
          ? () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => TeamDetailViewScreen(
                    idTim: idTim,
                    namaTim: namaTim,
                    offeredPosition: posisi,
                    invitedAt: _formatDate(waktu),
                  ),
                ),
              );
            }
          : null,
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
                  child: fotoUrl.isNotEmpty
                      ? Image.network(
                          fotoUrl,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => _senderInitial(namaCalon),
                        )
                      : _senderInitial(namaCalon),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      namaCalon,
                      style: AppTextStyles.labelLg.copyWith(
                        color: AppColors.onSurface,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      prodiCalon.isNotEmpty
                          ? prodiCalon
                          : 'Penerima undangan',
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
                icon: badgeIcon,
                label: badgeText,
                backgroundColor: badgeBg,
                textColor: badgeFg,
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            namaTim,
            style: AppTextStyles.titleMd,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          if (namaKegiatan.isNotEmpty) ...[
            const SizedBox(height: 2),
            Text(
              namaKegiatan,
              style: AppTextStyles.bodyMd.copyWith(
                color: AppColors.onSurfaceVariant,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
          if (pesan.trim().isNotEmpty) ...[
            const SizedBox(height: 10),
            ClayInsetBox(
              borderRadius: 20,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              child: Text(
                '"$pesan"',
                style: AppTextStyles.bodyMd.copyWith(
                  color: AppColors.onSurfaceVariant,
                  fontStyle: FontStyle.italic,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
          const SizedBox(height: 12),
          const Divider(height: 1, color: AppColors.outlineVariant),
          const SizedBox(height: 10),
          Row(
            children: [
              const Icon(
                Icons.work_outline_rounded,
                size: 16,
                color: AppColors.primary,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  posisi,
                  style: AppTextStyles.labelSm.copyWith(
                    color: AppColors.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                _formatDate(waktu),
                style: AppTextStyles.labelSm.copyWith(
                  color: AppColors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ── TAB 1: UNDANGAN MASUK (Stitch: MyTeam — Undangan Masuk) ──────────────
  Widget _buildUndanganMasukBody() {
    if (_viewModel.isLoadingInvitations) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.primary),
      );
    }

    if (_viewModel.errorInvitations != null) {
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
                Text('Gagal Memuat Undangan', style: AppTextStyles.titleMd),
                const SizedBox(height: 6),
                Text(
                  _viewModel.errorInvitations!,
                  style: AppTextStyles.bodyMd.copyWith(
                    color: AppColors.onSurfaceVariant,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                ClayButton(
                  label: 'Coba Lagi',
                  icon: Icons.refresh_rounded,
                  onPressed: _viewModel.loadInvitations,
                ),
              ],
            ),
          ),
        ),
      );
    }

    final invitations = List<InvitationModel>.from(_viewModel.invitations);
    final matchIdx = _resolveHighlightedIndex<InvitationModel>(
      invitations,
      getInvitationId: (a) => a.idUndangan,
      getTeamId: (a) => a.idTim,
      getTeamName: (a) => a.namaTim,
    );
    String? highlightedInvId;
    if (matchIdx >= 0) {
      final target = invitations.removeAt(matchIdx);
      invitations.insert(0, target);
      highlightedInvId = target.idUndangan;
    }
    if (invitations.isEmpty) {
      return RefreshIndicator(
        onRefresh: _viewModel.loadInvitations,
        color: AppColors.primary,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 112),
          children: [
            ClayCard(
              borderRadius: 28,
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  const Clay3DBadgeIcon(
                    icon: Icons.mail_outline_rounded,
                    size: 64,
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'Belum Ada Undangan Masuk',
                    style: AppTextStyles.headlineMd,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Saat ketua tim mengundang kamu untuk bergabung, daftar undangannya akan muncul di sini.',
                    style: AppTextStyles.bodyMd.copyWith(
                      color: AppColors.onSurfaceVariant,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _viewModel.loadInvitations,
      color: AppColors.primary,
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(
          parent: BouncingScrollPhysics(),
        ),
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 112),
        itemCount: invitations.length,
        separatorBuilder: (_, _) => const SizedBox(height: 14),
        itemBuilder: (context, index) => _buildInvitationCard(
          invitations[index],
          isHighlighted: highlightedInvId != null &&
              invitations[index].idUndangan == highlightedInvId,
        ),
      ),
    );
  }

  Widget _buildInvitationCard(
    InvitationModel item, {
    bool isHighlighted = false,
  }) {
    final isPending = item.isMenunggu;
    final isProcessing = _viewModel.isProcessing(item.idUndangan);
    final fotoUrl = _resolveUrl(item.fotoPembuat);

    return ClayCard(
      borderRadius: 28,
      padding: const EdgeInsets.all(16),
      borderColor: isHighlighted ? AppColors.primary : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header: Sender avatar + name + date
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
                  child: fotoUrl.isNotEmpty
                      ? Image.network(
                          fotoUrl,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) =>
                              _senderInitial(item.namaPembuat),
                        )
                      : _senderInitial(item.namaPembuat),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.namaPembuat,
                      style: AppTextStyles.labelLg.copyWith(
                        color: AppColors.onSurface,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      'Mengundang kamu',
                      style: AppTextStyles.labelSm.copyWith(
                        color: AppColors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                _formatDate(item.createdAt),
                style: AppTextStyles.labelSm.copyWith(
                  color: AppColors.onSurfaceVariant,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Team title + offered position pill
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(item.namaTim, style: AppTextStyles.titleMd),
              ),
              const SizedBox(width: 8),
              ClayChip(
                label: item.posisiTawaran,
                backgroundColor: AppColors.tertiaryContainer,
                textColor: AppColors.onTertiaryContainer,
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              ),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            item.namaKegiatan,
            style: AppTextStyles.bodyMd.copyWith(
              color: AppColors.onSurfaceVariant,
            ),
          ),

          if (item.pesanAjakan.trim().isNotEmpty) ...[
            const SizedBox(height: 12),
            ClayInsetBox(
              borderRadius: 20,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Text(
                '"${item.pesanAjakan}"',
                style: AppTextStyles.bodyMd.copyWith(
                  color: AppColors.onSurfaceVariant,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ),
          ],
          const SizedBox(height: 10),

          // Lihat Detail Tim link
          Align(
            alignment: Alignment.centerRight,
            child: GestureDetector(
              onTap: () async {
                final action = await Navigator.push<String>(
                  context,
                  MaterialPageRoute(
                    builder: (_) => TeamDetailViewScreen(
                      idTim: item.idTim,
                      namaTim: item.namaTim,
                      offeredPosition: item.posisiTawaran,
                      inviterName: item.namaPembuat,
                      inviterPhoto: item.fotoPembuat,
                      invitedAt: _formatDate(item.createdAt),
                      canRespond: isPending,
                    ),
                  ),
                );
                if (!mounted) return;
                if (action == 'diterima' || action == 'ditolak') {
                  await _handleRespondInvitation(item, action!);
                }
              },
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.open_in_new_rounded,
                    size: 15,
                    color: AppColors.primary,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    'Lihat Detail Tim',
                    style: AppTextStyles.labelSm.copyWith(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 10),
          if (isPending)
            Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: isProcessing
                        ? null
                        : () => _handleRespondInvitation(item, 'ditolak'),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      decoration: BoxDecoration(
                        gradient: AppColors.cardGradient,
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.9),
                          width: 1.5,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primary.withValues(alpha: 0.12),
                            blurRadius: 16,
                            spreadRadius: -4,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.close_rounded,
                            size: 18,
                            color: AppColors.onError,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'Tolak',
                            style: AppTextStyles.labelMd.copyWith(
                              color: AppColors.onError,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ClayButton(
                    label: 'Terima',
                    icon: Icons.check_rounded,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    fontSize: 13,
                    isLoading: isProcessing,
                    onPressed: isProcessing
                        ? null
                        : () => _handleRespondInvitation(item, 'diterima'),
                  ),
                ),
              ],
            )
          else
            Align(
              alignment: Alignment.centerRight,
              child: ClayChip(
                icon: item.isDiterima
                    ? Icons.check_circle_rounded
                    : Icons.cancel_rounded,
                label: item.isDiterima ? 'Diterima' : 'Ditolak',
                backgroundColor: item.isDiterima
                    ? AppColors.primary
                    : AppColors.error,
                textColor: item.isDiterima ? Colors.white : AppColors.onError,
              ),
            ),
        ],
      ),
    );
  }

  Widget _senderInitial(String name) {
    final c = name.trim().isNotEmpty ? name.trim()[0].toUpperCase() : 'K';
    return Center(
      child: Text(
        c,
        style: AppTextStyles.labelMd.copyWith(color: AppColors.primary),
      ),
    );
  }
}
