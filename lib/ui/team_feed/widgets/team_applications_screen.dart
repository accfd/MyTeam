import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/clay_widgets.dart';
import '../../../config/app_config.dart';
import '../../../data/model/team_application_model.dart';
import '../../../data/services/team_feed_service.dart';
import '../../team_management/widgets/team_status_badge.dart';
import 'application_detail_screen.dart';

/// Layar Daftar Pengajuan Bergabung Masuk Tim — Stitch "MyTeam — Kelola Pengajuan Masuk" (FR-17)
class TeamApplicationsScreen extends StatefulWidget {
  final String idTim;
  final String? teamName;

  const TeamApplicationsScreen({
    super.key,
    required this.idTim,
    this.teamName,
  });

  @override
  State<TeamApplicationsScreen> createState() => _TeamApplicationsScreenState();
}

class _TeamApplicationsScreenState extends State<TeamApplicationsScreen> {
  bool _isLoading = true;
  String? _errorMessage;
  TeamApplicationsResult? _result;

  String _selectedFilter = 'Semua'; // 'Semua' | 'Menunggu' | 'Diterima' | 'Ditolak'

  @override
  void initState() {
    super.initState();
    _loadApplications();
  }

  Future<void> _loadApplications() async {
    if (!mounted) return;
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final res = await TeamFeedService.fetchTeamApplications(
        widget.idTim,
        status: _selectedFilter == 'Semua' ? null : _selectedFilter,
      );
      if (mounted) {
        setState(() {
          _result = res;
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

  void _onFilterChanged(String filter) {
    if (_selectedFilter == filter) return;
    setState(() => _selectedFilter = filter);
    _loadApplications();
  }

  ImageProvider? _resolveAvatarImage(String? foto) {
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
    final teamTitle = _result?.namaTim.isNotEmpty == true
        ? _result!.namaTim
        : (widget.teamName ?? 'Tim Saya');

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: ClayBackground(
        child: SafeArea(
          bottom: false,
          child: RefreshIndicator(
            color: AppColors.primary,
            onRefresh: _loadApplications,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(
                parent: BouncingScrollPhysics(),
              ),
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
              children: [
                // Top Bar
                Row(
                  children: [
                    ClayIconButton(
                      icon: Icons.arrow_back_rounded,
                      tooltip: 'Kembali',
                      onPressed: () => Navigator.pop(context),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Kelola Pengajuan Masuk',
                        style: AppTextStyles.headlineMd,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    ClayIconButton(
                      icon: Icons.refresh_rounded,
                      tooltip: 'Muat ulang',
                      onPressed: _loadApplications,
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                // Team Name Chip
                Align(
                  alignment: Alignment.centerLeft,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.tertiaryContainer,
                      borderRadius: BorderRadius.circular(9999),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primary.withValues(alpha: 0.08),
                          blurRadius: 8,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.groups_rounded,
                          size: 18,
                          color: AppColors.onTertiaryContainer,
                        ),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            teamTitle,
                            style: AppTextStyles.labelMd.copyWith(
                              color: AppColors.onTertiaryContainer,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),

                // Filter Chips: Semua, Menunggu, Diterima, Ditolak
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: ['Semua', 'Menunggu', 'Diterima', 'Ditolak']
                        .map((f) {
                      final count = switch (f) {
                        'Semua' => _result?.summary.total ?? 0,
                        'Menunggu' => _result?.summary.menunggu ?? 0,
                        'Diterima' => _result?.summary.diterima ?? 0,
                        'Ditolak' => _result?.summary.ditolak ?? 0,
                        _ => 0,
                      };
                      final label = _result != null && count > 0
                          ? '$f ($count)'
                          : f;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ClayChip(
                          label: label,
                          selected: _selectedFilter == f,
                          onTap: () => _onFilterChanged(f),
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 16),

                // Body
                if (_isLoading && _result == null)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 64),
                    child: Center(
                      child: CircularProgressIndicator(color: AppColors.primary),
                    ),
                  )
                else if (_errorMessage != null && _result == null)
                  _buildErrorState(_errorMessage!)
                else if (_isLoading)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 48),
                    child: Center(
                      child: CircularProgressIndicator(color: AppColors.primary),
                    ),
                  )
                else if ((_result?.applications ?? []).isEmpty)
                  _buildEmptyState()
                else
                  ..._result!.applications.map(_buildApplicantCard),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildApplicantCard(TeamApplicationModel app) {
    final avatar = _resolveAvatarImage(app.fotoProfil);
    final initial = app.namaPengguna.isNotEmpty
        ? app.namaPengguna[0].toUpperCase()
        : '?';
    final subInfo = [
      if (app.programStudi != null && app.programStudi!.isNotEmpty)
        app.programStudi!,
      if (app.fakultas != null && app.fakultas!.isNotEmpty) app.fakultas!,
    ].join(' · ');

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      child: ClayCard(
        borderRadius: 28,
        padding: const EdgeInsets.all(16),
        onTap: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => ApplicationDetailScreen(
                idPengajuan: app.idPengajuanBergabungTim,
                initialApplication: app,
              ),
            ),
          );
          _loadApplications();
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 48,
                  height: 48,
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
                            style: AppTextStyles.titleMd.copyWith(
                              color: AppColors.primary,
                            ),
                          ),
                        )
                      : null,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        app.namaPengguna,
                        style: AppTextStyles.titleMd,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (subInfo.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Text(
                          subInfo,
                          style: AppTextStyles.labelSm.copyWith(
                            color: AppColors.onSurfaceVariant,
                            fontWeight: FontWeight.w400,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                TeamStatusBadge(status: app.statusPengajuan, compact: true),
              ],
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.primaryContainer,
                borderRadius: BorderRadius.circular(9999),
              ),
              child: Text(
                app.posisi,
                style: AppTextStyles.labelSm.copyWith(color: AppColors.primary),
              ),
            ),
            if (app.pesanPengajuan.isNotEmpty) ...[
              const SizedBox(height: 10),
              Text(
                app.pesanPengajuan,
                style: AppTextStyles.bodyMd.copyWith(
                  color: AppColors.onSurfaceVariant,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.only(top: 10),
              decoration: const BoxDecoration(
                border: Border(
                  top: BorderSide(color: AppColors.outlineVariant, width: 1),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    app.formattedDate,
                    style: AppTextStyles.labelSm.copyWith(
                      color: AppColors.onSurfaceVariant,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                  const Icon(
                    Icons.chevron_right_rounded,
                    size: 20,
                    color: AppColors.primary,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorState(String msg) {
    return ClayCard(
      padding: const EdgeInsets.all(24),
      child: Column(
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
          ClayButton(label: 'Coba Lagi', onPressed: _loadApplications),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    String title;
    String subtitle;
    IconData icon;

    switch (_selectedFilter) {
      case 'Menunggu':
        title = 'Tidak Ada Lamaran Menunggu';
        subtitle = 'Semua pengajuan yang masuk ke tim ini telah Anda proses.';
        icon = Icons.mark_email_read_outlined;
        break;
      case 'Diterima':
        title = 'Belum Ada Lamaran Diterima';
        subtitle = 'Pelamar yang Anda terima akan dicatat dalam riwayat ini.';
        icon = Icons.person_add_disabled_outlined;
        break;
      case 'Ditolak':
        title = 'Tidak Ada Lamaran Ditolak';
        subtitle = 'Pengajuan yang ditolak akan diarsipkan dalam filter ini.';
        icon = Icons.filter_none_outlined;
        break;
      default:
        title = 'Belum Ada Pengajuan Masuk';
        subtitle =
            'Ketika mahasiswa mengajukan diri untuk bergabung, lamaran mereka akan muncul di sini.';
        icon = Icons.inbox_rounded;
    }

    return ClayCard(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
      child: Column(
        children: [
          Container(
            width: 76,
            height: 76,
            decoration: const BoxDecoration(
              color: AppColors.primaryContainer,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 36, color: AppColors.primary),
          ),
          const SizedBox(height: 16),
          Text(
            title,
            style: AppTextStyles.headlineMd,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            subtitle,
            style: AppTextStyles.bodyMd.copyWith(
              color: AppColors.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
