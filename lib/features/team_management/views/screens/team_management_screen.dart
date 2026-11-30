import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../models/team_model.dart';
import '../../services/team_draft_service.dart';
import '../../viewmodels/team_management_viewmodel.dart';
import '../widgets/team_card.dart';
import '../widgets/team_drafts_modal.dart';
import '../widgets/team_management_edit_modal.dart';
import 'team_management_create_screen.dart';
import 'team_management_detail_screen.dart';

/// Halaman Daftar Tim Saya — FR-09 & FR-11
class TeamManagementScreen extends StatefulWidget {
  final bool showAppBar;
  const TeamManagementScreen({super.key, this.showAppBar = true});

  @override
  State<TeamManagementScreen> createState() => _TeamManagementScreenState();
}

class _TeamManagementScreenState extends State<TeamManagementScreen> {
  final _vm = TeamManagementViewModel();
  List<TeamDraftModel> _savedDrafts = [];
  String _selectedRoleFilter = 'Semua'; // 'Semua' | 'Dibuat' | 'Diikuti'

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
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('Hapus Tim?', style: AppTextStyles.headlineMd),
        content: Text(
          'Tim "$namaTim" beserta seluruh data terkaitnya akan dihapus secara permanen.',
          style: AppTextStyles.bodyMd,
        ),
        actions: [
          Row(
            children: [
              // Batal (50%)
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
                    style: AppTextStyles.labelLg.copyWith(
                      color: AppColors.textMuted,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              // Hapus (50%)
              Expanded(
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(ctx, true),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.statusDangerText,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'Hapus',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
        actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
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
                ? AppColors.statusSuccessText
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
      backgroundColor: AppColors.background,
      appBar: widget.showAppBar ? _buildAppBar() : null,
      body: ListenableBuilder(
        listenable: _vm,
        builder: (context, _) {
          if (_vm.isLoadingList) return _buildLoading();
          if (_vm.listError != null) return _buildError(_vm.listError!);
          return Column(
            children: [
              _buildDraftBannerCard(),
              if (_vm.myTeams.isNotEmpty) _buildRoleFilterBar(),
              Expanded(
                child: _vm.myTeams.isEmpty ? _buildEmpty() : _buildTeamList(),
              ),
            ],
          );
        },
      ),
      floatingActionButton: _buildFAB(),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: AppColors.surface,
      elevation: 0,
      scrolledUnderElevation: 1,
      shadowColor: AppColors.border,
      titleSpacing: 16,
      title: Row(
        children: [
          // Logo MyTeam (DESIGN.md §3.6.1)
          Container(
            width: 36,
            height: 36,
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: AppColors.primarySoft,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.primaryOutline),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x0D000000),
                  blurRadius: 4,
                  offset: Offset(0, 1),
                ),
              ],
            ),
            child: Image.asset(
              'assets/images/logo-MyTeam.png',
              errorBuilder: (context, error, stackTrace) => const Icon(
                Icons.groups_rounded,
                color: AppColors.primary,
                size: 20,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'MyTeam',
                style: const TextStyle(
                  color: AppColors.primary,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  fontFamily: 'Inter',
                ),
              ),
              Text('Tim Saya', style: AppTextStyles.bodySm),
            ],
          ),
        ],
      ),
      actions: [
        // Tombol Refresh (DESIGN.md §3.6.1)
        GestureDetector(
          onTap: _vm.loadMyTeams,
          child: Container(
            margin: const EdgeInsets.only(right: 16),
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.border),
            ),
            child: const Icon(
              Icons.refresh_rounded,
              color: AppColors.primary,
              size: 20,
            ),
          ),
        ),
      ],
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
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.wifi_off_rounded,
              size: 56,
              color: AppColors.textMuted,
            ),
            const SizedBox(height: 16),
            Text('Gagal memuat data', style: AppTextStyles.titleMd),
            const SizedBox(height: 8),
            Text(
              message,
              style: AppTextStyles.bodySm,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: _vm.loadMyTeams,
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: const Text('Coba Lagi'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmpty() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Logo redup sebagai empty state (DESIGN.md §1.1)
            Opacity(
              opacity: 0.5,
              child: Image.asset(
                'assets/images/logo-MyTeam.png',
                width: 96,
                height: 96,
                errorBuilder: (context, error, stackTrace) => const Icon(
                  Icons.groups_outlined,
                  size: 80,
                  color: AppColors.primaryOutline,
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text('Belum Ada Tim', style: AppTextStyles.headlineMd),
            const SizedBox(height: 8),
            Text(
              'Buat tim pertamamu untuk\nmencari anggota yang sesuai.',
              style: AppTextStyles.bodySm,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () => _navigateToCreate(),
              icon: const Icon(Icons.add_rounded, size: 18),
              label: const Text('Buat Tim Sekarang'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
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
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFF0FDF4),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFF86EFAC)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A000000),
            blurRadius: 4,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: const Color(0xFFDCFCE7),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.bookmark_rounded,
              color: Color(0xFF008744),
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  count > 1
                      ? 'Draf Formulir Tersimpan ($count)'
                      : 'Draf Tim Tersimpan',
                  style: AppTextStyles.labelMd.copyWith(
                    color: const Color(0xFF14532D),
                    fontWeight: FontWeight.w700,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  latestDraft.namaTim.isEmpty
                      ? 'Ketuk untuk melihat daftar draf tim'
                      : 'Terakhir: "${latestDraft.namaTim}"',
                  style: AppTextStyles.bodySm.copyWith(
                    color: const Color(0xFF166534),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          ElevatedButton(
            onPressed: _openDraftsModal,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF008744),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              elevation: 0,
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: Text(
              count > 1 ? 'Lihat Draf' : 'Lanjutkan',
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }

  List<TeamModel> get _filteredTeams {
    return switch (_selectedRoleFilter) {
      'Dibuat' => _vm.myTeams.where((t) => t.isOwner).toList(),
      'Diikuti' => _vm.myTeams.where((t) => !t.isOwner).toList(),
      _ => _vm.myTeams,
    };
  }

  Widget _buildRoleFilterBar() {
    final totalAll = _vm.myTeams.length;
    final totalOwned = _vm.myTeams.where((t) => t.isOwner).length;
    final totalJoined = totalAll - totalOwned;
    final options = [
      ('Semua', 'Semua ($totalAll)'),
      ('Dibuat', 'Tim Saya Buat ($totalOwned)'),
      ('Diikuti', 'Tim Diikuti ($totalJoined)'),
    ];

    return SizedBox(
      height: 48,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 2),
        itemCount: options.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final (key, label) = options[index];
          final selected = _selectedRoleFilter == key;
          return ChoiceChip(
            label: Text(
              label,
              style: AppTextStyles.labelSm.copyWith(
                color: selected ? Colors.white : AppColors.text,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
              ),
            ),
            selected: selected,
            onSelected: (_) => setState(() => _selectedRoleFilter = key),
            selectedColor: AppColors.primary,
            backgroundColor: AppColors.surface,
            side: BorderSide(
              color: selected ? AppColors.primary : AppColors.border,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(99),
            ),
            showCheckmark: false,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          );
        },
      ),
    );
  }

  Widget _buildTeamList() {
    final teams = _filteredTeams;
    if (teams.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.groups_outlined,
                size: 56,
                color: AppColors.textMuted,
              ),
              const SizedBox(height: 12),
              Text(
                _selectedRoleFilter == 'Dibuat'
                    ? 'Anda belum membuat tim'
                    : 'Anda belum tergabung di tim lain',
                style: AppTextStyles.titleMd,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 6),
              Text(
                _selectedRoleFilter == 'Dibuat'
                    ? 'Tekan tombol "+ Buat Tim" untuk membentuk tim baru.'
                    : 'Ajukan bergabung pada tim di Feed Beranda atau terima undangan masuk.',
                style: AppTextStyles.bodySm,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }

    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: _vm.loadMyTeams,
      child: LayoutBuilder(
        builder: (context, constraints) {
          // Semua layar tampil GridView: mobile = 2 kolom, tablet = 2-3 kolom, desktop = 3 kolom
          final crossAxisCount = constraints.maxWidth > 960
              ? 3
              : constraints.maxWidth > 600
                  ? 2
                  : 2; // mobile juga 2 kolom
          return GridView.builder(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 100),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: crossAxisCount,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              mainAxisExtent: 248,
            ),
            itemCount: teams.length,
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
          );
        },
      ),
    );
  }

  Widget _buildFAB() {
    return Container(
      height: 52,
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(26),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.38),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(26),
          onTap: () => _navigateToCreate(),
          child: const Padding(
            padding: EdgeInsets.symmetric(horizontal: 20, vertical: 13),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.add_rounded, color: Colors.white, size: 22),
                SizedBox(width: 8),
                Text(
                  'Buat Tim',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    fontFamily: 'Inter',
                  ),
                ),
              ],
            ),
          ),
        ),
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
