import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/clay_widgets.dart';
import '../../core/widgets/main_header_app_bar.dart';
import '../../../data/model/my_application_model.dart';
import '../../../data/model/team_model.dart';
import '../../../data/services/team_draft_service.dart';
import '../../../data/services/team_feed_service.dart';
import '../../team_feed/widgets/team_feed_detail_screen.dart';
import '../view_models/team_management_viewmodel.dart';
import 'team_card.dart';
import 'team_drafts_modal.dart';
import 'team_management_edit_modal.dart';
import 'team_management_create_screen.dart';
import 'team_management_detail_screen.dart';

class TeamManagementScreen extends StatefulWidget {
  final bool showAppBar;
  final String? initialRoleFilter;
  final String? initialStatusFilter;
  final String? highlightTeamId;
  final String? highlightApplicationId;

  const TeamManagementScreen({
    super.key,
    this.showAppBar = true,
    this.initialRoleFilter,
    this.initialStatusFilter,
    this.highlightTeamId,
    this.highlightApplicationId,
  });

  @override
  State<TeamManagementScreen> createState() => _TeamManagementScreenState();
}

class _TeamManagementScreenState extends State<TeamManagementScreen> {
  final _vm = TeamManagementViewModel();
  List<TeamDraftModel> _savedDrafts = [];
  List<MyApplicationModel> _myApplications = [];
  bool _isLoadingApps = false;
  String _selectedRoleFilter = 'Dibuat';
  String _appStatusFilter = 'Semua';

  static const _statusFilters = ['Semua', 'Menunggu', 'Diterima', 'Ditolak'];

