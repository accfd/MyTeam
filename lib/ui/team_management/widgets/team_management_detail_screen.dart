import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/clay_widgets.dart';
import '../../../config/app_config.dart';
import '../../../data/model/team_model.dart';
import '../../../data/services/status_service.dart';
import '../../../data/services/team_feed_service.dart';
import '../view_models/team_management_viewmodel.dart';
import 'team_category_badge.dart';
import 'team_status_badge.dart';
import 'team_management_edit_modal.dart';
import '../../team_feed/widgets/team_applications_screen.dart';
import '../../talent_search/widgets/talent_search_screen.dart';
import '../../profile/widgets/profile_screen.dart';

/// Halaman Detail Tim Ketua — Stitch "MyTeam — Detail Tim Ketua" (FR-09)
class TeamManagementDetailScreen extends StatefulWidget {
  final String idTim;
  final TeamManagementViewModel viewModel;

  const TeamManagementDetailScreen({
    super.key,
    required this.idTim,
    required this.viewModel,
  });

  @override
  State<TeamManagementDetailScreen> createState() =>
      _TeamManagementDetailScreenState();
}

class _TeamManagementDetailScreenState
    extends State<TeamManagementDetailScreen> {
  int _pendingApplicationsCount = 0;
  List<Map<String, dynamic>> _sentInvitationsForTeam = [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        widget.viewModel.loadTeamDetail(widget.idTim);
        _loadCounts();
      }
    });
  }

  Future<void> _loadCounts() async {
    try {
      final res = await TeamFeedService.fetchTeamApplications(widget.idTim);
      if (mounted) {
        setState(() {
          _pendingApplicationsCount = res.summary.menunggu;
        });
      }
    } catch (_) {}

    try {
      final sent = await StatusService.getSentInvitations();
      final teamSent = sent.where((inv) {
        final tid = (inv['id_tim'] ?? inv['tim']?['id_tim'] ?? '').toString();
        return tid == widget.idTim;
      }).toList();
      if (mounted) {
        setState(() => _sentInvitationsForTeam = teamSent);
      }
    } catch (_) {}
  }

  int get _pendingSentCount => _sentInvitationsForTeam
      .where(
        (i) => i['status_pengajuan']?.toString().toLowerCase() == 'menunggu',
      )
      .length;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: ClayBackground(
        child: SafeArea(
          bottom: false,
          child: ListenableBuilder(
            listenable: widget.viewModel,
            builder: (context, _) {
              if (widget.viewModel.isLoadingDetail) {
                return const Center(
                  child: CircularProgressIndicator(color: AppColors.primary),
                );
              }
              if (widget.viewModel.detailError != null) {
                return _buildError(widget.viewModel.detailError!);
              }
              final team = widget.viewModel.selectedTeam;
              if (team == null) {
                return const Center(child: Text('Tim tidak ditemukan'));
              }
              return _buildDetail(team);
            },
          ),
        ),
      ),
    );
  }

  Widget _buildDetail(TeamModel team) {
    final posterImages = _resolvePosterUrls(team.dokumenPendukung);
    final nonPosterDocs = team.dokumenPendukung.where((d) {
      final lower = '${d.namaFile} ${d.pathFile}'.toLowerCase();
      return !(d.jenisDokumen == 'poster' ||
          lower.endsWith('.jpg') ||
          lower.endsWith('.jpeg') ||
          lower.endsWith('.png') ||
          lower.endsWith('.webp'));
    }).toList();

    final totalKuota = team.kebutuhanTim.fold<int>(
      0,
      (s, k) => s + k.jumlahAnggotaDibutuhkan,
    );
    final maxAnggota = totalKuota > 0
        ? team.anggotaTim.length + totalKuota
        : team.anggotaTim.length;

    return Column(
      children: [
        Expanded(
          child: RefreshIndicator(
            color: AppColors.primary,
            onRefresh: () async {
              await widget.viewModel.loadTeamDetail(widget.idTim);
              await _loadCounts();
            },
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
              children: [
                // Top Bar: Back arrow, Title, Three-dot menu
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        ClayIconButton(
                          icon: Icons.arrow_back_rounded,
                          tooltip: 'Kembali',
                          onPressed: () => Navigator.pop(context),
                        ),
                        const SizedBox(width: 12),
                        Text('Detail Tim', style: AppTextStyles.headlineMd),
                      ],
                    ),
                    if (team.isOwner)
                      PopupMenuButton<String>(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                        elevation: 8,
                        color: AppColors.surfaceCard,
                        onSelected: (value) {
                          if (value == 'edit') _navigateToEdit(team);
                          if (value == 'delete') _confirmDeleteTeam(team);
                        },
                        itemBuilder: (context) => [
                          PopupMenuItem<String>(
                            value: 'edit',
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.edit_rounded,
                                  size: 20,
                                  color: AppColors.primary,
                                ),
                                const SizedBox(width: 10),
                                Text('Ubah Tim', style: AppTextStyles.labelMd),
                              ],
                            ),
                          ),
                          PopupMenuItem<String>(
                            value: 'delete',
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.delete_rounded,
                                  size: 20,
                                  color: AppColors.onError,
                                ),
                                const SizedBox(width: 10),
                                Text(
                                  'Hapus Tim',
                                  style: AppTextStyles.labelMd.copyWith(
                                    color: AppColors.onError,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                        child: Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppColors.surfaceCard,
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.9),
                              width: 1.5,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.primary.withValues(alpha: 0.12),
                                blurRadius: 16,
                                offset: const Offset(0, 6),
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.more_vert_rounded,
                            color: AppColors.onSurface,
                            size: 22,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 16),

                // Poster Card (aspect 4/3)
                ClayCard(
                  padding: const EdgeInsets.all(10),
                  borderRadius: 28,
                  child: AspectRatio(
                    aspectRatio: 4 / 3,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: posterImages.isNotEmpty
                          ? Image.network(
                              posterImages.first,
                              fit: BoxFit.cover,
                              errorBuilder: (_, _, _) => Image.asset(
                                'assets/images/default_poster.png',
                                fit: BoxFit.cover,
                              ),
                            )
                          : Image.asset(
                              'assets/images/default_poster.png',
                              fit: BoxFit.cover,
                            ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Chips & Title
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    TeamCategoryBadge(kategori: team.kategoriKegiatan),
                    TeamStatusBadge(status: team.statusTim),
                  ],
                ),
                const SizedBox(height: 10),
                Text(team.namaTim, style: AppTextStyles.headlineLg),
                const SizedBox(height: 4),
                Text(
                  team.namaKegiatan,
                  style: AppTextStyles.bodyMd.copyWith(
                    color: AppColors.onSurfaceVariant,
                  ),
                ),

                // Shortcut Cards (Pemilik only)
                if (team.isOwner) ...[
                  const SizedBox(height: 18),
                  IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(
                          child: _ShortcutCard(
                            icon: Icons.inbox_rounded,
                            iconBg: AppColors.primaryContainer,
                            iconColor: AppColors.primary,
                            badgeCount: _pendingApplicationsCount,
                            title: 'Kelola Pengajuan Masuk',
                            subtitle: _pendingApplicationsCount > 0
                                ? 'Perlu ditinjau'
                                : 'Lihat semua lamaran',
                            onTap: () async {
                              await Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => TeamApplicationsScreen(
                                    idTim: team.idTim,
                                    teamName: team.namaTim,
                                  ),
                                ),
                              );
                              _loadCounts();
                              widget.viewModel.loadTeamDetail(widget.idTim);
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _ShortcutCard(
                            icon: Icons.send_rounded,
                            iconBg: AppColors.tertiaryContainer,
                            iconColor: AppColors.onTertiaryContainer,
                            badgeCount: null,
                            title: 'Undangan Terkirim',
                            subtitle: _pendingSentCount > 0
                                ? '$_pendingSentCount menunggu respons'
                                : '${_sentInvitationsForTeam.length} undangan',
                            onTap: () => _showSentInvitationsSheet(team),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],

                // Section: Deskripsi
                const SizedBox(height: 20),
                const Divider(color: AppColors.outlineVariant, height: 1),
                const SizedBox(height: 16),
                Text('Deskripsi', style: AppTextStyles.titleMd),
                const SizedBox(height: 8),
                Text(
                  team.deskripsi,
                  style: AppTextStyles.bodyMd.copyWith(
                    color: AppColors.onSurfaceVariant,
                    height: 1.55,
                  ),
                ),

                // Section: Kebutuhan Posisi
                const SizedBox(height: 20),
                const Divider(color: AppColors.outlineVariant, height: 1),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Kebutuhan Posisi', style: AppTextStyles.titleMd),
                    Text(
                      '${team.kebutuhanTim.length} posisi',
                      style: AppTextStyles.labelSm.copyWith(
                        color: AppColors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                ...team.kebutuhanTim.map(
                  (k) => _buildPositionQuotaCard(k, team.anggotaTim),
                ),

                // Section: Anggota Tim
                const SizedBox(height: 12),
                const Divider(color: AppColors.outlineVariant, height: 1),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Anggota Tim', style: AppTextStyles.titleMd),
                    Text(
                      maxAnggota > team.anggotaTim.length
                          ? '${team.anggotaTim.length}/$maxAnggota anggota'
                          : '${team.anggotaTim.length} anggota',
                      style: AppTextStyles.labelSm.copyWith(
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                ClayCard(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 6,
                  ),
                  borderRadius: 28,
                  child: team.anggotaTim.isEmpty
                      ? Padding(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          child: Text(
                            'Belum ada anggota yang bergabung.',
                            style: AppTextStyles.bodyMd.copyWith(
                              color: AppColors.onSurfaceVariant,
                            ),
                          ),
                        )
                      : Column(
                          children: List.generate(team.anggotaTim.length, (i) {
                            final member = team.anggotaTim[i];
                            final isLeader =
                                member.idPengguna == team.idPengguna ||
                                member.posisi.toLowerCase().contains('ketua');
                            return Column(
                              children: [
                                if (i > 0)
                                  const Divider(
                                    color: AppColors.outlineVariant,
                                    height: 1,
                                  ),
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 10,
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          _buildMemberAvatar(member),
                                          const SizedBox(width: 12),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  member.namaPengguna ??
                                                      'Anggota',
                                                  style: AppTextStyles.labelLg,
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                ),
                                                if (member.programStudi !=
                                                        null &&
                                                    member.programStudi!
                                                        .isNotEmpty)
                                                  Text(
                                                    member.programStudi!,
                                                    style: AppTextStyles.labelSm
                                                        .copyWith(
                                                          color: AppColors
                                                              .onSurfaceVariant,
                                                          fontWeight:
                                                              FontWeight.w400,
                                                        ),
                                                    maxLines: 1,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                  ),
                                              ],
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 10,
                                              vertical: 4,
                                            ),
                                            decoration: BoxDecoration(
                                              color: isLeader
                                                  ? AppColors.tertiaryContainer
                                                  : AppColors.primaryContainer,
                                              borderRadius:
                                                  BorderRadius.circular(9999),
                                            ),
                                            child: Text(
                                              member.posisi.isEmpty
                                                  ? (isLeader
                                                      ? 'Ketua'
                                                      : 'Anggota')
                                                  : member.posisi,
                                              style: AppTextStyles.labelSm
                                                  .copyWith(
                                                    color: isLeader
                                                        ? AppColors
                                                            .onTertiaryContainer
                                                        : AppColors.primary,
                                                  ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      if (member.idPengguna
                                          .trim()
                                          .isNotEmpty) ...[
                                        const SizedBox(height: 8),
                                        Align(
                                          alignment: Alignment.centerRight,
                                          child: GestureDetector(
                                            onTap: () {
                                              Navigator.push(
                                                context,
                                                MaterialPageRoute(
                                                  builder: (_) => ProfileScreen(
                                                    idPenggunaOverride:
                                                        member.idPengguna,
                                                  ),
                                                ),
                                              );
                                            },
                                            child: Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 12,
                                                    vertical: 5,
                                                  ),
                                              decoration: BoxDecoration(
                                                color: AppColors
                                                    .primaryContainer
                                                    .withValues(alpha: 0.7),
                                                borderRadius:
                                                    BorderRadius.circular(9999),
                                              ),
                                              child: Row(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  Text(
                                                    'Lihat Profil',
                                                    style: AppTextStyles.labelSm
                                                        .copyWith(
                                                          color:
                                                              AppColors.primary,
                                                          fontWeight:
                                                              FontWeight.w700,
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
                          }),
                        ),
                ),

                // Section: Dokumen Pendukung
                if (nonPosterDocs.isNotEmpty) ...[
                  const SizedBox(height: 20),
                  const Divider(color: AppColors.outlineVariant, height: 1),
                  const SizedBox(height: 16),
                  Text('Dokumen Pendukung', style: AppTextStyles.titleMd),
                  const SizedBox(height: 12),
                  ...nonPosterDocs.map(_buildDokumenCard),
                ],
              ],
            ),
          ),
        ),

        // Bottom CTA: Cari Anggota
        if (team.isOwner)
          Container(
            padding: EdgeInsets.fromLTRB(
              20,
              10,
              20,
              MediaQuery.of(context).padding.bottom + 18,
            ),
            child: ClayButton(
              label: 'Cari Anggota',
              icon: Icons.person_search_rounded,
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => Scaffold(
                      backgroundColor: AppColors.surface,
                      body: ClayBackground(
                        child: Column(
                          children: const [
                            SafeArea(
                              bottom: false,
                              child: ClaySubPageHeader(title: 'Cari Anggota'),
                            ),
                            Expanded(child: TalentSearchScreen()),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
      ],
    );
  }

  Widget _buildPositionQuotaCard(
    KebutuhanTimModel k,
    List<AnggotaTimModel> anggota,
  ) {
    final filledCount = anggota
        .where(
          (a) =>
              a.posisi.trim().toLowerCase() ==
              k.posisiDibutuhkan.trim().toLowerCase(),
        )
        .length;
    final totalNeeded = filledCount + k.jumlahAnggotaDibutuhkan;
    final progress = totalNeeded > 0 ? (filledCount / totalNeeded).clamp(0.0, 1.0) : 0.0;
    final skills = k.keahlianDibutuhkan
        .split(',')
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: ClayCard(
        padding: const EdgeInsets.all(16),
        borderRadius: 28,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    k.posisiDibutuhkan,
                    style: AppTextStyles.titleMd,
                  ),
                ),
                Text(
                  '$filledCount/$totalNeeded terisi',
                  style: AppTextStyles.labelSm.copyWith(
                    color: AppColors.primary,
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
                      (s) => Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primaryContainer,
                          borderRadius: BorderRadius.circular(9999),
                        ),
                        child: Text(
                          s,
                          style: AppTextStyles.labelSm.copyWith(
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                    )
                    .toList(),
              ),
            ],
            const SizedBox(height: 12),
            // Clay progress track
            Container(
              height: 10,
              width: double.infinity,
              decoration: BoxDecoration(
                color: const Color(0xFFD4E2F4),
                borderRadius: BorderRadius.circular(9999),
              ),
              clipBehavior: Clip.antiAlias,
              child: FractionallySizedBox(
                alignment: Alignment.centerLeft,
                widthFactor: progress,
                child: Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Color(0xFF60A5FA), Color(0xFF1A3564)],
                    ),
                    borderRadius: BorderRadius.all(Radius.circular(9999)),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMemberAvatar(AnggotaTimModel a) {
    final img = _getAvatarImage(a.fotoProfil);
    final initial = (a.namaPengguna != null && a.namaPengguna!.isNotEmpty)
        ? a.namaPengguna![0].toUpperCase()
        : '?';

    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.primaryContainer,
        border: Border.all(color: Colors.white, width: 2),
        image: img != null ? DecorationImage(image: img, fit: BoxFit.cover) : null,
      ),
      child: img == null
          ? Center(
              child: Text(
                initial,
                style: AppTextStyles.labelLg.copyWith(color: AppColors.primary),
              ),
            )
          : null,
    );
  }

  Widget _buildDokumenCard(DokumenPendukungModel d) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      child: ClayCard(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        borderRadius: 24,
        onTap: () => _openDokumen(d),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppColors.tertiaryContainer,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.description_rounded,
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
                    d.namaFile,
                    style: AppTextStyles.labelMd,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    d.jenisDokumen.toUpperCase(),
                    style: AppTextStyles.labelSm.copyWith(
                      color: AppColors.onSurfaceVariant,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ],
              ),
            ),
            ClayIconButton(
              icon: Icons.download_rounded,
              iconColor: AppColors.primary,
              size: 40,
              iconSize: 20,
              onPressed: () => _openDokumen(d),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showSentInvitationsSheet(TeamModel team) async {
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(ctx).size.height * 0.72,
        ),
        child: ClayBottomSheetContainer(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Undangan Terkirim', style: AppTextStyles.headlineMd),
                  ClayIconButton(
                    icon: Icons.close_rounded,
                    size: 36,
                    iconSize: 18,
                    onPressed: () => Navigator.pop(ctx),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (_sentInvitationsForTeam.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 28),
                  child: Column(
                    children: [
                      const Icon(
                        Icons.send_outlined,
                        size: 44,
                        color: AppColors.textMuted,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'Belum ada undangan terkirim untuk tim ini.',
                        style: AppTextStyles.bodyMd.copyWith(
                          color: AppColors.onSurfaceVariant,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                )
              else
                Flexible(
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: _sentInvitationsForTeam.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (_, i) {
                      final inv = _sentInvitationsForTeam[i];
                      final nama = (inv['nama_pengguna'] ??
                              inv['penerima']?['nama_pengguna'] ??
                              'Kandidat')
                          .toString();
                      final posisi = (inv['posisi'] ?? '-').toString();
                      final status =
                          (inv['status_pengajuan'] ?? 'menunggu').toString();
                      return ClayCard(
                        padding: const EdgeInsets.all(14),
                        borderRadius: 20,
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(nama, style: AppTextStyles.titleMd),
                                  const SizedBox(height: 2),
                                  Text(
                                    'Posisi: $posisi',
                                    style: AppTextStyles.bodySm.copyWith(
                                      color: AppColors.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            TeamStatusBadge(status: status, compact: true),
                          ],
                        ),
                      );
                    },
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildError(String message) {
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
              const SizedBox(height: 16),
              Text(
                message,
                style: AppTextStyles.bodyMd.copyWith(
                  color: AppColors.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              ClayButton(
                label: 'Coba Lagi',
                onPressed: () => widget.viewModel.loadTeamDetail(widget.idTim),
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<String> _resolvePosterUrls(List<DokumenPendukungModel> docs) {
    final urls = <String>[];
    for (final d in docs) {
      final lower = '${d.namaFile} ${d.pathFile}'.toLowerCase();
      if (d.jenisDokumen == 'poster' ||
          lower.endsWith('.jpg') ||
          lower.endsWith('.jpeg') ||
          lower.endsWith('.png') ||
          lower.endsWith('.webp')) {
        urls.add(_resolveDocumentUrl(d.pathFile));
      }
    }
    return urls;
  }

  String _resolveDocumentUrl(String pathFile) {
    if (pathFile.startsWith('http://') || pathFile.startsWith('https://')) {
      return pathFile;
    }
    final rootUrl = AppConfig.baseUrl.replaceAll('/api/v1', '');
    var cleaned = pathFile.replaceAll(r'\', '/');
    if (cleaned.startsWith('/')) cleaned = cleaned.substring(1);
    if (!cleaned.startsWith('storage/')) cleaned = 'storage/$cleaned';
    return '$rootUrl/$cleaned';
  }

  Future<void> _openDokumen(DokumenPendukungModel d) async {
    final url = _resolveDocumentUrl(d.pathFile);
    final uri = Uri.tryParse(url);
    if (uri != null && await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Tidak dapat membuka dokumen "${d.namaFile}".'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  void _navigateToEdit(TeamModel team) async {
    final result = await TeamManagementEditModal.show(
      context,
      team: team,
      viewModel: widget.viewModel,
    );
    if (result == true) {
      widget.viewModel.loadTeamDetail(widget.idTim);
    }
  }

  Future<void> _confirmDeleteTeam(TeamModel team) async {
    final confirmed = await showDialog<bool>(
      context: context,
      barrierColor: AppColors.onSurface.withValues(alpha: 0.45),
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 24),
        child: ClayCard(
          padding: const EdgeInsets.all(24),
          borderRadius: 28,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Clay3DBadgeIcon(
                icon: Icons.delete_rounded,
                isDanger: true,
                size: 64,
              ),
              const SizedBox(height: 16),
              Text(
                'Hapus Tim?',
                style: AppTextStyles.headlineMd,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                'Tim \'${team.namaTim}\' beserta seluruh data terkaitnya akan dihapus secara permanen.',
                style: AppTextStyles.bodyMd.copyWith(
                  color: AppColors.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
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
                      label: 'Hapus',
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

    if (confirmed != true || !mounted) return;
    final success = await widget.viewModel.deleteTeam(team.idTim);
    if (!mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Tim berhasil dihapus.'),
          backgroundColor: AppColors.primary,
          behavior: SnackBarBehavior.floating,
        ),
      );
      Navigator.pop(context, true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(widget.viewModel.saveError ?? 'Gagal menghapus tim.'),
          backgroundColor: AppColors.statusDangerText,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  ImageProvider? _getAvatarImage(String? foto) {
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
}

class _ShortcutCard extends StatelessWidget {
  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final int? badgeCount;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _ShortcutCard({
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.badgeCount,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ClayCard(
      onTap: onTap,
      padding: const EdgeInsets.all(16),
      borderRadius: 28,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: iconBg,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: iconColor, size: 22),
              ),
              if (badgeCount != null)
                Container(
                  constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  decoration: const BoxDecoration(
                    color: AppColors.secondary,
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text(
                      '$badgeCount',
                      style: AppTextStyles.labelMd.copyWith(
                        color: const Color(0xFF2A1C00),
                      ),
                    ),
                  ),
                )
              else
                const Icon(
                  Icons.chevron_right_rounded,
                  color: AppColors.primary,
                  size: 20,
                ),
            ],
          ),
          const SizedBox(height: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: AppTextStyles.titleMd.copyWith(height: 1.25),
              ),
              const SizedBox(height: 3),
              Text(
                subtitle,
                style: AppTextStyles.labelSm.copyWith(
                  color: AppColors.onSurfaceVariant,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
