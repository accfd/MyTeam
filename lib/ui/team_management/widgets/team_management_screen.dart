import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/clay_widgets.dart';
import '../../core/widgets/main_header_app_bar.dart';
import '../../../data/model/team_model.dart';
import '../../../data/services/team_draft_service.dart';
import '../view_models/team_management_viewmodel.dart';
import 'team_card.dart';
import 'team_drafts_modal.dart';
import 'team_management_edit_modal.dart';
import 'team_management_create_screen.dart';
import 'team_management_detail_screen.dart';

/// Halaman Daftar Tim Saya — Stitch "MyTeam — Tim Saya" (FR-09 & FR-11)
class TeamManagementScreen extends StatefulWidget {
  final bool showAppBar;
  const TeamManagementScreen({super.key, this.showAppBar = true});

  @override
  State<TeamManagementScreen> createState() => _TeamManagementScreenState();
}

class _TeamManagementScreenState extends State<TeamManagementScreen> {
  final _vm = TeamManagementViewModel();
  List<TeamDraftModel> _savedDrafts = [];
  String _selectedRoleFilter = 'Dibuat'; // 'Dibuat' | 'Diikuti'

  @override
  void initState() {
    super.initState();
    _checkDraft();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _vm.loadMyTeams();
      }
    });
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
              onRefresh: _vm.loadMyTeams,
            )
          : null,
      body: ClayBackground(
        child: SafeArea(
          top: !widget.showAppBar,
          bottom: false,
          child: ListenableBuilder(
            listenable: _vm,
            builder: (context, _) {
              if (_vm.isLoadingList) return _buildLoading();
              if (_vm.listError != null) return _buildError(_vm.listError!);
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (!widget.showAppBar)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 16, 20, 4),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Tim Saya', style: AppTextStyles.headlineLg),
                          ClayIconButton(
                            icon: Icons.refresh_rounded,
                            tooltip: 'Muat ulang',
                            onPressed: _vm.loadMyTeams,
                          ),
                        ],
                      ),
                    ),
                  _buildDraftBannerCard(),
                  const SizedBox(height: 12),
                  _buildRoleSegmentedControl(),
                  const SizedBox(height: 12),
                  Expanded(
                    child: _vm.myTeams.isEmpty
                        ? _buildEmpty()
                        : _buildTeamList(),
                  ),
                ],
              );
            },
          ),
        ),
      ),
      floatingActionButton: Padding(
        padding: EdgeInsets.only(bottom: widget.showAppBar ? 84 : 8),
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
    final totalJoined = _vm.myTeams.length - totalOwned;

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
              label: totalJoined > 0
                  ? 'Tim Diikuti ($totalJoined)'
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
