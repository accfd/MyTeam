import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../config/app_config.dart';
import '../../../data/model/feed_team_model.dart';
import '../../../data/services/fcm_notification_service.dart';
import '../../../data/services/storage_service.dart';
import '../../../data/services/team_feed_service.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/clay_widgets.dart';
import '../../notifications/widgets/notifications_modal.dart';
import '../../profile/widgets/profile_screen.dart';
import '../../status/widgets/status_hub_screen.dart';
import '../../talent_search/widgets/talent_search_screen.dart';
import '../../team_management/widgets/team_management_screen.dart';
import 'team_feed_detail_screen.dart';

class HomeTabTarget {
  final int tabIndex;
  final int statusSubTab;
  final String? teamRoleFilter;
  final String? teamStatusFilter;
  final String? highlightTeamId;
  final String? highlightTeamName;
  final String? highlightInvitationId;
  final String? highlightApplicationId;

  const HomeTabTarget({
    required this.tabIndex,
    this.statusSubTab = 0,
    this.teamRoleFilter,
    this.teamStatusFilter,
    this.highlightTeamId,
    this.highlightTeamName,
    this.highlightInvitationId,
    this.highlightApplicationId,
  });
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  static final ValueNotifier<HomeTabTarget?> tabNavigationNotifier =
      ValueNotifier<HomeTabTarget?>(null);

  static void navigateToTab(NavigatorState navigator, HomeTabTarget target) {
    tabNavigationNotifier.value = target;
    navigator.popUntil((route) => route.isFirst);
  }

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _nama = '';
  String _token = '';
  String? _foto;
  int _currentTab = 0;
  HomeTabTarget? _activeTarget;
  int _unreadNotifCount = 0;
  FcmNotificationService? _fcmService;

  List<TeamModel> _teams = [];
  bool _loadingTeams = true;
  String? _teamError;

  String _selectedKategori = 'Semua';
  String? _selectedKeahlian;
  final _searchCtrl = TextEditingController();
  Timer? _debounceTimer;
  static const _kategoriList = [
    'Semua',
    'Lomba',
    'Penelitian',
    'Proyek',
    'Lainnya',
  ];

