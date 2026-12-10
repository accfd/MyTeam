import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/clay_widgets.dart';
import '../../core/widgets/main_header_app_bar.dart';
import '../../auth/widgets/logout_confirmation_sheet.dart';
import '../../../data/model/platform_upload_file.dart';
import '../../../data/model/talent_member_model.dart';
import '../../../data/model/tim_diikuti_model.dart';
import '../../../data/services/storage_service.dart';
import '../view_models/profile_viewmodel.dart';
import 'profile_header_card.dart';
import 'profile_photo_crop_screen.dart';
import 'profile_skeleton.dart';
import 'edit_data_diri_dialog.dart';
import 'form_keahlian_dialog.dart';
import 'form_minat_dialog.dart';
import 'form_pengalaman_dialog.dart';
import 'form_medsos_dialog.dart';
import '../../talent_search/widgets/invite_member_bottom_sheet.dart';
import '../../team_management/utils/media_permission_helper.dart';

/// Layar Profil Mahasiswa & Calon Anggota — Stitch "MyTeam — Profil Saya & Profil Calon Anggota" (FR-01 s/d FR-07)
class ProfileScreen extends StatefulWidget {
  final String? idPenggunaOverride;
  final bool showAppBar;
  final TalentMemberModel? visitingMember;

  const ProfileScreen({
    super.key,
    this.idPenggunaOverride,
    this.showAppBar = true,
    this.visitingMember,
  });

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  final ProfileViewModel _viewModel = ProfileViewModel();
  String? _myUserId;

  bool get _isVisiting => widget.idPenggunaOverride != null && !_isSelf;
  bool get _isSelf =>
      widget.idPenggunaOverride != null &&
      _myUserId != null &&
      widget.idPenggunaOverride == _myUserId;

  String? get _targetUserId =>
      (widget.idPenggunaOverride != null && _isSelf)
          ? null
          : widget.idPenggunaOverride;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _tabController.addListener(() {
      if (mounted) setState(() {});
    });
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final uid = await StorageService.getUserId();
      if (mounted) {
        setState(() => _myUserId = uid);
        _viewModel.loadProfile(idPenggunaOverride: _targetUserId);
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _viewModel.dispose();
    super.dispose();
  }

  double get _bottomScrollPadding =>
      (!_isVisiting && widget.showAppBar) ? 124 : 28;

