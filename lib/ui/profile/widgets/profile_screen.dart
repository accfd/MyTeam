import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/clay_widgets.dart';
import '../../core/widgets/main_header_app_bar.dart';
import '../../auth/widgets/logout_confirmation_sheet.dart';
import '../../../data/model/data_diri_model.dart';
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
import '../../team_feed/widgets/my_applications_screen.dart';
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
                      ),
                      color: AppColors.primary,
                      child: NestedScrollView(
                        headerSliverBuilder: (context, _) => [
                          SliverToBoxAdapter(
                            child: ProfileHeaderCard(
                              user: profile.pengguna,
                              onGantiFoto:
                                  !_isVisiting ? _showGantiFotoDialog : null,
                              onSettings:
                                  !_isVisiting ? _showSettingsSheet : null,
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

  // ─── TAB 1: TENTANG & KONTAK & TAUTAN ──────────────────────────────────────
  Widget _buildTentangTab() {
    final profile = _viewModel.profile!;
    final dataDiri = profile.dataDiri;
    final medsosList = profile.mediaSosial;
    final hasBio = dataDiri?.deskripsiSingkat != null &&
        dataDiri!.deskripsiSingkat.trim().isNotEmpty;

    return ListView(
      padding: EdgeInsets.fromLTRB(20, 8, 20, _bottomScrollPadding),
      children: [
        // Card: Tentang Saya
        _buildSectionCard(
          title: 'Tentang Saya',
          icon: Icons.person_rounded,
          action: !_isVisiting
              ? _EditActionLink(
                  label: 'Edit',
                  icon: Icons.edit_rounded,
                  onTap: () => EditDataDiriDialog.show(
                    context,
                    dataDiri: dataDiri,
                    onSave: _viewModel.updateDataDiri,
                  ),
                )
              : null,
          child: Text(
            hasBio
                ? dataDiri.deskripsiSingkat
                : 'Belum ada deskripsi singkat. Tambahkan bio agar calon rekan tim dapat mengenal Anda lebih dekat.',
            style: AppTextStyles.bodyMd.copyWith(
              color: hasBio ? AppColors.onSurfaceVariant : AppColors.textMuted,
              height: 1.55,
            ),
          ),
        ),
        const SizedBox(height: 16),

        // Card: Akademik
        _buildAkademikCard(dataDiri),
        const SizedBox(height: 16),

        // Card: Kontak & Tautan
        _buildSectionCard(
          title: 'Kontak & Tautan',
          icon: Icons.alternate_email_rounded,
          action: !_isVisiting
              ? _EditActionLink(
                  label: 'Tambah',
                  icon: Icons.add_rounded,
                  onTap: () => FormMedsosDialog.show(
                    context,
                    onSave: _viewModel.addMediaSosial,
                  ),
                )
              : null,
          child: Column(
            children: [
              // WhatsApp inset row
              GestureDetector(
                onTap: (dataDiri?.kontak != null &&
                        dataDiri!.kontak.trim().isNotEmpty)
                    ? () => _openWhatsApp(dataDiri.kontak)
                    : (!_isVisiting
                        ? () => EditDataDiriDialog.show(
                              context,
                              dataDiri: dataDiri,
                              onSave: _viewModel.updateDataDiri,
                            )
                        : null),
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
                              'WhatsApp',
                              style: AppTextStyles.labelSm.copyWith(
                                color: AppColors.onSurfaceVariant,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            Text(
                              (dataDiri?.kontak != null &&
                                      dataDiri!.kontak.trim().isNotEmpty)
                                  ? dataDiri.kontak
                                  : 'Belum diisi',
                              style: AppTextStyles.bodyMd,
                            ),
                          ],
                        ),
                      ),
                      if (!_isVisiting)
                        GestureDetector(
                          onTap: () => EditDataDiriDialog.show(
                            context,
                            dataDiri: dataDiri,
                            onSave: _viewModel.updateDataDiri,
                          ),
                          child: const Icon(
                            Icons.edit_outlined,
                            size: 18,
                            color: AppColors.primary,
                          ),
                        )
                      else if (dataDiri?.kontak != null &&
                          dataDiri!.kontak.trim().isNotEmpty)
                        const Icon(
                          Icons.open_in_new_rounded,
                          size: 16,
                          color: AppColors.primary,
                        ),
                    ],
                  ),
                ),
              ),

              if (medsosList.isNotEmpty) ...[
                const SizedBox(height: 10),
                ...medsosList.map((m) {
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
                      : (isLinkedin ? Icons.work_rounded : Icons.link_rounded);

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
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
                            if (!_isVisiting) ...[
                              const SizedBox(width: 6),
                              ClayIconButton(
                                icon: Icons.edit_rounded,
                                iconColor: AppColors.primary,
                                size: 32,
                                iconSize: 15,
                                onPressed: () => FormMedsosDialog.show(
                                  context,
                                  item: m,
                                  onSave: (nama, link) =>
                                      _viewModel.updateMediaSosial(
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
                                size: 32,
                                iconSize: 15,
                                onPressed: () => _confirmDelete(
                                  judul: 'Tautan',
                                  itemTitle: m.namaMediaSosial,
                                  pesan:
                                      'akan dihapus permanen dari daftar kontak profil Anda.',
                                  onConfirm: () => _viewModel.deleteMediaSosial(
                                    m.idMediaSosial,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  );
                }),
              ],
            ],
          ),
        ),

        if (_isVisiting) ...[
          const SizedBox(height: 16),
          _buildTimDiikutiCard(profile.timDiikuti),
        ],

        if (!_isVisiting) ...[
          const SizedBox(height: 18),
          GestureDetector(
            onTap: () => LogoutConfirmationSheet.show(
              context,
              nama: profile.pengguna.namaPengguna,
              nim: profile.pengguna.nim,
            ),
            child: Container(
              width: double.infinity,
              height: 52,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(9999),
                border: Border.all(color: AppColors.error, width: 2),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.08),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.logout_rounded,
                    color: AppColors.onError,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Keluar',
                    style: AppTextStyles.labelLg.copyWith(
                      color: AppColors.onError,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildAkademikCard(DataDiriModel? dataDiri) {
    final prodi = (dataDiri?.programStudi != null &&
            dataDiri!.programStudi.isNotEmpty)
        ? dataDiri.programStudi
        : 'Sistem Informasi';
    final fakultas =
        (dataDiri?.fakultas != null && dataDiri!.fakultas.isNotEmpty)
            ? dataDiri.fakultas
            : 'Teknologi Informasi';
    final ipk = dataDiri != null ? dataDiri.ipk.toStringAsFixed(2) : '0.00';

    return _buildSectionCard(
      title: 'Akademik',
      icon: Icons.school_rounded,
      action: !_isVisiting
          ? _EditActionLink(
              label: 'Edit',
              icon: Icons.edit_rounded,
              onTap: () => EditDataDiriDialog.show(
                context,
                dataDiri: dataDiri,
                onSave: _viewModel.updateDataDiri,
              ),
            )
          : null,
      child: Column(
        children: [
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
        ],
      ),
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

  // ─── TAB 2: MINAT ──────────────────────────────────────────────────────────
  Widget _buildMinatTab() {
    final profile = _viewModel.profile!;
    final minatList = profile.minat;
    final isOwner = !_isVisiting;

    return ListView(
      padding: EdgeInsets.fromLTRB(20, 8, 20, _bottomScrollPadding),
      children: [
        _buildSectionCard(
          title: 'Minat',
          icon: Icons.grid_view_rounded,
          action: isOwner
              ? _EditActionLink(
                  label: 'Tambah',
                  icon: Icons.add_rounded,
                  onTap: () => FormMinatDialog.show(
                    context,
                    onSave: _viewModel.addMinat,
                  ),
                )
              : null,
          child: minatList.isEmpty
              ? _buildEmptyState('Belum ada minat bidang yang ditambahkan.')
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
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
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
                            if (isOwner) ...[
                              const SizedBox(width: 8),
                              ClayIconButton(
                                icon: Icons.edit_rounded,
                                iconColor: AppColors.primary,
                                size: 36,
                                iconSize: 17,
                                onPressed: () => FormMinatDialog.show(
                                  context,
                                  item: item,
                                  onSave: (minat, desc) => _viewModel
                                      .updateMinat(item.idMinat, minat, desc),
                                ),
                              ),
                              const SizedBox(width: 6),
                              ClayIconButton(
                                icon: Icons.delete_outline_rounded,
                                iconColor: AppColors.onError,
                                size: 36,
                                iconSize: 17,
                                onPressed: () => _confirmDelete(
                                  judul: 'Minat',
                                  itemTitle: item.minat,
                                  pesan:
                                      'akan dihapus permanen dari daftar minat profil Anda.',
                                  onConfirm: () =>
                                      _viewModel.deleteMinat(item.idMinat),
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

  // ─── TAB 3: KEAHLIAN ───────────────────────────────────────────────────────
  Widget _buildKeahlianTab() {
    final profile = _viewModel.profile!;
    final keahlianList = profile.keahlian;
    final isOwner = !_isVisiting;

    return ListView(
      padding: EdgeInsets.fromLTRB(20, 8, 20, _bottomScrollPadding),
      children: [
        _buildSectionCard(
          title: 'Keahlian',
          icon: Icons.auto_awesome_rounded,
          action: isOwner
              ? _EditActionLink(
                  label: 'Tambah',
                  icon: Icons.add_rounded,
                  onTap: () => FormKeahlianDialog.show(
                    context,
                    onSave: _viewModel.addKeahlian,
                  ),
                )
              : null,
          child: keahlianList.isEmpty
              ? _buildEmptyState('Belum ada keahlian yang ditambahkan.')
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
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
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
                            if (isOwner) ...[
                              const SizedBox(width: 8),
                              ClayIconButton(
                                icon: Icons.edit_rounded,
                                iconColor: AppColors.primary,
                                size: 36,
                                iconSize: 17,
                                onPressed: () => FormKeahlianDialog.show(
                                  context,
                                  item: item,
                                  onSave: (k, desc) => _viewModel
                                      .updateKeahlian(item.idKeahlian, k, desc),
                                ),
                              ),
                              const SizedBox(width: 6),
                              ClayIconButton(
                                icon: Icons.delete_outline_rounded,
                                iconColor: AppColors.onError,
                                size: 36,
                                iconSize: 17,
                                onPressed: () => _confirmDelete(
                                  judul: 'Keahlian',
                                  itemTitle: item.keahlian,
                                  pesan:
                                      'akan dihapus permanen dari daftar keahlian profil Anda.',
                                  onConfirm: () => _viewModel
                                      .deleteKeahlian(item.idKeahlian),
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

  // ─── TAB 4: PENGALAMAN ─────────────────────────────────────────────────────
  Widget _buildPengalamanTab() {
    final profile = _viewModel.profile!;
    final pengalamanList = profile.pengalaman;
    final isOwner = !_isVisiting;

    return ListView(
      padding: EdgeInsets.fromLTRB(20, 8, 20, _bottomScrollPadding),
      children: [
        _buildSectionCard(
          title: 'Pengalaman',
          icon: Icons.workspace_premium_rounded,
          action: isOwner
              ? _EditActionLink(
                  label: 'Tambah',
                  icon: Icons.add_rounded,
                  onTap: () => FormPengalamanDialog.show(
                    context,
                    onSave: ({
                      required namaKegiatan,
                      required peran,
                      required tahun,
                      required deskripsi,
                    }) =>
                        _viewModel.addPengalaman(
                          namaKegiatan,
                          peran,
                          tahun,
                          deskripsi,
                        ),
                  ),
                )
              : null,
          child: pengalamanList.isEmpty
              ? _buildEmptyState('Belum ada riwayat pengalaman.')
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
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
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
                                            style: AppTextStyles.labelSm
                                                .copyWith(
                                                  color:
                                                      AppColors.onSurfaceVariant,
                                                  fontWeight: FontWeight.w500,
                                                ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                                if (isOwner) ...[
                                  const SizedBox(width: 8),
                                  ClayIconButton(
                                    icon: Icons.edit_rounded,
                                    iconColor: AppColors.primary,
                                    size: 36,
                                    iconSize: 17,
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
                                    size: 36,
                                    iconSize: 17,
                                    onPressed: () => _confirmDelete(
                                      judul: 'Pengalaman',
                                      itemTitle: item.namaKegiatan,
                                      pesan:
                                          'akan dihapus permanen dari daftar pengalaman profil Anda.',
                                      onConfirm: () =>
                                          _viewModel.deletePengalaman(
                                            item.idPengalaman,
                                          ),
                                    ),
                                  ),
                                ],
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
          ? _buildEmptyState('Mahasiswa belum tergabung dalam tim manapun.')
          : Column(
              children: timList.map((t) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: ClayInsetBox(
                    borderRadius: 20,
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: const BoxDecoration(
                            color: AppColors.primaryContainer,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.group_work_rounded,
                            color: AppColors.primary,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(t.namaTim, style: AppTextStyles.titleMd),
                              Text(
                                '${t.kategoriKegiatan} · ${t.posisi}',
                                style: AppTextStyles.bodySm.copyWith(
                                  color: AppColors.onSurfaceVariant,
                                ),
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

  // ─── SETTINGS SHEET ────────────────────────────────────────────────────────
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
                    children: [
                      _buildSettingsTile(
                        icon: Icons.photo_camera_rounded,
                        iconColor: AppColors.primary,
                        iconBg: AppColors.primaryContainer,
                        title: 'Perbarui Foto Profil',
                        subtitle: 'Ganti avatar atau unggah foto baru',
                        onTap: () {
                          Navigator.pop(ctx);
                          _showGantiFotoDialog();
                        },
                      ),
                      _buildSettingsTile(
                        icon: Icons.person_rounded,
                        iconColor: AppColors.primary,
                        iconBg: AppColors.primaryContainer,
                        title: 'Edit Biodata & Akademik',
                        subtitle: 'Perbarui bio, prodi, IPK, dan WhatsApp',
                        onTap: () {
                          Navigator.pop(ctx);
                          EditDataDiriDialog.show(
                            context,
                            dataDiri: profile?.dataDiri,
                            onSave: _viewModel.updateDataDiri,
                          );
                        },
                      ),
                      _buildSettingsTile(
                        icon: Icons.assignment_rounded,
                        iconColor: AppColors.onTertiaryContainer,
                        iconBg: AppColors.tertiaryContainer,
                        title: 'Status Pengajuan Saya',
                        subtitle: 'Pantau respon pengajuan bergabung tim',
                        onTap: () {
                          Navigator.pop(ctx);
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const MyApplicationsScreen(),
                            ),
                          );
                        },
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
