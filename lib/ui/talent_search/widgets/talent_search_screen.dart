import 'package:flutter/material.dart';
import '../../../config/app_config.dart';
import '../../../data/model/talent_member_model.dart';
import '../../../data/services/team_feed_service.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/clay_widgets.dart';
import '../../notifications/widgets/notifications_modal.dart';
import '../view_models/talent_search_viewmodel.dart';
import 'member_detail_screen.dart';

/// Layar Cari Talenta — mengikuti desain Stitch ("MyTeam — Cari Anggota" & "MyTeam — Filter Anggota")
class TalentSearchScreen extends StatefulWidget {
  const TalentSearchScreen({super.key});

  @override
  State<TalentSearchScreen> createState() => _TalentSearchScreenState();
}

class _TalentSearchScreenState extends State<TalentSearchScreen>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  final _searchCtrl = TextEditingController();
  final _viewModel = TalentSearchViewModel();
  String? _selectedProdi;
  int _unreadNotifCount = 0;

  @override
  void initState() {
    super.initState();
    _viewModel.init();
    _loadUnread();
  }

  Future<void> _loadUnread() async {
    try {
      final count = await TeamFeedService.fetchUnreadNotificationCount();
      if (mounted) setState(() => _unreadNotifCount = count);
    } catch (_) {}
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    _viewModel.dispose();
    super.dispose();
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

  List<TalentMemberModel> get _visibleMembers {
    if (_selectedProdi == null || _selectedProdi == 'Semua') {
      return _viewModel.members;
    }
    final target = _selectedProdi!.toLowerCase();
    return _viewModel.members
        .where((m) => m.programStudi.toLowerCase().contains(target))
        .toList();
  }

  int get _activeFilterCount {
    int count = 0;
    if (_selectedProdi != null && _selectedProdi != 'Semua') count++;
    if (_viewModel.activeFilterKeahlian != null) count++;
    if (_viewModel.activeFilterMinat != null) count++;
    return count;
  }

  void _openFilterSheet() {
    String tempProdi = _selectedProdi ?? 'Semua';
    String? tempKeahlian = _viewModel.activeFilterKeahlian;
    String? tempMinat = _viewModel.activeFilterMinat;

    final prodiOptions = <String>{
      'Semua',
      ..._viewModel.dynamicProdi,
      if (_selectedProdi != null && _selectedProdi != 'Semua') _selectedProdi!,
    }.toList();

    final skillOptions = <String>{
      ?tempKeahlian,
      ..._viewModel.dynamicKeahlian,
    }.toList();

    final interestOptions = <String>{
      ?tempMinat,
      ..._viewModel.dynamicMinat,
    }.toList();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return ClayBottomSheetContainer(
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Filter Anggota', style: AppTextStyles.headlineMd),
                        ClayIconButton(
                          icon: Icons.close_rounded,
                          size: 36,
                          iconSize: 18,
                          iconColor: AppColors.onSurfaceVariant,
                          onPressed: () => Navigator.pop(ctx),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    Text('Program Studi', style: AppTextStyles.titleMd),
                    const SizedBox(height: 8),
                    _buildMaxRowsChipWrap(
                      options: prodiOptions,
                      maxRows: 3,
                      isSelected: (p) => tempProdi == p,
                      onTapOption: (p) => setModalState(() => tempProdi = p),
                    ),
                    const SizedBox(height: 16),

                    Text('Keahlian', style: AppTextStyles.titleMd),
                    const SizedBox(height: 8),
                    if (skillOptions.isEmpty)
                      Text(
                        'Belum ada data keahlian dari pengguna.',
                        style: AppTextStyles.bodySm.copyWith(
                          color: AppColors.onSurfaceVariant,
                        ),
                      )
                    else
                      _buildMaxRowsChipWrap(
                        options: skillOptions,
                        maxRows: 3,
                        isSelected: (s) => tempKeahlian == s,
                        onTapOption: (s) => setModalState(
                          () => tempKeahlian = tempKeahlian == s ? null : s,
                        ),
                      ),
                    const SizedBox(height: 16),

                    Text('Minat Kegiatan', style: AppTextStyles.titleMd),
                    const SizedBox(height: 8),
                    if (interestOptions.isEmpty)
                      Text(
                        'Belum ada data minat dari pengguna.',
                        style: AppTextStyles.bodySm.copyWith(
                          color: AppColors.onSurfaceVariant,
                        ),
                      )
                    else
                      _buildMaxRowsChipWrap(
                        options: interestOptions,
                        maxRows: 3,
                        isSelected: (m) => tempMinat == m,
                        onTapOption: (m) => setModalState(
                          () => tempMinat = tempMinat == m ? null : m,
                        ),
                      ),
                    const SizedBox(height: 22),

                    Row(
                      children: [
                        Expanded(
                          child: ClayButton(
                            label: 'Reset',
                            variant: ClayButtonVariant.secondary,
                            onPressed: () {
                              Navigator.pop(ctx);
                              setState(() => _selectedProdi = null);
                              _searchCtrl.clear();
                              _viewModel.clearFilters();
                            },
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: ClayButton(
                            label: 'Terapkan Filter',
                            onPressed: () {
                              Navigator.pop(ctx);
                              setState(() {
                                _selectedProdi =
                                    tempProdi == 'Semua' ? null : tempProdi;
                              });
                              _viewModel.applyFilters(
                                keahlian: tempKeahlian,
                                minat: tempMinat,
                                queryText: _searchCtrl.text,
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildMaxRowsChipWrap({
    required List<String> options,
    required int maxRows,
    required bool Function(String value) isSelected,
    required ValueChanged<String> onTapOption,
  }) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final maxWidth = constraints.maxWidth;
        const spacing = 8.0;
        const horizontalChipExtra = 36.0; // padding 16*2 + border 1.5*2 + margin
        final textScaler = MediaQuery.textScalerOf(context);

        final fitted = <String>[];
        double currentRowWidth = 0;
        int currentRow = 1;

        for (final label in options) {
          final painter = TextPainter(
            text: TextSpan(
              text: label,
              style: AppTextStyles.labelMd,
            ),
            maxLines: 1,
            textDirection: TextDirection.ltr,
            textScaler: textScaler,
          )..layout();

          final chipWidth =
              (painter.width + horizontalChipExtra).clamp(0.0, maxWidth);

          if (currentRowWidth == 0) {
            fitted.add(label);
            currentRowWidth = chipWidth;
          } else if (currentRowWidth + spacing + chipWidth <= maxWidth) {
            fitted.add(label);
            currentRowWidth += spacing + chipWidth;
          } else {
            currentRow++;
            if (currentRow > maxRows) {
              break;
            }
            fitted.add(label);
            currentRowWidth = chipWidth;
          }
        }

        return Wrap(
          spacing: spacing,
          runSpacing: 8,
          children: fitted
              .map(
                (label) => ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: maxWidth),
                  child: _filterPill(
                    label: label,
                    active: isSelected(label),
                    onTap: () => onTapOption(label),
                  ),
                ),
              )
              .toList(),
        );
      },
    );
  }

  Widget _filterPill({
    required String label,
    required bool active,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          gradient:
              active ? AppColors.primaryButtonGradient : AppColors.cardGradient,
          borderRadius: BorderRadius.circular(999),
          border: active
              ? null
              : Border.all(color: Colors.white.withValues(alpha: 0.9), width: 1.5),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withValues(alpha: active ? 0.30 : 0.10),
              blurRadius: 14,
              spreadRadius: -4,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTextStyles.labelMd.copyWith(
            color: active ? Colors.white : AppColors.onSurface,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return SafeArea(
      bottom: false,
      child: ListenableBuilder(
        listenable: _viewModel,
        builder: (context, _) {
          final visible = _visibleMembers;
          return RefreshIndicator(
            color: AppColors.primary,
            onRefresh: () async {
              await Future.wait([
                _viewModel.loadMembers(
                  q: _searchCtrl.text.trim().isNotEmpty
                      ? _searchCtrl.text.trim()
                      : null,
                ),
                _loadUnread(),
              ]);
            },
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(
                parent: BouncingScrollPhysics(),
              ),
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              slivers: [
                SliverToBoxAdapter(child: _buildHeader()),
                SliverToBoxAdapter(child: _buildSearchRow()),
                SliverToBoxAdapter(child: _buildResultsHeading(visible.length)),
                SliverToBoxAdapter(child: _buildBody(visible)),
                const SliverToBoxAdapter(child: SizedBox(height: 112)),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 14),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: AppColors.primaryButtonGradient,
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.34),
                  blurRadius: 16,
                  spreadRadius: -4,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: const Icon(
              Icons.school_outlined,
              color: Colors.white,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Cari Talenta', style: AppTextStyles.headlineLg),
                Text(
                  'Calon anggota tim Unand',
                  style: AppTextStyles.labelSm.copyWith(
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          ClayIconButton(
            icon: Icons.refresh_rounded,
            tooltip: 'Muat ulang',
            onPressed: () => _viewModel.loadMembers(
              q: _searchCtrl.text.trim().isNotEmpty
                  ? _searchCtrl.text.trim()
                  : null,
            ),
          ),
          const SizedBox(width: 8),
          ClayIconButton(
            icon: Icons.notifications_outlined,
            tooltip: 'Notifikasi',
            badgeCount: _unreadNotifCount,
            onPressed: () async {
              await NotificationsModal.show(context);
              await _loadUnread();
            },
          ),
        ],
      ),
    );
  }

  Widget _buildSearchRow() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 14),
      child: Row(
        children: [
          Expanded(
            child: ClayInsetBox(
              borderRadius: 20,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
              child: Row(
                children: [
                  const Icon(
                    Icons.search_rounded,
                    size: 20,
                    color: AppColors.primary,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: _searchCtrl,
                      textInputAction: TextInputAction.search,
                      onSubmitted: (v) => _viewModel.onSearch(v),
                      onChanged: (v) {
                        setState(() {});
                        if (v.trim().isEmpty) _viewModel.onSearch('');
                      },
                      style: AppTextStyles.bodyMd,
                      decoration: InputDecoration(
                        hintText: 'Cari nama, NIM, atau prodi...',
                        hintStyle: AppTextStyles.bodyMd.copyWith(
                          color: AppColors.onSurfaceVariant,
                        ),
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        filled: false,
                        contentPadding:
                            const EdgeInsets.symmetric(vertical: 10),
                        isDense: true,
                      ),
                    ),
                  ),
                  if (_searchCtrl.text.isNotEmpty)
                    GestureDetector(
                      onTap: () {
                        _searchCtrl.clear();
                        _viewModel.onSearch('');
                        setState(() {});
                      },
                      child: const Icon(
                        Icons.close_rounded,
                        size: 18,
                        color: AppColors.textMuted,
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 10),
          ClayIconButton(
            icon: Icons.tune_rounded,
            size: 44,
            iconSize: 22,
            iconColor: AppColors.primary,
            badgeCount: _activeFilterCount,
            tooltip: 'Filter Anggota',
            onPressed: _openFilterSheet,
          ),
        ],
      ),
    );
  }

  Widget _buildResultsHeading(int count) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 12),
      child: Row(
        children: [
          Container(
            width: 4,
            height: 16,
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(999),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            (_viewModel.hasSearched || _activeFilterCount > 0)
                ? 'Hasil Pencarian'
                : 'Semua Talenta',
            style: AppTextStyles.titleMd,
          ),
          const SizedBox(width: 8),
          ClayChip(
            label: '$count',
            backgroundColor: AppColors.primaryContainer,
            textColor: AppColors.onPrimaryContainer,
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 2),
          ),
        ],
      ),
    );
  }

  Widget _buildBody(List<TalentMemberModel> members) {
    if (_viewModel.isLoading) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 48),
        child: Center(
          child: CircularProgressIndicator(color: AppColors.primary),
        ),
      );
    }

    if (_viewModel.errorMessage != null) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        child: ClayCard(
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
                _viewModel.errorMessage!,
                textAlign: TextAlign.center,
                style: AppTextStyles.bodyMd,
              ),
              const SizedBox(height: 14),
              ClayButton(
                label: 'Coba Lagi',
                onPressed: () => _viewModel.loadMembers(),
              ),
            ],
          ),
        ),
      );
    }

    if (members.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        child: ClayCard(
          borderRadius: 28,
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const Clay3DBadgeIcon(
                icon: Icons.person_search_rounded,
                size: 64,
              ),
              const SizedBox(height: 14),
              Text('Belum Ada Talenta Cocok', style: AppTextStyles.headlineMd),
              const SizedBox(height: 6),
              Text(
                'Coba ubah kata kunci pencarian atau reset filter.',
                style: AppTextStyles.bodyMd.copyWith(
                  color: AppColors.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              ClayButton(
                label: 'Reset Filter',
                onPressed: () {
                  setState(() => _selectedProdi = null);
                  _searchCtrl.clear();
                  _viewModel.clearFilters();
                },
              ),
            ],
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        children: members
            .map(
              (m) => Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: _buildCandidateCard(m),
              ),
            )
            .toList(),
      ),
    );
  }

  Widget _buildCandidateCard(TalentMemberModel member) {
    final fotoUrl = _resolveUrl(member.fotoProfil);

    return ClayCard(
      borderRadius: 28,
      padding: const EdgeInsets.all(16),
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => MemberDetailScreen(
              member: member,
              myUserId: _viewModel.myUserId,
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
              Stack(
                children: [
                  Container(
                    width: 48,
                    height: 48,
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
                              errorBuilder: (_, _, _) => Center(
                                child: Text(
                                  member.inisial,
                                  style: AppTextStyles.titleMd.copyWith(
                                    color: AppColors.primary,
                                  ),
                                ),
                              ),
                            )
                          : Center(
                              child: Text(
                                member.inisial,
                                style: AppTextStyles.titleMd.copyWith(
                                  color: AppColors.primary,
                                ),
                              ),
                            ),
                    ),
                  ),
                  Positioned(
                    right: 0,
                    bottom: 0,
                    child: Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: AppColors.tertiary,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      member.namaPengguna,
                      style: AppTextStyles.titleMd,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      '${member.programStudi.isNotEmpty ? member.programStudi : "Mahasiswa Unand"} · ${member.nim}',
                      style: AppTextStyles.labelSm.copyWith(
                        color: AppColors.onSurfaceVariant,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              if (member.ipk != null) ...[
                const SizedBox(width: 8),
                ClayChip(
                  label: 'IPK ${member.ipk!.toStringAsFixed(2)}',
                  backgroundColor: AppColors.secondaryContainer,
                  textColor: AppColors.onSecondaryContainer,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                ),
              ],
            ],
          ),

          if (member.deskripsiSingkat.trim().isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              member.deskripsiSingkat,
              style: AppTextStyles.bodyMd.copyWith(
                color: AppColors.onSurfaceVariant,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],

          if (member.keahlian.isNotEmpty || member.minat.isNotEmpty) ...[
            const SizedBox(height: 10),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                ...member.keahlian.take(2).map(
                      (s) => ClayChip(
                        label: s,
                        backgroundColor: AppColors.primaryContainer,
                        textColor: AppColors.onPrimaryContainer,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 3,
                        ),
                      ),
                    ),
                ...member.minat.take(2).map(
                      (m) => ClayChip(
                        label: m,
                        backgroundColor: AppColors.tertiaryContainer,
                        textColor: AppColors.onTertiaryContainer,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 3,
                        ),
                      ),
                    ),
              ],
            ),
          ],

          const SizedBox(height: 12),
          const Divider(height: 1, color: AppColors.outlineVariant),
          const SizedBox(height: 10),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.workspace_premium_rounded,
                    size: 16,
                    color: AppColors.secondary,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '${member.totalPengalaman} kegiatan',
                    style: AppTextStyles.labelSm.copyWith(
                      color: AppColors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
              ClayChip(
                label: 'Lihat Profil',
                icon: Icons.arrow_forward_rounded,
                backgroundColor: AppColors.primaryContainer,
                textColor: AppColors.onPrimaryContainer,
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