  @override
  Widget build(BuildContext context) {
    final bool isVisitingAppBar = widget.showAppBar && _isVisiting;
    final bool isSelfAppBar = widget.showAppBar && !_isVisiting;

    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: isSelfAppBar
          ? MainHeaderAppBar(
              subtitle: 'Portofolio & Riwayat Diri',
              onRefresh: () =>
                  _viewModel.loadProfile(idPenggunaOverride: _targetUserId),
            )
          : null,
      bottomNavigationBar: (widget.visitingMember != null && !_isSelf)
          ? _buildVisitingBottomBar()
          : null,
      body: ClayBackground(
        child: SafeArea(
          top: !isSelfAppBar,
          bottom: false,
          child: Column(
            children: [
              if (isVisitingAppBar)
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 4),
                  child: Row(
                    children: [
                      ClayIconButton(
                        icon: Icons.arrow_back_rounded,
                        tooltip: 'Kembali',
                        onPressed: () => Navigator.pop(context),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.visitingMember != null
                                  ? 'Profil Calon Anggota'
                                  : 'Profil Mahasiswa',
                              style: AppTextStyles.headlineMd,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            if (widget.visitingMember != null)
                              Text(
                                widget.visitingMember!.namaPengguna,
                                style: AppTextStyles.labelSm.copyWith(
                                  color: AppColors.onSurfaceVariant,
                                  fontWeight: FontWeight.w400,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                          ],
                        ),
                      ),
                      ClayIconButton(
                        icon: Icons.refresh_rounded,
                        tooltip: 'Segarkan Profil',
                        onPressed: () => _viewModel.loadProfile(
                          idPenggunaOverride: _targetUserId,
                        ),
                      ),
                    ],
                  ),
                ),
              Expanded(
                child: ListenableBuilder(
                  listenable: _viewModel,
                  builder: (context, _) {
                    final profile = _viewModel.profile;

                    if (_viewModel.isLoading && profile == null) {
                      return const ProfileSkeleton();
                    }
                    if (_viewModel.errorMessage != null && profile == null) {
                      return _buildErrorView();
                    }
                    if (profile == null) {
                      return const ProfileSkeleton();
                    }

                    return RefreshIndicator(
                      onRefresh: () => _viewModel.loadProfile(
                        idPenggunaOverride: _targetUserId,
                        silent: true,
                      ),
                      color: AppColors.primary,
                      child: NestedScrollView(
                        headerSliverBuilder: (context, _) => [
                          SliverToBoxAdapter(
                            child: ProfileHeaderCard(
                              user: profile.pengguna,
                              onGantiFoto: null,
                              onSettings:
                                  !_isVisiting ? _showSettingsSheet : null,
                            ),
                          ),
                          if (_viewModel.isOfflineData)
                            SliverToBoxAdapter(
                              child: Padding(
                                padding:
                                    const EdgeInsets.fromLTRB(20, 0, 20, 10),
                                child: ClayInsetBox(
                                  borderRadius: 16,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 8,
                                  ),
                                  child: Row(
                                    children: [
                                      const Icon(
                                        Icons.cloud_off_rounded,
                                        size: 16,
                                        color: AppColors.onSecondaryContainer,
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          'Mode offline · Menampilkan data tersimpan',
                                          style: AppTextStyles.labelSm.copyWith(
                                            color: AppColors.onSurfaceVariant,
                                          ),
                                        ),
                                      ),
                                      GestureDetector(
                                        onTap: () => _viewModel.loadProfile(
                                          idPenggunaOverride: _targetUserId,
                                          silent: true,
                                        ),
                                        child: Text(
                                          'Coba lagi',
                                          style: AppTextStyles.labelSm.copyWith(
                                            color: AppColors.primary,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          SliverPersistentHeader(
                            pinned: true,
                            delegate: _SliverTabBarDelegate(_tabController),
                          ),
                        ],
                        body: TabBarView(
                          controller: _tabController,
                          children: [
                            _buildTentangTab(),
                            _buildMinatTab(),
                            _buildKeahlianTab(),
                            _buildPengalamanTab(),
                          ],
                        ),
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

  Widget _buildVisitingBottomBar() {
    return Container(
      padding: EdgeInsets.fromLTRB(
        20,
        10,
        20,
        MediaQuery.of(context).padding.bottom + 16,
      ),
      decoration: BoxDecoration(
        color: AppColors.surfaceAlt.withValues(alpha: 0.96),
        border: const Border(
          top: BorderSide(color: AppColors.outlineVariant, width: 1),
        ),
      ),
      child: ClayButton(
        label: 'Ajak Bergabung ke Tim',
        icon: Icons.send_rounded,
        onPressed: () {
          showModalBottomSheet(
            context: context,
            isScrollControlled: true,
            backgroundColor: Colors.transparent,
            builder: (ctx) =>
                InviteMemberBottomSheet(member: widget.visitingMember!),
          );
        },
      ),
    );
  }

  Widget _buildErrorView() {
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
              Text('Gagal Memuat Profil', style: AppTextStyles.headlineMd),
              const SizedBox(height: 8),
              Text(
                _viewModel.errorMessage ?? 'Terjadi kesalahan.',
                style: AppTextStyles.bodyMd.copyWith(
                  color: AppColors.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              ClayButton(
                label: 'Coba Lagi',
                icon: Icons.refresh_rounded,
                onPressed: () =>
                    _viewModel.loadProfile(idPenggunaOverride: _targetUserId),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ─── TAB 1: DATA DIRI & AKADEMIK, MEDIA SOSIAL, TIM DIIKUTI ───────────────
  Widget _buildTentangTab() {
    final profile = _viewModel.profile!;
    final dataDiri = profile.dataDiri;
    final medsosList = profile.mediaSosial;
    final hasBio = dataDiri?.deskripsiSingkat != null &&
        dataDiri!.deskripsiSingkat.trim().isNotEmpty;
    final hasKontak =
        dataDiri?.kontak != null && dataDiri!.kontak.trim().isNotEmpty;
    final prodi = (dataDiri?.programStudi != null &&
            dataDiri!.programStudi.isNotEmpty)
        ? dataDiri.programStudi
        : 'Sistem Informasi';
    final fakultas =
        (dataDiri?.fakultas != null && dataDiri!.fakultas.isNotEmpty)
            ? dataDiri.fakultas
            : 'Teknologi Informasi';
    final ipk = dataDiri != null ? dataDiri.ipk.toStringAsFixed(2) : '0.00';

    return ListView(
      padding: EdgeInsets.fromLTRB(20, 8, 20, _bottomScrollPadding),
      children: [
        // Card 1 (FR-01): Data Diri & Akademik (Read-Only Showcase)
        _buildSectionCard(
          title: 'Data Diri & Akademik',
          icon: Icons.person_rounded,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Sub-bagian: Deskripsi Singkat (Bio)
              Text(
                'Tentang Saya',
                style: AppTextStyles.labelSm.copyWith(
                  color: AppColors.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                hasBio
                    ? dataDiri.deskripsiSingkat
                    : 'Belum ada deskripsi singkat. Atur biodata melalui menu Pengaturan Profil.',
                style: AppTextStyles.bodyMd.copyWith(
                  color: hasBio ? AppColors.onSurfaceVariant : AppColors.textMuted,
                  height: 1.55,
                ),
              ),
              const SizedBox(height: 14),
              Divider(
                height: 1,
                color: AppColors.outline.withValues(alpha: 0.45),
              ),
              const SizedBox(height: 14),

              // Sub-bagian: Informasi Akademik
              _buildAkademikRow(
                icon: Icons.menu_book_rounded,
                iconBg: AppColors.primaryContainer,
                iconColor: AppColors.primary,
                label: 'Program Studi',
                value: prodi,
              ),
              const SizedBox(height: 10),
              _buildAkademikRow(
                icon: Icons.account_balance_rounded,
                iconBg: AppColors.tertiaryContainer,
                iconColor: AppColors.onTertiaryContainer,
                label: 'Fakultas',
                value: fakultas,
              ),
              const SizedBox(height: 10),
              _buildAkademikRow(
                icon: Icons.grade_rounded,
                iconBg: AppColors.secondaryContainer,
                iconColor: AppColors.onSecondaryContainer,
                label: 'Indeks Prestasi Kumulatif',
                value: 'IPK: $ipk',
              ),
              const SizedBox(height: 10),

              // Sub-bagian: Kontak (WhatsApp / No. HP)
              GestureDetector(
                onTap: hasKontak ? () => _openWhatsApp(dataDiri.kontak) : null,
                child: ClayInsetBox(
                  borderRadius: 20,
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: const BoxDecoration(
                          color: AppColors.primaryContainer,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.chat_rounded,
                          size: 18,
                          color: AppColors.primary,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Kontak (WhatsApp)',
                              style: AppTextStyles.labelSm.copyWith(
                                color: AppColors.onSurfaceVariant,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            Text(
                              hasKontak ? dataDiri.kontak : 'Belum diisi',
                              style: AppTextStyles.labelLg.copyWith(
                                color: hasKontak
                                    ? AppColors.onSurface
                                    : AppColors.textMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (hasKontak)
                        const Icon(
                          Icons.open_in_new_rounded,
                          size: 16,
                          color: AppColors.primary,
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Card 2 (FR-03): Media Sosial & Portofolio (Read-Only Showcase)
        _buildSectionCard(
          title: 'Media Sosial & Portofolio',
          icon: Icons.alternate_email_rounded,
          child: medsosList.isEmpty
              ? _buildEmptyState(
                  _isVisiting
                      ? 'Belum ada tautan media sosial atau portofolio.'
                      : 'Belum ada tautan media sosial. Tambahkan melalui menu Pengaturan Profil.',
                )
              : Column(
                  children: medsosList.asMap().entries.map((entry) {
                    final isLast = entry.key == medsosList.length - 1;
                    final m = entry.value;
                    final lower = m.namaMediaSosial.toLowerCase();
                    final isGithub =
                        lower.contains('github') || lower.contains('gitlab');
                    final isLinkedin = lower.contains('linkedin');
                    final iconBg = isGithub
                        ? AppColors.tertiaryContainer
                        : (isLinkedin
                            ? AppColors.secondaryContainer
                            : AppColors.primaryContainer);
                    final iconFg = isGithub
                        ? AppColors.onTertiaryContainer
                        : (isLinkedin
                            ? AppColors.onSecondaryContainer
                            : AppColors.primary);
                    final iconData = isGithub
                        ? Icons.code_rounded
                        : (isLinkedin
                            ? Icons.work_rounded
                            : Icons.link_rounded);

                    return Padding(
                      padding: EdgeInsets.only(bottom: isLast ? 0 : 10),
                      child: GestureDetector(
                        onTap: () => _openUrl(m.linkMediaSosial),
                        child: ClayInsetBox(
                          borderRadius: 20,
                          padding: const EdgeInsets.all(12),
                          child: Row(
                            children: [
                              Container(
                                width: 36,
                                height: 36,
                                decoration: BoxDecoration(
                                  color: iconBg,
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(iconData, size: 18, color: iconFg),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      m.namaMediaSosial,
                                      style: AppTextStyles.labelSm.copyWith(
                                        color: AppColors.onSurfaceVariant,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    Text(
                                      m.linkMediaSosial,
                                      style: AppTextStyles.bodyMd,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              const Icon(
                                Icons.open_in_new_rounded,
                                size: 16,
                                color: AppColors.primary,
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
        ),
        const SizedBox(height: 16),

        // Card 3 (FR-07): Tim yang Diikuti (tampil di Profil Saya & Profil Calon Anggota)
        _buildTimDiikutiCard(profile.timDiikuti),
      ],
    );
  }

  Widget _buildAkademikRow({
    required IconData icon,
    required Color iconBg,
    required Color iconColor,
    required String label,
    required String value,
  }) {
    return ClayInsetBox(
      borderRadius: 20,
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(color: iconBg, shape: BoxShape.circle),
            child: Icon(icon, size: 18, color: iconColor),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: AppTextStyles.labelSm.copyWith(
                    color: AppColors.onSurfaceVariant,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  value,
                  style: AppTextStyles.labelLg.copyWith(
                    color: AppColors.onSurface,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ─── TAB 2: MINAT (Read-Only Showcase) ─────────────────────────────────────
  Widget _buildMinatTab() {
    final profile = _viewModel.profile!;
    final minatList = profile.minat;

    return ListView(
      padding: EdgeInsets.fromLTRB(20, 8, 20, _bottomScrollPadding),
      children: [
        _buildSectionCard(
          title: 'Minat',
          icon: Icons.grid_view_rounded,
          child: minatList.isEmpty
              ? _buildEmptyState(
                  _isVisiting
                      ? 'Belum ada minat bidang yang ditambahkan.'
                      : 'Belum ada minat bidang. Tambahkan melalui menu Pengaturan Profil.',
                )
              : Column(
                  children: List.generate(minatList.length, (i) {
                    final item = minatList[i];
                    return Padding(
                      padding: EdgeInsets.only(
                        bottom: i == minatList.length - 1 ? 0 : 12,
                      ),
                      child: ClayInsetBox(
                        borderRadius: 20,
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.minat,
                              style: AppTextStyles.titleMd,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              item.deskripsiMinat,
                              style: AppTextStyles.bodyMd.copyWith(
                                color: AppColors.onSurfaceVariant,
                                height: 1.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                ),
        ),
      ],
    );
  }

  // ─── TAB 3: KEAHLIAN (Read-Only Showcase) ──────────────────────────────────
  Widget _buildKeahlianTab() {
    final profile = _viewModel.profile!;
    final keahlianList = profile.keahlian;

    return ListView(
      padding: EdgeInsets.fromLTRB(20, 8, 20, _bottomScrollPadding),
      children: [
        _buildSectionCard(
          title: 'Keahlian',
          icon: Icons.auto_awesome_rounded,
          child: keahlianList.isEmpty
              ? _buildEmptyState(
                  _isVisiting
                      ? 'Belum ada keahlian yang ditambahkan.'
                      : 'Belum ada keahlian. Tambahkan melalui menu Pengaturan Profil.',
                )
              : Column(
                  children: List.generate(keahlianList.length, (i) {
                    final item = keahlianList[i];
                    return Padding(
                      padding: EdgeInsets.only(
                        bottom: i == keahlianList.length - 1 ? 0 : 12,
                      ),
                      child: ClayInsetBox(
                        borderRadius: 20,
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.keahlian,
                              style: AppTextStyles.titleMd,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              item.deskripsiKeahlian,
                              style: AppTextStyles.bodyMd.copyWith(
                                color: AppColors.onSurfaceVariant,
                                height: 1.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                ),
        ),
      ],
    );
  }

  // ─── TAB 4: PENGALAMAN (Read-Only Showcase) ────────────────────────────────
  Widget _buildPengalamanTab() {
    final profile = _viewModel.profile!;
    final pengalamanList = profile.pengalaman;

    return ListView(
      padding: EdgeInsets.fromLTRB(20, 8, 20, _bottomScrollPadding),
      children: [
        _buildSectionCard(
          title: 'Pengalaman',
          icon: Icons.workspace_premium_rounded,
          child: pengalamanList.isEmpty
              ? _buildEmptyState(
                  _isVisiting
                      ? 'Belum ada riwayat pengalaman.'
                      : 'Belum ada riwayat pengalaman. Tambahkan melalui menu Pengaturan Profil.',
                )
              : Column(
                  children: List.generate(pengalamanList.length, (i) {
                    final item = pengalamanList[i];
                    return Padding(
                      padding: EdgeInsets.only(
                        bottom: i == pengalamanList.length - 1 ? 0 : 12,
                      ),
                      child: ClayInsetBox(
                        borderRadius: 20,
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.namaKegiatan,
                              style: AppTextStyles.titleMd,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Peran: ${item.peran}',
                              style: AppTextStyles.labelSm.copyWith(
                                color: AppColors.primary,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                const Icon(
                                  Icons.calendar_today_rounded,
                                  size: 13,
                                  color: AppColors.onSurfaceVariant,
                                ),
                                const SizedBox(width: 5),
                                Text(
                                  'Tahun ${item.tahun}',
                                  style: AppTextStyles.labelSm.copyWith(
                                    color: AppColors.onSurfaceVariant,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                            if (item.deskripsiPengalaman.isNotEmpty) ...[
                              const SizedBox(height: 8),
                              Text(
                                item.deskripsiPengalaman,
                                style: AppTextStyles.bodyMd.copyWith(
                                  color: AppColors.onSurfaceVariant,
                                  height: 1.5,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    );
                  }),
                ),
        ),
      ],
    );
  }

  Widget _buildTimDiikutiCard(List<TimDiikutiModel> timList) {
    return _buildSectionCard(
      title: 'Tim yang Diikuti',
      icon: Icons.groups_rounded,
      child: timList.isEmpty
          ? _buildEmptyState(
              _isVisiting
                  ? 'Mahasiswa belum tergabung dalam tim manapun.'
                  : 'Anda belum membuat atau tergabung dalam tim manapun.',
            )
          : Column(
              children: timList.asMap().entries.map((entry) {
                final isLast = entry.key == timList.length - 1;
                final t = entry.value;
                final isKetua = t.posisi.toLowerCase().contains('ketua');
                final hasKegiatan = t.namaKegiatan.trim().isNotEmpty;

                return Padding(
                  padding: EdgeInsets.only(bottom: isLast ? 0 : 10),
                  child: ClayInsetBox(
                    borderRadius: 20,
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: isKetua
                                ? AppColors.secondaryContainer
                                : AppColors.primaryContainer,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            isKetua
                                ? Icons.workspace_premium_rounded
                                : Icons.group_work_rounded,
                            color: isKetua
                                ? AppColors.onSecondaryContainer
                                : AppColors.primary,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                t.namaTim,
                                style: AppTextStyles.titleMd,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              if (hasKegiatan) ...[
                                const SizedBox(height: 2),
                                Text(
                                  t.namaKegiatan,
                                  style: AppTextStyles.bodySm.copyWith(
                                    color: AppColors.onSurfaceVariant,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                              const SizedBox(height: 6),
                              Wrap(
                                spacing: 6,
                                runSpacing: 6,
                                children: [
                                  if (t.kategoriKegiatan.trim().isNotEmpty)
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 3,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.tertiaryContainer,
                                        borderRadius:
                                            BorderRadius.circular(999),
                                      ),
                                      child: Text(
                                        t.kategoriKegiatan,
                                        style: AppTextStyles.labelSm.copyWith(
                                          color:
                                              AppColors.onTertiaryContainer,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 3,
                                    ),
                                    decoration: BoxDecoration(
                                      color: isKetua
                                          ? AppColors.secondaryContainer
                                          : AppColors.primaryContainer,
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                    child: Text(
                                      t.posisi,
                                      style: AppTextStyles.labelSm.copyWith(
                                        color: isKetua
                                            ? AppColors.onSecondaryContainer
                                            : AppColors.primary,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
    );
  }

  // ─── DELETE CONFIRMATION ("MyTeam — Hapus Item Ini?") ─────────────────────
  Future<void> _confirmDelete({
    required String judul,
    required String itemTitle,
    required String pesan,
    required Future<bool> Function() onConfirm,
  }) async {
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
                'Hapus Item Ini?',
                style: AppTextStyles.headlineMd,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              RichText(
                textAlign: TextAlign.center,
                text: TextSpan(
                  style: AppTextStyles.bodyMd.copyWith(
                    color: AppColors.onSurfaceVariant,
                  ),
                  children: [
                    TextSpan(
                      text: itemTitle,
                      style: AppTextStyles.labelLg.copyWith(
                        color: AppColors.onSurface,
                      ),
                    ),
                    TextSpan(text: ' $pesan'),
                  ],
                ),
              ),
              const SizedBox(height: 22),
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
                      icon: Icons.delete_rounded,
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

    if (confirmed == true) {
      final success = await onConfirm();
      if (!mounted) return;
      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('$judul berhasil dihapus.'),
            backgroundColor: AppColors.primary,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  // ─── URL & WHATSAPP HELPERS ────────────────────────────────────────────────
  Future<void> _openUrl(String urlString) async {
    try {
      String formattedUrl = urlString.trim();
      if (!formattedUrl.startsWith('http://') &&
          !formattedUrl.startsWith('https://')) {
        formattedUrl = 'https://$formattedUrl';
      }
      final uri = Uri.parse(formattedUrl);
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (!launched && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Tidak dapat membuka tautan: $urlString'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal membuka tautan: $e'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  Future<void> _openWhatsApp(String? rawPhone) async {
    if (rawPhone == null || rawPhone.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Nomor kontak belum diisi.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    String phone = rawPhone.replaceAll(RegExp(r'[^0-9]'), '');
    if (phone.startsWith('0')) {
      phone = '62${phone.substring(1)}';
    } else if (phone.startsWith('8')) {
      phone = '62$phone';
    }
    await _openUrl('https://wa.me/$phone');
  }

  // ─── SETTINGS SHEET (PUSAT KELOLA PROFIL 1-TO-1 FR) ───────────────────────
  void _showSettingsSheet() {
    final profile = _viewModel.profile;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: AppColors.onSurface.withValues(alpha: 0.5),
      builder: (ctx) => ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(ctx).size.height * 0.85,
        ),
        child: ClayBottomSheetContainer(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Pengaturan Profil', style: AppTextStyles.headlineMd),
                  ClayIconButton(
                    icon: Icons.close_rounded,
                    size: 36,
                    iconSize: 18,
                    onPressed: () => Navigator.pop(ctx),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Flexible(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(left: 4, bottom: 8),
                        child: Text(
                          'Kelola Profil',
                          style: AppTextStyles.labelSm.copyWith(
                            color: AppColors.onSurfaceVariant,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      // FR-01
                      _buildSettingsTile(
                        icon: Icons.person_rounded,
                        iconColor: AppColors.primary,
                        iconBg: AppColors.primaryContainer,
                        title: 'Edit Data Diri & Akademik',
                        subtitle: 'Perbarui bio, prodi, fakultas, IPK, dan kontak',
                        onTap: () {
                          Navigator.pop(ctx);
                          EditDataDiriDialog.show(
                            context,
                            dataDiri: _viewModel.profile?.dataDiri,
                            onSave: _viewModel.updateDataDiri,
                          );
                        },
                      ),
                      // FR-02
                      _buildSettingsTile(
                        icon: Icons.photo_camera_rounded,
                        iconColor: AppColors.primary,
                        iconBg: AppColors.primaryContainer,
                        title: 'Ubah Foto Profil',
                        subtitle: 'Unggah & potong foto 1:1 atau pilih avatar',
                        onTap: () {
                          Navigator.pop(ctx);
                          _showGantiFotoDialog();
                        },
                      ),
                      // FR-03
                      _buildSettingsTile(
                        icon: Icons.alternate_email_rounded,
                        iconColor: AppColors.onTertiaryContainer,
                        iconBg: AppColors.tertiaryContainer,
                        title: 'Kelola Media Sosial & Portofolio',
                        subtitle: 'Tambah, ubah, atau hapus tautan profil',
                        onTap: () {
                          Navigator.pop(ctx);
                          _showManageMedsosSheet();
                        },
                      ),
                      // FR-04
                      _buildSettingsTile(
                        icon: Icons.grid_view_rounded,
                        iconColor: AppColors.primary,
                        iconBg: AppColors.primaryContainer,
                        title: 'Kelola Minat Bidang',
                        subtitle: 'Atur daftar minat lomba & kegiatan',
                        onTap: () {
                          Navigator.pop(ctx);
                          _showManageMinatSheet();
                        },
                      ),
                      // FR-05
                      _buildSettingsTile(
                        icon: Icons.auto_awesome_rounded,
                        iconColor: AppColors.onSecondaryContainer,
                        iconBg: AppColors.secondaryContainer,
                        title: 'Kelola Keahlian (Skill)',
                        subtitle: 'Atur daftar keahlian teknis & non-teknis',
                        onTap: () {
                          Navigator.pop(ctx);
                          _showManageKeahlianSheet();
                        },
                      ),
                      // FR-06
                      _buildSettingsTile(
                        icon: Icons.workspace_premium_rounded,
                        iconColor: AppColors.onTertiaryContainer,
                        iconBg: AppColors.tertiaryContainer,
                        title: 'Kelola Riwayat Pengalaman',
                        subtitle: 'Atur daftar pengalaman kegiatan & peran',
                        onTap: () {
                          Navigator.pop(ctx);
                          _showManagePengalamanSheet();
                        },
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Divider(
                          height: 1,
                          color: AppColors.outline.withValues(alpha: 0.45),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(left: 4, bottom: 8),
                        child: Text(
                          'Akun & Aplikasi',
                          style: AppTextStyles.labelSm.copyWith(
                            color: AppColors.onSurfaceVariant,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      _buildSettingsTile(
                        icon: Icons.info_outline_rounded,
                        iconColor: AppColors.onSecondaryContainer,
                        iconBg: AppColors.secondaryContainer,
                        title: 'Tentang Aplikasi MyTeam',
                        subtitle: 'MyTeam Mobile • Universitas Andalas',
                        onTap: () {
                          Navigator.pop(ctx);
                          _showTentangAplikasiDialog();
                        },
                      ),
                      _buildSettingsTile(
                        icon: Icons.logout_rounded,
                        iconColor: AppColors.onError,
                        iconBg: AppColors.statusDangerBg,
                        title: 'Keluar dari Akun',
                        subtitle: 'Akhiri sesi aplikasi pada perangkat ini',
                        isDestructive: true,
                        onTap: () {
                          Navigator.pop(ctx);
                          LogoutConfirmationSheet.show(
                            context,
                            nama: profile?.pengguna.namaPengguna,
                            nim: profile?.pengguna.nim,
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ─── REUSABLE & REACTIVE CRUD MANAGEMENT SHEETS (FR-03 s.d. FR-06) ────────
  void _showManageListSheet({
    required String title,
    required VoidCallback onAdd,
    required String emptyMessage,
    required List<Widget> Function() buildItems,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: AppColors.onSurface.withValues(alpha: 0.5),
      builder: (ctx) => ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(ctx).size.height * 0.85,
        ),
        child: ClayBottomSheetContainer(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
          child: ListenableBuilder(
            listenable: _viewModel,
            builder: (context, _) {
              final items = buildItems();
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          title,
                          style: AppTextStyles.headlineMd,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      _EditActionLink(
                        label: 'Tambah',
                        icon: Icons.add_rounded,
                        onTap: onAdd,
                      ),
                      const SizedBox(width: 8),
                      ClayIconButton(
                        icon: Icons.close_rounded,
                        size: 36,
                        iconSize: 18,
                        onPressed: () => Navigator.pop(ctx),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Flexible(
                    child: items.isEmpty
                        ? Padding(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            child: _buildEmptyState(emptyMessage),
                          )
                        : SingleChildScrollView(
                            child: Column(children: items),
                          ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  void _showManageMedsosSheet() {
    _showManageListSheet(
      title: 'Kelola Media Sosial',
      emptyMessage:
          'Belum ada tautan media sosial. Tekan Tambah untuk menambahkan LinkedIn, GitHub, atau portofolio.',
      onAdd: () => FormMedsosDialog.show(
        context,
        onSave: _viewModel.addMediaSosial,
      ),
      buildItems: () {
        final list = _viewModel.profile?.mediaSosial ?? const [];
        return list.asMap().entries.map((entry) {
          final isLast = entry.key == list.length - 1;
          final m = entry.value;
          return Padding(
            padding: EdgeInsets.only(bottom: isLast ? 0 : 10),
            child: ClayInsetBox(
              borderRadius: 20,
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(m.namaMediaSosial, style: AppTextStyles.titleMd),
                        const SizedBox(height: 2),
                        Text(
                          m.linkMediaSosial,
                          style: AppTextStyles.bodySm.copyWith(
                            color: AppColors.onSurfaceVariant,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  ClayIconButton(
                    icon: Icons.edit_rounded,
                    iconColor: AppColors.primary,
                    size: 34,
                    iconSize: 16,
                    onPressed: () => FormMedsosDialog.show(
                      context,
                      item: m,
                      onSave: (nama, link) => _viewModel.updateMediaSosial(
                        m.idMediaSosial,
                        nama,
                        link,
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  ClayIconButton(
                    icon: Icons.delete_outline_rounded,
                    iconColor: AppColors.onError,
                    size: 34,
                    iconSize: 16,
                    onPressed: () => _confirmDelete(
                      judul: 'Tautan',
                      itemTitle: m.namaMediaSosial,
                      pesan:
                          'akan dihapus permanen dari daftar media sosial profil Anda.',
                      onConfirm: () =>
                          _viewModel.deleteMediaSosial(m.idMediaSosial),
                    ),
                  ),
                ],
              ),
            ),
          );
        }).toList();
      },
    );
  }

  void _showManageMinatSheet() {
    _showManageListSheet(
      title: 'Kelola Minat Bidang',
      emptyMessage:
          'Belum ada minat bidang. Tekan Tambah untuk menambahkan minat kegiatan atau lomba Anda.',
      onAdd: () => FormMinatDialog.show(
        context,
        onSave: _viewModel.addMinat,
      ),
      buildItems: () {
        final list = _viewModel.profile?.minat ?? const [];
        return list.asMap().entries.map((entry) {
          final isLast = entry.key == list.length - 1;
          final item = entry.value;
          return Padding(
            padding: EdgeInsets.only(bottom: isLast ? 0 : 10),
            child: ClayInsetBox(
              borderRadius: 20,
              padding: const EdgeInsets.all(14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(item.minat, style: AppTextStyles.titleMd),
                        const SizedBox(height: 4),
                        Text(
                          item.deskripsiMinat,
                          style: AppTextStyles.bodySm.copyWith(
                            color: AppColors.onSurfaceVariant,
                            height: 1.45,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  ClayIconButton(
                    icon: Icons.edit_rounded,
                    iconColor: AppColors.primary,
                    size: 34,
                    iconSize: 16,
                    onPressed: () => FormMinatDialog.show(
                      context,
                      item: item,
                      onSave: (minat, desc) =>
                          _viewModel.updateMinat(item.idMinat, minat, desc),
                    ),
                  ),
                  const SizedBox(width: 6),
                  ClayIconButton(
                    icon: Icons.delete_outline_rounded,
                    iconColor: AppColors.onError,
                    size: 34,
                    iconSize: 16,
                    onPressed: () => _confirmDelete(
                      judul: 'Minat',
                      itemTitle: item.minat,
                      pesan:
                          'akan dihapus permanen dari daftar minat profil Anda.',
                      onConfirm: () => _viewModel.deleteMinat(item.idMinat),
                    ),
                  ),
                ],
              ),
            ),
          );
        }).toList();
      },
    );
  }

  void _showManageKeahlianSheet() {
    _showManageListSheet(
      title: 'Kelola Keahlian',
      emptyMessage:
          'Belum ada keahlian. Tekan Tambah untuk menambahkan keahlian teknis atau non-teknis Anda.',
      onAdd: () => FormKeahlianDialog.show(
        context,
        onSave: _viewModel.addKeahlian,
      ),
      buildItems: () {
        final list = _viewModel.profile?.keahlian ?? const [];
        return list.asMap().entries.map((entry) {
          final isLast = entry.key == list.length - 1;
          final item = entry.value;
          return Padding(
            padding: EdgeInsets.only(bottom: isLast ? 0 : 10),
            child: ClayInsetBox(
              borderRadius: 20,
              padding: const EdgeInsets.all(14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(item.keahlian, style: AppTextStyles.titleMd),
                        const SizedBox(height: 4),
                        Text(
                          item.deskripsiKeahlian,
                          style: AppTextStyles.bodySm.copyWith(
                            color: AppColors.onSurfaceVariant,
                            height: 1.45,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  ClayIconButton(
                    icon: Icons.edit_rounded,
                    iconColor: AppColors.primary,
                    size: 34,
                    iconSize: 16,
                    onPressed: () => FormKeahlianDialog.show(
                      context,
                      item: item,
                      onSave: (k, desc) =>
                          _viewModel.updateKeahlian(item.idKeahlian, k, desc),
                    ),
                  ),
                  const SizedBox(width: 6),
                  ClayIconButton(
                    icon: Icons.delete_outline_rounded,
                    iconColor: AppColors.onError,
                    size: 34,
                    iconSize: 16,
                    onPressed: () => _confirmDelete(
                      judul: 'Keahlian',
                      itemTitle: item.keahlian,
                      pesan:
                          'akan dihapus permanen dari daftar keahlian profil Anda.',
                      onConfirm: () =>
                          _viewModel.deleteKeahlian(item.idKeahlian),
                    ),
                  ),
                ],
              ),
            ),
          );
        }).toList();
      },
    );
  }

  void _showManagePengalamanSheet() {
    _showManageListSheet(
      title: 'Kelola Pengalaman',
      emptyMessage:
          'Belum ada riwayat pengalaman. Tekan Tambah untuk menambahkan pengalaman kegiatan Anda.',
      onAdd: () => FormPengalamanDialog.show(
        context,
        onSave: ({
          required namaKegiatan,
          required peran,
          required tahun,
          required deskripsi,
        }) =>
            _viewModel.addPengalaman(namaKegiatan, peran, tahun, deskripsi),
      ),
      buildItems: () {
        final list = _viewModel.profile?.pengalaman ?? const [];
        return list.asMap().entries.map((entry) {
          final isLast = entry.key == list.length - 1;
          final item = entry.value;
          return Padding(
            padding: EdgeInsets.only(bottom: isLast ? 0 : 10),
            child: ClayInsetBox(
              borderRadius: 20,
              padding: const EdgeInsets.all(14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(item.namaKegiatan, style: AppTextStyles.titleMd),
                        const SizedBox(height: 2),
                        Text(
                          '${item.peran} · Tahun ${item.tahun}',
                          style: AppTextStyles.labelSm.copyWith(
                            color: AppColors.primary,
                          ),
                        ),
                        if (item.deskripsiPengalaman.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Text(
                            item.deskripsiPengalaman,
                            style: AppTextStyles.bodySm.copyWith(
                              color: AppColors.onSurfaceVariant,
                              height: 1.45,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  ClayIconButton(
                    icon: Icons.edit_rounded,
                    iconColor: AppColors.primary,
                    size: 34,
                    iconSize: 16,
                    onPressed: () => FormPengalamanDialog.show(
                      context,
                      item: item,
                      onSave: ({
                        required namaKegiatan,
                        required peran,
                        required tahun,
                        required deskripsi,
                      }) =>
                          _viewModel.updatePengalaman(
                        item.idPengalaman,
                        namaKegiatan,
                        peran,
                        tahun,
                        deskripsi,
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  ClayIconButton(
                    icon: Icons.delete_outline_rounded,
                    iconColor: AppColors.onError,
                    size: 34,
                    iconSize: 16,
                    onPressed: () => _confirmDelete(
                      judul: 'Pengalaman',
                      itemTitle: item.namaKegiatan,
                      pesan:
                          'akan dihapus permanen dari daftar pengalaman profil Anda.',
                      onConfirm: () =>
                          _viewModel.deletePengalaman(item.idPengalaman),
                    ),
                  ),
                ],
              ),
            ),
          );
        }).toList();
      },
    );
  }

  Widget _buildSettingsTile({
    required IconData icon,
    required Color iconColor,
    required Color iconBg,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    bool isDestructive = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: ClayInsetBox(
        borderRadius: 20,
        padding: EdgeInsets.zero,
        child: ListTile(
          onTap: onTap,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          leading: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(color: iconBg, shape: BoxShape.circle),
            child: Icon(icon, color: iconColor, size: 20),
          ),
          title: Text(
            title,
            style: AppTextStyles.labelLg.copyWith(
              color: isDestructive ? AppColors.onError : AppColors.onSurface,
            ),
          ),
          subtitle: Text(
            subtitle,
            style: AppTextStyles.bodySm.copyWith(
              color: AppColors.onSurfaceVariant,
            ),
          ),
          trailing: Icon(
            Icons.chevron_right_rounded,
            color: isDestructive ? AppColors.onError : AppColors.primary,
          ),
        ),
      ),
    );
  }

  void _showTentangAplikasiDialog() {
    showDialog(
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
              const Clay3DBadgeIcon(icon: Icons.school_rounded),
              const SizedBox(height: 16),
              Text('MyTeam Mobile', style: AppTextStyles.headlineMd),
              const SizedBox(height: 6),
              Text(
                'Aplikasi kolaborasi dan pencarian talenta mahasiswa untuk pembentukan tim kompetisi, riset, dan proyek di Universitas Andalas.',
                style: AppTextStyles.bodyMd.copyWith(
                  color: AppColors.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              ClayButton(
                label: 'Tutup',
                onPressed: () => Navigator.pop(ctx),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ─── GANTI FOTO DIALOG ─────────────────────────────────────────────────────
  void _showGantiFotoDialog() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: AppColors.onSurface.withValues(alpha: 0.5),
      builder: (ctx) => ClayBottomSheetContainer(
        padding: EdgeInsets.fromLTRB(
          20,
          12,
          20,
          MediaQuery.of(ctx).padding.bottom + 20,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Ubah Foto Profil', style: AppTextStyles.headlineMd),
                ClayIconButton(
                  icon: Icons.close_rounded,
                  size: 36,
                  iconSize: 18,
                  onPressed: () => Navigator.pop(ctx),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: _buildPhotoActionTile(
                    icon: Icons.photo_library_outlined,
                    label: 'Buka Galeri',
                    subtitle: 'JPG / PNG / WebP',
                    onTap: () =>
                        _pickAndUploadPhoto(ctx, ImageSource.gallery),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildPhotoActionTile(
                    icon: Icons.camera_alt_outlined,
                    label: 'Ambil Foto',
                    subtitle: 'Kamera langsung',
                    onTap: () => _pickAndUploadPhoto(ctx, ImageSource.camera),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text('Atau Pilih Avatar', style: AppTextStyles.labelMd),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: _buildPresetAvatarTile(
                    ctx,
                    assetPath: 'assets/images/avatar_male.jpg',
                    nama: 'Mahasiswa',
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildPresetAvatarTile(
                    ctx,
                    assetPath: 'assets/images/avatar_female.jpg',
                    nama: 'Mahasiswi',
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPhotoActionTile({
    required IconData icon,
    required String label,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: ClayInsetBox(
        borderRadius: 20,
        padding: const EdgeInsets.all(14),
        child: Column(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: const BoxDecoration(
                color: AppColors.primaryContainer,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: AppColors.primary, size: 20),
            ),
            const SizedBox(height: 8),
            Text(label, style: AppTextStyles.labelMd),
            Text(
              subtitle,
              style: AppTextStyles.labelSm.copyWith(
                color: AppColors.onSurfaceVariant,
                fontWeight: FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPresetAvatarTile(
    BuildContext modalCtx, {
    required String assetPath,
    required String nama,
  }) {
    return GestureDetector(
      onTap: () async {
        Navigator.pop(modalCtx);
        final ok = await _viewModel.updateFotoProfil(assetPath);
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              ok
                  ? 'Avatar profil berhasil diperbarui!'
                  : (_viewModel.errorMessage ?? 'Gagal memperbarui avatar.'),
            ),
            backgroundColor: ok ? AppColors.primary : AppColors.statusDangerText,
            behavior: SnackBarBehavior.floating,
          ),
        );
      },
      child: ClayInsetBox(
        borderRadius: 20,
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            ClipOval(
              child: Image.asset(
                assetPath,
                width: 48,
                height: 48,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => const CircleAvatar(
                  radius: 24,
                  child: Icon(Icons.person_rounded),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(nama, style: AppTextStyles.labelMd),
          ],
        ),
      ),
    );
  }

  Future<void> _pickAndUploadPhoto(
    BuildContext modalCtx,
    ImageSource source,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    final nav = Navigator.of(modalCtx);
    try {
      nav.pop();
      final pickedFile = await MediaPermissionHelper.pickSingleImage(
        context,
        source,
      );

      if (pickedFile == null || !mounted) return;

      // Buka layar atur/potong foto profil (gaya WhatsApp/Instagram) sebelum upload
      final croppedFile = await Navigator.of(context).push<PlatformUploadFile>(
        MaterialPageRoute(
          builder: (_) => ProfilePhotoCropScreen(sourceFile: pickedFile),
        ),
      );

      if (croppedFile == null || !mounted) return;

      messenger.showSnackBar(
        const SnackBar(
          content: Text('Mengunggah foto profil...'),
          duration: Duration(seconds: 2),
          behavior: SnackBarBehavior.floating,
        ),
      );

      final success = await _viewModel.uploadFotoProfilFile(croppedFile);
      if (!mounted) return;
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            success
                ? 'Foto profil berhasil diperbarui!'
                : (_viewModel.errorMessage ?? 'Gagal mengunggah foto profil.'),
          ),
          backgroundColor:
              success ? AppColors.primary : AppColors.statusDangerText,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      messenger.showSnackBar(
        SnackBar(
          content: Text('Akses berkas ditolak atau terjadi kendala: $e'),
          backgroundColor: AppColors.statusDangerText,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  // ─── SHARED CARD & EMPTY STATE BUILDERS ────────────────────────────────────
  Widget _buildSectionCard({
    required String title,
    required IconData icon,
    Widget? action,
    required Widget child,
  }) {
    return ClayCard(
      padding: const EdgeInsets.all(16),
      borderRadius: 28,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 20, color: AppColors.primary),
              const SizedBox(width: 8),
              Expanded(child: Text(title, style: AppTextStyles.titleMd)),
              ?action,
            ],
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }

  Widget _buildEmptyState(String msg) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Center(
        child: Text(
          msg,
          style: AppTextStyles.bodyMd.copyWith(color: AppColors.onSurfaceVariant),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}

class _EditActionLink extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback onTap;

  const _EditActionLink({
    required this.label,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 17, color: AppColors.primary),
          const SizedBox(width: 4),
          Text(
            label,
            style: AppTextStyles.labelMd.copyWith(color: AppColors.primary),
          ),
        ],
      ),
    );
  }
}

class _SliverTabBarDelegate extends SliverPersistentHeaderDelegate {
  final TabController controller;

  _SliverTabBarDelegate(this.controller);

  @override
  double get minExtent => 66;
  @override
  double get maxExtent => 66;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 2, 20, 10),
      color: AppColors.surface.withValues(alpha: 0.92),
      child: ClayInsetBox(
        borderRadius: 9999,
        padding: const EdgeInsets.all(6),
        child: Row(
          children: [
            _buildTabItem(0, Icons.person_rounded, 'Tentang'),
            _buildTabItem(1, Icons.grid_view_rounded, 'Minat'),
            _buildTabItem(2, Icons.auto_awesome_rounded, 'Keahlian'),
            _buildTabItem(3, Icons.workspace_premium_rounded, 'Pengalaman'),
          ],
        ),
      ),
    );
  }

  Widget _buildTabItem(int index, IconData icon, String label) {
    final isSelected = controller.index == index;
    return Expanded(
      flex: isSelected ? 4 : 2,
      child: GestureDetector(
        onTap: () => controller.animateTo(index),
        behavior: HitTestBehavior.opaque,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeInOutCubic,
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(9999),
            gradient: isSelected
                ? const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Colors.white, AppColors.surfaceCard],
                  )
                : null,
            border: isSelected
                ? Border.all(
                    color: Colors.white.withValues(alpha: 0.9),
                    width: 1.5,
                  )
                : null,
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.12),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ]
                : null,
          ),
          child: Center(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  icon,
                  size: 18,
                  color: isSelected
                      ? AppColors.primary
                      : AppColors.onSurfaceVariant,
                ),
                if (isSelected) ...[
                  const SizedBox(width: 5),
                  Flexible(
                    child: Text(
                      label,
                      style: AppTextStyles.labelMd.copyWith(
                        color: AppColors.primary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  bool shouldRebuild(_SliverTabBarDelegate oldDelegate) => true;
}