  @override
  void initState() {
    super.initState();
    if (widget.initialRoleFilter != null &&
        (widget.initialRoleFilter == 'Dibuat' ||
            widget.initialRoleFilter == 'Diikuti')) {
      _selectedRoleFilter = widget.initialRoleFilter!;
    }
    if (widget.initialStatusFilter != null &&
        _statusFilters.contains(widget.initialStatusFilter)) {
      _appStatusFilter = widget.initialStatusFilter!;
    }
    _checkDraft();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _loadAllData();
      }
    });
  }

  @override
  void didUpdateWidget(covariant TeamManagementScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    final roleChanged = widget.initialRoleFilter != null &&
        widget.initialRoleFilter != oldWidget.initialRoleFilter &&
        (widget.initialRoleFilter == 'Dibuat' ||
            widget.initialRoleFilter == 'Diikuti');
    final statusChanged = widget.initialStatusFilter != null &&
        widget.initialStatusFilter != oldWidget.initialStatusFilter &&
        _statusFilters.contains(widget.initialStatusFilter);
    final highlightChanged =
        widget.highlightTeamId != oldWidget.highlightTeamId ||
            widget.highlightApplicationId != oldWidget.highlightApplicationId;

    if (roleChanged || statusChanged || highlightChanged) {
      setState(() {
        if (roleChanged) _selectedRoleFilter = widget.initialRoleFilter!;
        if (statusChanged) _appStatusFilter = widget.initialStatusFilter!;
      });
      _loadAllData();
    }
  }

  Future<void> _loadAllData() async {
    await Future.wait([
      _vm.loadMyTeams(),
      _loadMyApplications(),
    ]);
  }

  Future<void> _loadMyApplications() async {
    if (!mounted) return;
    setState(() => _isLoadingApps = true);
    try {
      final result = await TeamFeedService.getMyApplications();
      if (mounted) {
        setState(() {
          _myApplications = result.applications;
          _isLoadingApps = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _isLoadingApps = false);
    }
  }

  Future<void> _checkDraft() async {
    final drafts = await TeamDraftService.getAllDrafts();
    if (mounted) {
      setState(() => _savedDrafts = drafts);
    }
  }

  @override
  void dispose() {
    _vm.dispose();
    super.dispose();
  }

  Future<void> _confirmDelete(String idTim, String namaTim) async {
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
                'Tim \'$namaTim\' beserta seluruh data terkaitnya akan dihapus secara permanen.',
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

    if (confirmed == true && mounted) {
      final success = await _vm.deleteTeam(idTim);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              success
                  ? 'Tim berhasil dihapus.'
                  : (_vm.saveError ?? 'Gagal menghapus tim.'),
            ),
            backgroundColor: success
                ? AppColors.primary
                : AppColors.statusDangerText,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: widget.showAppBar
          ? MainHeaderAppBar(
              subtitle: 'Tim Saya',
              onRefresh: _loadAllData,
            )
          : null,
      body: ClayBackground(
        child: SafeArea(
          top: !widget.showAppBar,
          bottom: false,
          child: ListenableBuilder(
            listenable: _vm,
            builder: (context, _) {
              if (_vm.isLoadingList && _vm.myTeams.isEmpty) {
                return _buildLoading();
              }
              if (_vm.listError != null &&
                  _vm.myTeams.isEmpty &&
                  _myApplications.isEmpty) {
                return _buildError(_vm.listError!);
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (!widget.showAppBar)
                    MainHeaderAppBar(
                      subtitle: 'Tim Saya',
                      onRefresh: _loadAllData,
                    ),
                  _buildDraftBannerCard(),
                  const SizedBox(height: 12),
                  _buildRoleSegmentedControl(),
                  const SizedBox(height: 12),
                  Expanded(
                    child: _selectedRoleFilter == 'Diikuti'
                        ? _buildDiikutiTab()
                        : (_vm.myTeams.isEmpty && _myApplications.isEmpty
                            ? _buildEmpty()
                            : _buildTeamList()),
                  ),
                ],
              );
            },
          ),
        ),
      ),
      floatingActionButton: Padding(
        padding: EdgeInsets.only(bottom: widget.showAppBar ? 118 : 12),
        child: _buildFAB(),
      ),
    );
  }

  Widget _buildLoading() {
    return const Center(
      child: CircularProgressIndicator(color: AppColors.primary),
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
                icon: Icons.wifi_off_rounded,
                isDanger: true,
                size: 64,
              ),
              const SizedBox(height: 16),
              Text('Gagal memuat data', style: AppTextStyles.headlineMd),
              const SizedBox(height: 8),
              Text(
                message,
                style: AppTextStyles.bodyMd.copyWith(
                  color: AppColors.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              ClayButton(
                label: 'Coba Lagi',
                icon: Icons.refresh_rounded,
                onPressed: _vm.loadMyTeams,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmpty() {
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(20, 12, 20, widget.showAppBar ? 130 : 32),
      child: ClayCard(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
        borderRadius: 28,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 88,
              height: 88,
              decoration: const BoxDecoration(
                color: AppColors.primaryContainer,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.groups_2_rounded,
                size: 44,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Belum Ada Tim',
              style: AppTextStyles.headlineMd,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Buat tim pertamamu untuk mencari anggota yang sesuai dan mulai berkolaborasi bersama!',
              style: AppTextStyles.bodyMd.copyWith(
                color: AppColors.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ClayButton(
              label: 'Buat Tim Sekarang',
              icon: Icons.add_rounded,
              onPressed: () => _navigateToCreate(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDraftBannerCard() {
    if (_savedDrafts.isEmpty) return const SizedBox.shrink();
    final count = _savedDrafts.length;
    final latestDraft = _savedDrafts.first;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: AppColors.secondaryContainer,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withValues(alpha: 0.08),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            const Icon(
              Icons.drafts_rounded,
              color: AppColors.onSecondaryContainer,
              size: 20,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    count > 1
                        ? 'Draf Tersimpan ($count)'
                        : 'Lanjutkan dari draf tersimpan',
                    style: AppTextStyles.labelMd.copyWith(
                      color: AppColors.onSecondaryContainer,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (latestDraft.namaTim.isNotEmpty)
                    Text(
                      'Terakhir: ${latestDraft.namaTim}',
                      style: AppTextStyles.bodySm.copyWith(
                        color: AppColors.onSecondaryContainer,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            GestureDetector(
              onTap: _openDraftsModal,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [AppColors.primaryStart, AppColors.primary],
                  ),
                  borderRadius: BorderRadius.circular(9999),
                ),
                child: Text(
                  count > 1 ? 'Lihat Draf' : 'Lanjutkan',
                  style: AppTextStyles.labelSm.copyWith(color: Colors.white),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<TeamModel> get _filteredTeams {
    if (_selectedRoleFilter == 'Diikuti') {
      return _vm.myTeams.where((t) => !t.isOwner).toList();
    }
    return _vm.myTeams.where((t) => t.isOwner).toList();
  }

  Widget _buildRoleSegmentedControl() {
    final totalOwned = _vm.myTeams.where((t) => t.isOwner).length;
    final joinedTeams = _vm.myTeams.where((t) => !t.isOwner).toList();
    final joinedTeamIds = joinedTeams.map((t) => t.idTim).toSet();
    final extraAppsCount = _myApplications
        .where((a) => !a.isDiterima || !joinedTeamIds.contains(a.idTim))
        .length;
    final totalDiikuti = joinedTeams.length + extraAppsCount;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: ClayInsetBox(
        borderRadius: 9999,
        padding: const EdgeInsets.all(6),
        child: Row(
          children: [
            _buildSegmentTab(
              keyName: 'Dibuat',
              label: totalOwned > 0 ? 'Tim Dibuat ($totalOwned)' : 'Tim Dibuat',
            ),
            const SizedBox(width: 4),
            _buildSegmentTab(
              keyName: 'Diikuti',
              label: totalDiikuti > 0
                  ? 'Tim Diikuti ($totalDiikuti)'
                  : 'Tim Diikuti',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSegmentTab({
    required String keyName,
    required String label,
  }) {
    final selected = _selectedRoleFilter == keyName;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _selectedRoleFilter = keyName),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(9999),
            gradient: selected
                ? const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [AppColors.primaryStart, AppColors.primary],
                  )
                : null,
            boxShadow: selected
                ? [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.35),
                      blurRadius: 14,
                      offset: const Offset(0, 6),
                    ),
                  ]
                : null,
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.labelMd.copyWith(
              color: selected ? Colors.white : AppColors.onSurfaceVariant,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDiikutiTab() {
    final joinedTeams = _vm.myTeams.where((t) => !t.isOwner).toList();
    final filteredApps = _myApplications.where((a) {
      if (_appStatusFilter == 'Semua') return true;
      return a.statusPengajuan.toLowerCase() == _appStatusFilter.toLowerCase();
    }).toList();

    final showJoinedTeams =
        (_appStatusFilter == 'Semua' || _appStatusFilter == 'Diterima') &&
            joinedTeams.isNotEmpty;

    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: _loadAllData,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(
          parent: BouncingScrollPhysics(),
        ),
        padding: EdgeInsets.fromLTRB(20, 4, 20, widget.showAppBar ? 130 : 32),
        children: [
          SizedBox(
            height: 38,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: _statusFilters.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final f = _statusFilters[index];
                final active = _appStatusFilter == f;
                int count = 0;
                if (f == 'Semua') {
                  final joinedIds = joinedTeams.map((t) => t.idTim).toSet();
                  count = joinedTeams.length +
                      _myApplications
                          .where(
                              (a) => !a.isDiterima || !joinedIds.contains(a.idTim))
                          .length;
                } else if (f == 'Diterima') {
                  final joinedIds = joinedTeams.map((t) => t.idTim).toSet();
                  count = joinedTeams.length +
                      _myApplications
                          .where(
                              (a) => a.isDiterima && !joinedIds.contains(a.idTim))
                          .length;
                } else {
                  count = _myApplications
                      .where(
                        (a) => a.statusPengajuan.toLowerCase() == f.toLowerCase(),
                      )
                      .length;
                }
                final label = count > 0 ? '$f ($count)' : f;

                return GestureDetector(
                  onTap: () => setState(() => _appStatusFilter = f),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 160),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(9999),
                      gradient: active
                          ? const LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                AppColors.primaryStart,
                                AppColors.primary,
                              ],
                            )
                          : null,
                      color: active ? null : Colors.white,
                      border: Border.all(
                        color: active
                            ? Colors.transparent
                            : AppColors.outline.withValues(alpha: 0.45),
                      ),
                    ),
                    child: Text(
                      label,
                      style: AppTextStyles.labelSm.copyWith(
                        color: active
                            ? Colors.white
                            : AppColors.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 14),

          if (_isLoadingApps && joinedTeams.isEmpty && _myApplications.isEmpty)
            const Padding(
              padding: EdgeInsets.only(top: 48),
              child: Center(
                child: CircularProgressIndicator(color: AppColors.primary),
              ),
            )
          else if (!showJoinedTeams && filteredApps.isEmpty)
            ClayCard(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 72,
                    height: 72,
                    decoration: const BoxDecoration(
                      color: AppColors.primaryContainer,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.groups_outlined,
                      size: 36,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    _appStatusFilter == 'Semua'
                        ? 'Belum Mengikuti Tim'
                        : 'Tidak Ada Pengajuan $_appStatusFilter',
                    style: AppTextStyles.titleMd,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _appStatusFilter == 'Semua'
                        ? 'Ajukan bergabung di Beranda atau terima undangan masuk pada tab Status.'
                        : 'Belum ada tim atau pengajuan bergabung dengan status "$_appStatusFilter".',
                    style: AppTextStyles.bodySm.copyWith(
                      color: AppColors.onSurfaceVariant,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            )
          else ...[
            if (showJoinedTeams) ...[
              Padding(
                padding: const EdgeInsets.only(left: 2, bottom: 10),
                child: Row(
                  children: [
                    Text(
                      'Tim Aktif Diikuti',
                      style: AppTextStyles.labelMd.copyWith(
                        color: AppColors.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.check_rounded,
                            size: 12,
                            color: Colors.white,
                          ),
                          const SizedBox(width: 3),
                          Text(
                            'Diterima',
                            style: AppTextStyles.labelSm.copyWith(
                              color: Colors.white,
                              fontSize: 10,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              ...joinedTeams.map((team) {
                final hTeam = widget.highlightTeamId?.trim();
                final isMatch = hTeam != null &&
                    hTeam.isNotEmpty &&
                    team.idTim.trim() == hTeam;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: TeamCard(
                    team: team,
                    isHighlighted: isMatch,
                    onTap: () => _navigateToDetail(team.idTim),
                  ),
                );
              }),
            ],
            if (filteredApps.isNotEmpty) ...[
              if (showJoinedTeams) const SizedBox(height: 6),
              Padding(
                padding: const EdgeInsets.only(left: 2, bottom: 10),
                child: Text(
                  'Status Pengajuan Bergabung',
                  style: AppTextStyles.labelMd.copyWith(
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
              ),
              ..._orderedHighlightedApps(filteredApps).map(
                (app) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _buildMyApplicationStatusCard(app),
                ),
              ),
            ],
          ],
        ],
      ),
    );
  }

  bool _isApplicationHighlighted(MyApplicationModel app) {
    final hAppId = widget.highlightApplicationId?.trim();
    if (hAppId != null &&
        hAppId.isNotEmpty &&
        app.idPengajuanBergabungTim == hAppId) {
      return true;
    }
    final hTeamId = widget.highlightTeamId?.trim();
    if (hTeamId != null && hTeamId.isNotEmpty && app.idTim == hTeamId) {
      return true;
    }
    return false;
  }

  List<MyApplicationModel> _orderedHighlightedApps(
    List<MyApplicationModel> list,
  ) {
    final idx = list.indexWhere(_isApplicationHighlighted);
    if (idx <= 0) return list;
    final copy = List<MyApplicationModel>.from(list);
    final match = copy.removeAt(idx);
    copy.insert(0, match);
    return copy;
  }

  Widget _buildMyApplicationStatusCard(MyApplicationModel app) {
    final isHighlighted = _isApplicationHighlighted(app);
    final Color badgeBg;
    final Color badgeFg;
    final IconData badgeIcon;
    final String badgeLabel;

    if (app.isDiterima) {
      badgeBg = AppColors.primary;
      badgeFg = Colors.white;
      badgeIcon = Icons.check_rounded;
      badgeLabel = 'Diterima';
    } else if (app.isDitolak) {
      badgeBg = AppColors.error;
      badgeFg = AppColors.onError;
      badgeIcon = Icons.close_rounded;
      badgeLabel = 'Ditolak';
    } else {
      badgeBg = AppColors.secondary;
      badgeFg = AppColors.onSecondary;
      badgeIcon = Icons.schedule_rounded;
      badgeLabel = 'Menunggu';
    }

    return ClayCard(
      borderRadius: 24,
      padding: const EdgeInsets.all(16),
      borderColor: isHighlighted ? AppColors.primary : null,
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => TeamFeedDetailScreen(
              idTim: app.idTim,
              namaTim: app.namaTim,
            ),
          ),
        );
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      app.namaTim,
                      style: AppTextStyles.titleMd,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (app.namaKegiatan.trim().isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        app.namaKegiatan,
                        style: AppTextStyles.bodySm.copyWith(
                          color: AppColors.onSurfaceVariant,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: badgeBg,
                  borderRadius: BorderRadius.circular(9999),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(badgeIcon, size: 13, color: badgeFg),
                    const SizedBox(width: 4),
                    Text(
                      badgeLabel,
                      style: AppTextStyles.labelSm.copyWith(
                        color: badgeFg,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (app.pesanPengajuan.trim().isNotEmpty) ...[
            const SizedBox(height: 10),
            ClayInsetBox(
              borderRadius: 14,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: SizedBox(
                width: double.infinity,
                child: Text(
                  '"${app.pesanPengajuan}"',
                  style: AppTextStyles.bodySm.copyWith(
                    color: AppColors.onSurfaceVariant,
                    fontStyle: FontStyle.italic,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          ],
          const SizedBox(height: 10),
          Divider(
            height: 1,
            color: AppColors.outline.withValues(alpha: 0.35),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              const Icon(
                Icons.work_outline_rounded,
                size: 15,
                color: AppColors.primary,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  app.posisi,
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
                app.formattedDate,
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

  Widget _buildTeamList() {
    final teams = _filteredTeams;
    if (teams.isEmpty) {
      return Center(
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            20,
            16,
            20,
            widget.showAppBar ? 130 : 32,
          ),
          child: ClayCard(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 72,
                  height: 72,
                  decoration: const BoxDecoration(
                    color: AppColors.primaryContainer,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.groups_outlined,
                    size: 36,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  _selectedRoleFilter == 'Dibuat'
                      ? 'Belum Ada Tim Dibuat'
                      : 'Belum Mengikuti Tim',
                  style: AppTextStyles.titleMd,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 6),
                Text(
                  _selectedRoleFilter == 'Dibuat'
                      ? 'Tekan tombol "+" untuk membuat tim baru dan mulai rekrutmen.'
                      : 'Ajukan bergabung di Beranda atau terima undangan masuk pada tab Status.',
                  style: AppTextStyles.bodySm.copyWith(
                    color: AppColors.onSurfaceVariant,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      );
    }

    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: _vm.loadMyTeams,
      child: ListView.separated(
        padding: EdgeInsets.fromLTRB(20, 4, 20, widget.showAppBar ? 140 : 100),
        itemCount: teams.length,
        separatorBuilder: (_, _) => const SizedBox(height: 14),
        itemBuilder: (_, i) {
          final team = teams[i];
          return TeamCard(
            team: team,
            onTap: () => _navigateToDetail(team.idTim),
            onEdit: team.isOwner ? () => _openEditModal(team) : null,
            onDelete: team.isOwner
                ? () => _confirmDelete(team.idTim, team.namaTim)
                : null,
          );
        },
      ),
    );
  }

  Widget _buildFAB() {
    return GestureDetector(
      onTap: () => _navigateToCreate(),
      child: Container(
        width: 56,
        height: 56,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [AppColors.primaryStart, AppColors.primary],
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withValues(alpha: 0.42),
              blurRadius: 22,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: const Icon(Icons.add_rounded, color: Colors.white, size: 28),
      ),
    );
  }

  Future<void> _openEditModal(TeamModel team) async {
    final result = await TeamManagementEditModal.show(
      context,
      team: team,
      viewModel: _vm,
    );
    if (result == true) {
      _vm.loadMyTeams();
    }
  }

  Future<void> _openDraftsModal() async {
    final selectedDraft = await TeamDraftsModal.show(context);
    _checkDraft();
    if (selectedDraft != null && mounted) {
      _navigateToCreate(initialDraft: selectedDraft);
    }
  }

  Future<void> _navigateToCreate({TeamDraftModel? initialDraft}) async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => TeamManagementCreateScreen(
          viewModel: _vm,
          initialDraft: initialDraft,
        ),
      ),
    );
    _checkDraft();
    if (result == true) _vm.loadMyTeams();
  }

  Future<void> _navigateToDetail(String idTim) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) =>
            TeamManagementDetailScreen(idTim: idTim, viewModel: _vm),
      ),
    );
    _vm.loadMyTeams();
  }
}