  @override
  void initState() {
    super.initState();
    _applyPendingTabNavigation();
    HomeScreen.tabNavigationNotifier.addListener(_onExternalTabNavigation);
    _initSession();
    _loadUnreadNotif();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      try {
        _fcmService = context.read<FcmNotificationService?>();
        _fcmService?.incomingMessageSignal.addListener(_loadUnreadNotif);
      } catch (_) {}
    });
  }

  void _applyPendingTabNavigation() {
    final target = HomeScreen.tabNavigationNotifier.value;
    if (target == null) return;
    _currentTab = target.tabIndex;
    _activeTarget = target;
  }

  void _onExternalTabNavigation() {
    final target = HomeScreen.tabNavigationNotifier.value;
    if (target == null || !mounted) return;
    setState(() {
      _currentTab = target.tabIndex;
      _activeTarget = target;
    });
    _loadUnreadNotif();
  }

  Future<void> _initSession() async {
    final nama = await StorageService.getNama();
    final token = await StorageService.getToken();
    final foto = await StorageService.getFoto();
    if (mounted) {
      setState(() {
        _nama = nama ?? 'Mahasiswa';
        _token = token ?? '';
        _foto = foto;
      });
    }
    await _loadTeams();
  }

  Future<void> _loadUnreadNotif() async {
    try {
      final count = await TeamFeedService.fetchUnreadNotificationCount();
      if (mounted) setState(() => _unreadNotifCount = count);
    } catch (_) {}
  }

  void _onSearchChanged(String value) {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 400), () {
      _loadTeams(search: value.trim());
    });
    setState(() {});
  }

  Future<void> _loadTeams({String? search}) async {
    final query = search ?? _searchCtrl.text.trim();
    final isDefaultFeed = query.isEmpty &&
        _selectedKategori == 'Semua' &&
        (_selectedKeahlian == null || _selectedKeahlian!.trim().isEmpty);

    if (isDefaultFeed && _teams.isEmpty) {
      final cached = await TeamService.getCachedFeed();
      if (cached != null && cached.isNotEmpty && mounted) {
        setState(() {
          _teams = cached;
          _loadingTeams = false;
          _teamError = null;
        });
      }
    }

    if (_teams.isEmpty && mounted) {
      setState(() {
        _loadingTeams = true;
        _teamError = null;
      });
    }

    try {
      final teams = await TeamService.fetchFeed(
        token: _token,
        search: query.isNotEmpty ? query : null,
        kategori: _selectedKategori == 'Semua' ? null : _selectedKategori,
        keahlian: (_selectedKeahlian != null &&
                _selectedKeahlian!.trim().isNotEmpty)
            ? _selectedKeahlian!.trim()
            : null,
      );
      if (mounted) {
        setState(() {
          _teams = teams;
          _teamError = null;
        });
      }
    } catch (e) {
      if (mounted && _teams.isEmpty) {
        setState(
          () => _teamError = e.toString().replaceFirst('Exception: ', ''),
        );
      }
    } finally {
      if (mounted) setState(() => _loadingTeams = false);
    }
  }

  @override
  void dispose() {
    HomeScreen.tabNavigationNotifier.removeListener(_onExternalTabNavigation);
    _fcmService?.incomingMessageSignal.removeListener(_loadUnreadNotif);
    _debounceTimer?.cancel();
    _searchCtrl.dispose();
    super.dispose();
  }

  String _firstName() {
    final clean = _nama.trim();
    if (clean.isEmpty) return 'Mahasiswa';
    return clean.split(RegExp(r'\s+')).first;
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

  ImageProvider? _avatarImage(String? path) {
    if (path == null || path.trim().isEmpty) return null;
    final trimmed = path.trim();
    if (trimmed.startsWith('assets/')) return AssetImage(trimmed);
    final url = _resolveUrl(trimmed);
    if (url.isEmpty) return null;
    return NetworkImage(url);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      extendBody: true,
      body: ClayBackground(
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 220),
          switchInCurve: Curves.easeOutCubic,
          switchOutCurve: Curves.easeInCubic,
          transitionBuilder: (child, anim) =>
              FadeTransition(opacity: anim, child: child),
          child: KeyedSubtree(
            key: ValueKey<int>(_currentTab),
            child: _buildBody(),
          ),
        ),
      ),
      bottomNavigationBar: ClayFloatingNavBar(
        currentIndex: _currentTab,
        onTap: (index) => setState(() {
          _currentTab = index;
          _activeTarget = null;
          HomeScreen.tabNavigationNotifier.value = null;
        }),
      ),
    );
  }

  Widget _buildBody() {
    final target = _activeTarget;
    switch (_currentTab) {
      case 0:
        return _buildFeedBody();
      case 1:
        return const TalentSearchScreen();
      case 2:
        return TeamManagementScreen(
          showAppBar: true,
          initialRoleFilter: target?.tabIndex == 2 ? target?.teamRoleFilter : null,
          initialStatusFilter:
              target?.tabIndex == 2 ? target?.teamStatusFilter : null,
          highlightTeamId: target?.tabIndex == 2 ? target?.highlightTeamId : null,
          highlightApplicationId:
              target?.tabIndex == 2 ? target?.highlightApplicationId : null,
        );
      case 3:
        return StatusHubScreen(
          initialSubTab: target?.tabIndex == 3 ? target!.statusSubTab : 0,
          highlightTeamId: target?.tabIndex == 3 ? target?.highlightTeamId : null,
          highlightTeamName:
              target?.tabIndex == 3 ? target?.highlightTeamName : null,
          highlightInvitationId:
              target?.tabIndex == 3 ? target?.highlightInvitationId : null,
        );
      case 4:
        return const ProfileScreen(showAppBar: true);
      default:
        return const SizedBox.shrink();
    }
  }

  Widget _buildFeedBody() {
    return SafeArea(
      bottom: false,
      child: RefreshIndicator(
        color: AppColors.primary,
        backgroundColor: Colors.white,
        onRefresh: () async {
          await Future.wait([_loadTeams(), _loadUnreadNotif()]);
        },
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(
            parent: BouncingScrollPhysics(),
          ),
          slivers: [
            SliverToBoxAdapter(child: _buildBerandaHeader()),
            SliverToBoxAdapter(child: _buildSearchAndFilterBar()),
            SliverToBoxAdapter(child: _buildKategoriChips()),
            if (_selectedKeahlian != null && _selectedKeahlian!.isNotEmpty)
              SliverToBoxAdapter(child: _buildActiveSkillChip()),
            SliverToBoxAdapter(child: _buildSectionTitle()),
            SliverToBoxAdapter(child: _buildTeamList()),
            const SliverToBoxAdapter(child: SizedBox(height: 112)),
          ],
        ),
      ),
    );
  }

  Widget _buildBerandaHeader() {
    final avatar = _avatarImage(_foto);
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 14),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Halo, ${_firstName()} 👋',
                  style: AppTextStyles.headlineMd,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  'Temukan timmu hari ini',
                  style: AppTextStyles.bodyMd.copyWith(
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Stack(
            clipBehavior: Clip.none,
            children: [
              ClayIconButton(
                icon: Icons.notifications_outlined,
                size: 44,
                iconSize: 22,
                tooltip: 'Notifikasi',
                onPressed: () async {
                  await NotificationsModal.show(context);
                  await _loadUnreadNotif();
                },
              ),
              if (_unreadNotifCount > 0)
                Positioned(
                  top: 9,
                  right: 9,
                  child: Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: AppColors.secondary,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 1.5),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: () => setState(() => _currentTab = 4),
            child: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.16),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
                color: AppColors.primaryContainer,
              ),
              child: ClipOval(
                child: avatar != null
                    ? Image(
                        image: avatar,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => _avatarFallback(),
                      )
                    : _avatarFallback(),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _avatarFallback() {
    final initial =
        _nama.trim().isNotEmpty ? _nama.trim()[0].toUpperCase() : 'M';
    return Center(
      child: Text(
        initial,
        style: AppTextStyles.titleMd.copyWith(color: AppColors.primary),
      ),
    );
  }

  Widget _buildSearchAndFilterBar() {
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
                    color: AppColors.onSurfaceVariant,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: _searchCtrl,
                      onChanged: _onSearchChanged,
                      style: AppTextStyles.bodyMd,
                      decoration: InputDecoration(
                        hintText: 'Cari nama kegiatan atau tim',
                        hintStyle: AppTextStyles.bodyMd.copyWith(
                          color: AppColors.onSurfaceVariant,
                        ),
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        filled: false,
                        contentPadding:
                            const EdgeInsets.symmetric(vertical: 11),
                        isDense: true,
                      ),
                    ),
                  ),
                  if (_searchCtrl.text.isNotEmpty)
                    GestureDetector(
                      onTap: () {
                        _searchCtrl.clear();
                        _loadTeams(search: '');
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
          GestureDetector(
            onTap: _openFilterModal,
            child: Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                gradient: AppColors.primaryButtonGradient,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.36),
                    blurRadius: 20,
                    spreadRadius: -4,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: const Icon(
                Icons.tune_rounded,
                color: Colors.white,
                size: 22,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildKategoriChips() {
    return SizedBox(
      height: 46,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 3),
        itemCount: _kategoriList.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final kat = _kategoriList[index];
          final active = _selectedKategori == kat;
          return GestureDetector(
            onTap: () {
              if (_selectedKategori == kat) return;
              setState(() => _selectedKategori = kat);
              _loadTeams();
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                gradient: active
                    ? AppColors.primaryButtonGradient
                    : AppColors.cardGradient,
                borderRadius: BorderRadius.circular(999),
                border: active
                    ? null
                    : Border.all(
                        color: Colors.white.withValues(alpha: 0.9),
                        width: 1.5,
                      ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withValues(
                      alpha: active ? 0.32 : 0.10,
                    ),
                    blurRadius: 16,
                    spreadRadius: -4,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              alignment: Alignment.center,
              child: Text(
                kat,
                style: AppTextStyles.labelMd.copyWith(
                  color: active ? Colors.white : AppColors.onSurface,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildActiveSkillChip() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 10, 24, 0),
      child: Row(
        children: [
          ClayChip(
            label: 'Keahlian: $_selectedKeahlian',
            backgroundColor: AppColors.primaryContainer,
            textColor: AppColors.primary,
            onDelete: () {
              setState(() => _selectedKeahlian = null);
              _loadTeams();
            },
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text('Tim Terbaru', style: AppTextStyles.titleMd),
          if (!_loadingTeams && _teams.isNotEmpty)
            Text(
              '${_teams.length} tim',
              style: AppTextStyles.labelSm.copyWith(
                color: AppColors.textMuted,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildTeamList() {
    if (_loadingTeams) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          children: List.generate(3, (_) => _buildSkeletonCard()),
        ),
      );
    }

    if (_teamError != null) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        child: ClayCard(
          borderRadius: 28,
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              const Clay3DBadgeIcon(
                icon: Icons.cloud_off_rounded,
                isDanger: true,
                size: 56,
              ),
              const SizedBox(height: 12),
              Text('Gagal Memuat Tim', style: AppTextStyles.titleMd),
              const SizedBox(height: 6),
              Text(
                _teamError!,
                textAlign: TextAlign.center,
                style: AppTextStyles.bodyMd.copyWith(
                  color: AppColors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 16),
              ClayButton(
                label: 'Coba Lagi',
                icon: Icons.refresh_rounded,
                onPressed: _loadTeams,
              ),
            ],
          ),
        ),
      );
    }

    if (_teams.isEmpty) {
      final isFiltered = _searchCtrl.text.trim().isNotEmpty ||
          _selectedKategori != 'Semua' ||
          (_selectedKeahlian != null && _selectedKeahlian!.isNotEmpty);
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
        child: ClayCard(
          borderRadius: 28,
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              Clay3DBadgeIcon(
                icon: isFiltered
                    ? Icons.search_off_rounded
                    : Icons.groups_rounded,
                size: 64,
              ),
              const SizedBox(height: 14),
              Text(
                isFiltered ? 'Tidak Ada Tim Ditemukan' : 'Belum Ada Tim Terbuka',
                style: AppTextStyles.headlineMd,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 6),
              Text(
                isFiltered
                    ? 'Tidak ditemukan tim yang cocok dengan kata kunci atau filter saat ini.'
                    : 'Belum ada tim yang membuka lowongan anggota saat ini. Jadilah yang pertama membuat tim!',
                style: AppTextStyles.bodyMd.copyWith(
                  color: AppColors.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 18),
              ClayButton(
                label: isFiltered ? 'Reset Filter' : 'Buat Tim Baru',
                icon: isFiltered
                    ? Icons.filter_alt_off_rounded
                    : Icons.add_rounded,
                onPressed: isFiltered
                    ? _resetAllFilters
                    : () => setState(() => _currentTab = 2),
              ),
            ],
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        children: _teams
            .map(
              (team) => Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: _buildTeamCard(team),
              ),
            )
            .toList(),
      ),
    );
  }

  Widget _buildSkeletonCard() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: ClayCard(
        borderRadius: 28,
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: AppColors.surfaceVariant,
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 72,
                        height: 16,
                        decoration: BoxDecoration(
                          color: AppColors.surfaceVariant,
                          borderRadius: BorderRadius.circular(99),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        width: double.infinity,
                        height: 16,
                        decoration: BoxDecoration(
                          color: AppColors.surfaceVariant,
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Container(
                        width: 160,
                        height: 12,
                        decoration: BoxDecoration(
                          color: AppColors.surfaceVariant,
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTeamCard(TeamModel team) {
    final poster = team.posterUrl != null ? _resolveUrl(team.posterUrl) : '';
    final leaderAvatar = _avatarImage(team.fotoProfil);

    final skills = <String>[];
    for (final k in team.kebutuhanTim) {
      for (final s in k.keahlianList) {
        if (!skills.contains(s)) skills.add(s);
      }
      if (skills.length < 2 &&
          k.posisi.isNotEmpty &&
          !skills.contains(k.posisi)) {
        skills.add(k.posisi);
      }
    }

    return ClayCard(
      borderRadius: 28,
      padding: const EdgeInsets.all(16),
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => TeamFeedDetailScreen(
              idTim: team.idTim,
              namaTim: team.namaTim,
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
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.white, width: 1.5),
                  color: AppColors.primaryContainer,
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(11),
                  child: poster.isNotEmpty
                      ? Image.network(
                          poster,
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
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        ClayChip(
                          label: team.kategori,
                          backgroundColor: AppColors.tertiaryContainer,
                          textColor: AppColors.onTertiaryContainer,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 3,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            team.totalPosisiTerbuka > 0
                                ? '${team.totalPosisiTerbuka} posisi tersisa'
                                : 'Posisi terpenuhi',
                            style: AppTextStyles.labelSm.copyWith(
                              color: team.totalPosisiTerbuka > 0
                                  ? AppColors.primary
                                  : AppColors.onSurfaceVariant,
                              fontWeight: FontWeight.w600,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      team.namaTim,
                      style: AppTextStyles.titleMd,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      team.namaKegiatan,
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

          if (skills.isNotEmpty) ...[
            const SizedBox(height: 12),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: skills
                  .take(4)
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

          const SizedBox(height: 12),
          const Divider(height: 1, color: AppColors.outlineVariant),
          const SizedBox(height: 10),

          Row(
            children: [
              Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 1.5),
                  color: AppColors.primaryContainer,
                ),
                child: ClipOval(
                  child: leaderAvatar != null
                      ? Image(
                          image: leaderAvatar,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => _leaderInitial(team),
                        )
                      : _leaderInitial(team),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  team.namaPengguna.isNotEmpty
                      ? team.namaPengguna
                      : 'Ketua Tim',
                  style: AppTextStyles.labelSm.copyWith(
                    color: AppColors.onSurfaceVariant,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                size: 20,
                color: AppColors.primary,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _leaderInitial(TeamModel team) {
    final c = team.namaPengguna.trim().isNotEmpty
        ? team.namaPengguna.trim()[0].toUpperCase()
        : 'T';
    return Center(
      child: Text(
        c,
        style: const TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w700,
          color: AppColors.primary,
        ),
      ),
    );
  }

  void _openFilterModal() {
    String tempKategori = _selectedKategori;
    String? tempKeahlian = _selectedKeahlian;
    final keahlianCtrl = TextEditingController(text: _selectedKeahlian ?? '');

    const skillSuggestions = [
      'Flutter',
      'UI/UX',
      'Data Science',
      'Public Speaking',
      'Penulisan',
    ];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return AnimatedPadding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
              ),
              duration: const Duration(milliseconds: 180),
              child: ClayBottomSheetContainer(
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Filter Tim', style: AppTextStyles.headlineMd),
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

                      Text('Kategori Kegiatan', style: AppTextStyles.titleMd),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: _kategoriList.map((kat) {
                          final isSel = kat == tempKategori;
                          return GestureDetector(
                            onTap: () =>
                                setModalState(() => tempKategori = kat),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                gradient: isSel
                                    ? AppColors.primaryButtonGradient
                                    : AppColors.cardGradient,
                                borderRadius: BorderRadius.circular(999),
                                border: isSel
                                    ? null
                                    : Border.all(
                                        color:
                                            Colors.white.withValues(alpha: 0.9),
                                        width: 1.5,
                                      ),
                                boxShadow: [
                                  BoxShadow(
                                    color: AppColors.primary.withValues(
                                      alpha: isSel ? 0.30 : 0.10,
                                    ),
                                    blurRadius: 14,
                                    spreadRadius: -4,
                                    offset: const Offset(0, 6),
                                  ),
                                ],
                              ),
                              child: Text(
                                kat,
                                style: AppTextStyles.labelMd.copyWith(
                                  color:
                                      isSel ? Colors.white : AppColors.onSurface,
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 16),

                      Text(
                        'Keahlian yang Dibutuhkan',
                        style: AppTextStyles.titleMd,
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: skillSuggestions.map((skill) {
                          final isSel = tempKeahlian?.toLowerCase() ==
                              skill.toLowerCase();
                          return GestureDetector(
                            onTap: () {
                              setModalState(() {
                                if (isSel) {
                                  tempKeahlian = null;
                                  keahlianCtrl.clear();
                                } else {
                                  tempKeahlian = skill;
                                  keahlianCtrl.text = skill;
                                }
                              });
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                gradient: isSel
                                    ? AppColors.primaryButtonGradient
                                    : AppColors.cardGradient,
                                borderRadius: BorderRadius.circular(999),
                                border: isSel
                                    ? null
                                    : Border.all(
                                        color:
                                            Colors.white.withValues(alpha: 0.9),
                                        width: 1.5,
                                      ),
                                boxShadow: [
                                  BoxShadow(
                                    color: AppColors.primary.withValues(
                                      alpha: isSel ? 0.30 : 0.10,
                                    ),
                                    blurRadius: 14,
                                    spreadRadius: -4,
                                    offset: const Offset(0, 6),
                                  ),
                                ],
                              ),
                              child: Text(
                                skill,
                                style: AppTextStyles.labelMd.copyWith(
                                  color:
                                      isSel ? Colors.white : AppColors.onSurface,
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 12),

                      ClayTextField(
                        controller: keahlianCtrl,
                        hint: 'Ketik keahlian lainnya...',
                        prefixIcon: Icons.edit_outlined,
                        onChanged: (val) =>
                            setModalState(() => tempKeahlian = val.trim()),
                      ),
                      const SizedBox(height: 20),

                      Row(
                        children: [
                          Expanded(
                            child: ClayButton(
                              label: 'Reset',
                              variant: ClayButtonVariant.secondary,
                              onPressed: () {
                                Navigator.pop(ctx);
                                _resetAllFilters();
                              },
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: ClayButton(
                              label: 'Terapkan Filter',
                              onPressed: () {
                                Navigator.pop(ctx);
                                setState(() {
                                  _selectedKategori = tempKategori;
                                  final typed = keahlianCtrl.text.trim();
                                  _selectedKeahlian =
                                      typed.isNotEmpty ? typed : tempKeahlian;
                                });
                                _loadTeams();
                              },
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _resetAllFilters() {
    setState(() {
      _searchCtrl.clear();
      _selectedKategori = 'Semua';
      _selectedKeahlian = null;
    });
    _loadTeams(search: '');
  }
}
