import 'dart:ui' as ui;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/clay_widgets.dart';
import '../../../data/model/platform_upload_file.dart';
import '../../../data/model/team_model.dart';
import '../../../data/services/team_draft_service.dart';
import '../../../utils/validators.dart';
import '../utils/media_permission_helper.dart';
import '../view_models/team_management_viewmodel.dart';
import 'kebutuhan_tim_tile.dart';
import 'team_drafts_modal.dart';

class TeamManagementCreateScreen extends StatefulWidget {
  final TeamManagementViewModel viewModel;
  final TeamDraftModel? initialDraft;

  const TeamManagementCreateScreen({
    super.key,
    required this.viewModel,
    this.initialDraft,
  });

  @override
  State<TeamManagementCreateScreen> createState() =>
      _TeamManagementCreateScreenState();
}

class _TeamManagementCreateScreenState
    extends State<TeamManagementCreateScreen> {
  final _formKey1 = GlobalKey<FormState>();

  int _currentStep = 0;

  final _namaTimCtrl = TextEditingController();
  final _namaKegiatanCtrl = TextEditingController();
  final _deskripsiCtrl = TextEditingController();
  String _selectedKategori = 'Lomba';

  List<KebutuhanTimModel> _kebutuhan = [
    const KebutuhanTimModel(posisiDibutuhkan: '', keahlianDibutuhkan: ''),
  ];

  String? _activeDraftId;
  int _totalDraftsCount = 0;
  bool _isDraftBannerDismissed = false;

  final List<PlatformUploadFile> _dokumenFiles = [];

  static const _kategoriOptions = [
    'Lomba',
    'Penelitian',
    'Proyek',
    'Lainnya',
  ];

  @override
  void initState() {
    super.initState();
    if (widget.initialDraft != null) {
      _applyDraft(widget.initialDraft!, showFeedback: false);
    }
    _checkExistingDrafts();
  }

  Future<void> _checkExistingDrafts() async {
    final drafts = await TeamDraftService.getAllDrafts();
    if (mounted) {
      setState(() {
        _totalDraftsCount = drafts.length;
      });
    }
  }

  Future<void> _saveDraft({bool asNew = false}) async {
    final kebutuhanToSave = _kebutuhan
        .where((k) =>
            k.posisiDibutuhkan.trim().isNotEmpty ||
            k.keahlianDibutuhkan.trim().isNotEmpty)
        .toList();

    final targetId = (asNew || _activeDraftId == null)
        ? 'draft_${DateTime.now().millisecondsSinceEpoch}'
        : _activeDraftId!;

    final draft = TeamDraftModel(
      idDraft: targetId,
      namaTim: _namaTimCtrl.text.trim(),
      namaKegiatan: _namaKegiatanCtrl.text.trim(),
      kategoriKegiatan: _selectedKategori,
      deskripsi: _deskripsiCtrl.text.trim(),
      kebutuhan: kebutuhanToSave.isNotEmpty ? kebutuhanToSave : _kebutuhan,
      savedAt: DateTime.now(),
    );

    await TeamDraftService.saveDraft(draft);
    if (mounted) {
      setState(() {
        _activeDraftId = draft.idDraft;
        _isDraftBannerDismissed = false;
      });
      _checkExistingDrafts();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Draf "${draft.namaTim.isEmpty ? 'Tanpa Nama' : draft.namaTim}" berhasil disimpan.',
          ),
          backgroundColor: AppColors.primary,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Future<void> _openDraftsModal() async {
    final selectedDraft = await TeamDraftsModal.show(
      context,
      activeDraftId: _activeDraftId,
    );
    _checkExistingDrafts();
    if (selectedDraft != null && mounted) {
      _applyDraft(selectedDraft, showFeedback: true);
    }
  }

  void _applyDraft(TeamDraftModel draft, {bool showFeedback = true}) {
    void updateFormValues() {
      _activeDraftId = draft.idDraft;
      _namaTimCtrl.text = draft.namaTim;
      _namaKegiatanCtrl.text = draft.namaKegiatan;
      _selectedKategori =
          draft.kategoriKegiatan.isNotEmpty ? draft.kategoriKegiatan : 'Lomba';
      _deskripsiCtrl.text = draft.deskripsi;
      if (draft.kebutuhan.isNotEmpty) {
        _kebutuhan = List.from(draft.kebutuhan);
      } else {
        _kebutuhan = [
          const KebutuhanTimModel(posisiDibutuhkan: '', keahlianDibutuhkan: ''),
        ];
      }
      _isDraftBannerDismissed = true;
    }

    if (mounted) {
      setState(updateFormValues);
    } else {
      updateFormValues();
    }

    if (showFeedback) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Draf "${draft.namaTim.isEmpty ? 'Tanpa Nama' : draft.namaTim}" dimuat ke formulir!',
            ),
            backgroundColor: AppColors.primary,
            behavior: SnackBarBehavior.floating,
          ),
        );
      });
    }
  }

  @override
  void dispose() {
    _namaTimCtrl.dispose();
    _namaKegiatanCtrl.dispose();
    _deskripsiCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDocument() async {
    final files = await MediaPermissionHelper.pickDocuments(context);
    if (files.isNotEmpty && mounted) {
      setState(() => _dokumenFiles.addAll(files));
    }
  }

  void _removeDocument(int index) {
    setState(() => _dokumenFiles.removeAt(index));
  }

  void _goNext() {
    if (_currentStep == 0) {
      if (!_formKey1.currentState!.validate()) return;
    } else if (_currentStep == 1) {
      final invalidItem = _kebutuhan.indexWhere(
        (k) =>
            k.posisiDibutuhkan.trim().isEmpty ||
            k.keahlianDibutuhkan.trim().isEmpty ||
            k.jumlahAnggotaDibutuhkan < 1 ||
            k.jumlahAnggotaDibutuhkan > 50,
      );
      if (_kebutuhan.isEmpty || invalidItem != -1) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              invalidItem == -1
                  ? 'Tambahkan minimal 1 posisi yang dibutuhkan.'
                  : 'Lengkapi posisi, keahlian, dan jumlah anggota (1–50) pada baris ${invalidItem + 1}.',
            ),
            behavior: SnackBarBehavior.floating,
          ),
        );
        return;
      }
    }
    if (_currentStep < 2) {
      setState(() => _currentStep++);
    } else {
      _handleSubmit();
    }
  }

  void _goPrev() {
    if (_currentStep > 0) {
      setState(() => _currentStep--);
    }
  }

  Future<void> _handleSubmit() async {
    final kebutuhan =
        _kebutuhan.where((k) => k.posisiDibutuhkan.trim().isNotEmpty).toList();

    if (kebutuhan.isEmpty) {
      kebutuhan.add(
        const KebutuhanTimModel(
          posisiDibutuhkan: 'Anggota Tim',
          keahlianDibutuhkan: 'Kompeten di bidang terkait',
        ),
      );
    }

    final success = await widget.viewModel.createTeam(
      namaTim: _namaTimCtrl.text.trim(),
      namaKegiatan: _namaKegiatanCtrl.text.trim(),
      kategoriKegiatan: _selectedKategori,
      deskripsi: _deskripsiCtrl.text.trim(),
      kebutuhan: kebutuhan,
      dokumenFiles: _dokumenFiles.isNotEmpty ? _dokumenFiles : null,
    );

    if (mounted) {
      if (success) {
        if (_activeDraftId != null) {
          await TeamDraftService.deleteDraft(_activeDraftId!);
        }
        if (!mounted) return;
        ScaffoldMessenger.of(context)
          ..clearSnackBars()
          ..showSnackBar(
            const SnackBar(
              content: Text('Tim berhasil dibuat dan dipublikasikan!'),
              backgroundColor: AppColors.primary,
              behavior: SnackBarBehavior.floating,
            ),
          );
        Navigator.pop(context, true);
      } else {
        final errorMsg = widget.viewModel.saveError ?? 'Gagal membuat tim.';
        ScaffoldMessenger.of(context)
          ..clearSnackBars()
          ..showSnackBar(
            SnackBar(
              content: Text(errorMsg),
              backgroundColor: AppColors.statusDangerText,
              behavior: SnackBarBehavior.floating,
              duration: const Duration(seconds: 4),
            ),
          );
      }
    }
  }

  String _formatBytes(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(0)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: ClayBackground(
        child: SafeArea(
          bottom: false,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
                child: Row(
                  children: [
                    ClayIconButton(
                      icon: Icons.arrow_back_rounded,
                      tooltip: 'Kembali',
                      onPressed: () => Navigator.pop(context),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(
                            'Buat Tim Baru',
                            style: AppTextStyles.headlineMd,
                            maxLines: 1,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    if (_totalDraftsCount > 0)
                      Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: GestureDetector(
                          onTap: _openDraftsModal,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.secondaryContainer,
                              borderRadius: BorderRadius.circular(9999),
                            ),
                            child: Text(
                              'Draf ($_totalDraftsCount)',
                              style: AppTextStyles.labelSm.copyWith(
                                color: AppColors.onSecondaryContainer,
                              ),
                              maxLines: 1,
                            ),
                          ),
                        ),
                      ),
                    TextButton(
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 6,
                        ),
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      onPressed: () => _saveDraft(),
                      child: Text(
                        _activeDraftId != null ? 'Update Draf' : 'Simpan Draf',
                        style: AppTextStyles.labelMd.copyWith(
                          color: AppColors.tertiary,
                        ),
                        maxLines: 1,
                      ),
                    ),
                  ],
                ),
              ),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: _buildStepperCard(),
              ),

              if (_totalDraftsCount > 0 &&
                  !_isDraftBannerDismissed &&
                  _activeDraftId == null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                  child: _buildDraftBanner(),
                ),

              const SizedBox(height: 12),

              Expanded(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 220),
                  child: KeyedSubtree(
                    key: ValueKey(_currentStep),
                    child: _buildCurrentStep(),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: _buildBottomBar(),
    );
  }

  Widget _buildStepperCard() {
    const labels = ['Info Tim', 'Kebutuhan', 'Dokumen'];
    return ClayCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      borderRadius: 28,
      child: Row(
        children: List.generate(3, (i) {
          final isDone = i < _currentStep;
          final isCurrent = i == _currentStep;
          return Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: isCurrent
                        ? const LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [AppColors.primaryStart, AppColors.primary],
                          )
                        : null,
                    color: isDone
                        ? AppColors.primaryContainer
                        : (isCurrent ? null : AppColors.surfaceVariant),
                    boxShadow: isCurrent
                        ? [
                            BoxShadow(
                              color: AppColors.primary.withValues(alpha: 0.35),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            ),
                          ]
                        : null,
                  ),
                  child: Center(
                    child: isDone
                        ? const Icon(
                            Icons.check_rounded,
                            size: 18,
                            color: AppColors.primary,
                          )
                        : Text(
                            '${i + 1}',
                            style: AppTextStyles.labelMd.copyWith(
                              color: isCurrent
                                  ? Colors.white
                                  : AppColors.onSurfaceVariant,
                            ),
                          ),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  labels[i],
                  style: AppTextStyles.labelSm.copyWith(
                    color: (isDone || isCurrent)
                        ? AppColors.primary
                        : AppColors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }

  Widget _buildDraftBanner() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.secondaryContainer,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Expanded(
            child: GestureDetector(
              onTap: _openDraftsModal,
              child: Row(
                children: [
                  const Icon(
                    Icons.drafts_rounded,
                    size: 20,
                    color: AppColors.onSecondaryContainer,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Lanjutkan dari draf tersimpan ($_totalDraftsCount)',
                      style: AppTextStyles.labelMd.copyWith(
                        color: AppColors.onSecondaryContainer,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          ),
          IconButton(
            onPressed: () => setState(() => _isDraftBannerDismissed = true),
            icon: const Icon(
              Icons.close_rounded,
              size: 18,
              color: AppColors.onSecondaryContainer,
            ),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          ),
        ],
      ),
    );
  }

  Widget _buildCurrentStep() {
    switch (_currentStep) {
      case 0:
        return _buildStep1();
      case 1:
        return _buildStep2();
      case 2:
        return _buildStep3();
      default:
        return _buildStep1();
    }
  }

  Widget _buildStep1() {
    return Form(
      key: _formKey1,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
        children: [
          ClayCard(
            padding: const EdgeInsets.all(18),
            borderRadius: 28,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Nama Tim', style: AppTextStyles.labelMd),
                const SizedBox(height: 6),
                ClayTextField(
                  controller: _namaTimCtrl,
                  hint: 'Masukkan nama tim',
                  prefixIcon: Icons.groups_rounded,
                  validator: Validators.validateTeamName,
                ),
                const SizedBox(height: 16),
                Text('Nama Kegiatan / Lomba', style: AppTextStyles.labelMd),
                const SizedBox(height: 6),
                ClayTextField(
                  controller: _namaKegiatanCtrl,
                  hint: 'Contoh: GEMASTIK XIX — Pengembangan AI',
                  prefixIcon: Icons.event_rounded,
                  validator: Validators.validateActivityName,
                ),
                const SizedBox(height: 16),
                Text('Kategori Kegiatan', style: AppTextStyles.labelMd),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _kategoriOptions.map((kat) {
                    final selected = _selectedKategori == kat;
                    return ClayChip(
                      label: kat,
                      selected: selected,
                      onTap: () => setState(() => _selectedKategori = kat),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Deskripsi Tim', style: AppTextStyles.labelMd),
                    ValueListenableBuilder<TextEditingValue>(
                      valueListenable: _deskripsiCtrl,
                      builder: (context, value, _) {
                        final count = Validators.countWords(value.text);
                        final over = count > 250;
                        return Text(
                          '$count / 250 kata',
                          style: AppTextStyles.labelSm.copyWith(
                            color: over
                                ? AppColors.statusDangerText
                                : AppColors.onSurfaceVariant,
                          ),
                        );
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                ClayTextField(
                  controller: _deskripsiCtrl,
                  hint:
                      'Jelaskan visi tim, target lomba/riset, dan budaya kerja tim (maks. 250 kata)...',
                  prefixIcon: Icons.description_outlined,
                  maxLines: 4,
                  validator: Validators.validateTeamDescription,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStep2() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
      children: [
        ...List.generate(_kebutuhan.length, (i) {
          return KebutuhanTimTile(
            kebutuhan: _kebutuhan[i],
            index: i,
            onRemove: () {
              if (_kebutuhan.length == 1) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Minimal harus ada 1 kebutuhan posisi.'),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
                return;
              }
              setState(() => _kebutuhan.removeAt(i));
            },
            onChanged: (updated) {
              setState(() => _kebutuhan[i] = updated);
            },
          );
        }),
        const SizedBox(height: 4),
        GestureDetector(
          onTap: () {
            setState(() {
              _kebutuhan.add(
                const KebutuhanTimModel(
                  posisiDibutuhkan: '',
                  keahlianDibutuhkan: '',
                ),
              );
            });
          },
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(9999),
              border: Border.all(color: AppColors.primary, width: 1.5),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.add_rounded,
                  size: 20,
                  color: AppColors.primary,
                ),
                const SizedBox(width: 6),
                Text(
                  'Tambah Posisi',
                  style: AppTextStyles.labelMd.copyWith(color: AppColors.primary),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStep3() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
      children: [
        CustomPaint(
          painter: _DashedRRectPainter(
            color: AppColors.outline,
            radius: 28,
            strokeWidth: 2,
          ),
          child: ClayCard(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
            borderRadius: 28,
            child: Column(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: const BoxDecoration(
                    color: AppColors.primaryContainer,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.upload_file_rounded,
                    size: 26,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Unggah Dokumen Pendukung',
                  style: AppTextStyles.titleMd,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 4),
                Text(
                  'Format PDF, JPG, atau PNG (maks. 5 MB)',
                  style: AppTextStyles.labelSm.copyWith(
                    color: AppColors.onSurfaceVariant,
                    fontWeight: FontWeight.w400,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                ClayButton(
                  label: 'Pilih File',
                  icon: Icons.attach_file_rounded,
                  variant: ClayButtonVariant.secondary,
                  expanded: false,
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  onPressed: _pickDocument,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 18),

        if (_dokumenFiles.isNotEmpty) ...[
          Text(
            'File Terunggah (${_dokumenFiles.length})',
            style: AppTextStyles.titleMd,
          ),
          const SizedBox(height: 10),
          ...List.generate(_dokumenFiles.length, (i) {
            final doc = _dokumenFiles[i];
            final isPdf = doc.name.toLowerCase().endsWith('.pdf');
            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              child: ClayCard(
                padding: const EdgeInsets.all(14),
                borderRadius: 20,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (!isPdf && doc.bytes.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(14),
                          child: Image.memory(
                            Uint8List.fromList(doc.bytes),
                            width: double.infinity,
                            height: 140,
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) => const SizedBox.shrink(),
                          ),
                        ),
                      ),
                    Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: isPdf
                                ? AppColors.tertiaryContainer
                                : AppColors.primaryContainer,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            isPdf
                                ? Icons.picture_as_pdf_rounded
                                : Icons.image_rounded,
                            size: 20,
                            color: isPdf
                                ? AppColors.onTertiaryContainer
                                : AppColors.primary,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                doc.name,
                                style: AppTextStyles.labelMd,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              Text(
                                '${isPdf ? 'PDF' : 'Gambar'} · ${_formatBytes(doc.bytes.length)}',
                                style: AppTextStyles.labelSm.copyWith(
                                  color: AppColors.onSurfaceVariant,
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                            ],
                          ),
                        ),
                        ClayIconButton(
                          icon: Icons.close_rounded,
                          size: 34,
                          iconSize: 16,
                          onPressed: () => _removeDocument(i),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          }),
        ] else
          ClayInsetBox(
            borderRadius: 18,
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                const Icon(
                  Icons.info_outline_rounded,
                  size: 18,
                  color: AppColors.onSurfaceVariant,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Dokumen bersifat opsional. Tim tetap bisa diterbitkan tanpa dokumen.',
                    style: AppTextStyles.bodySm.copyWith(
                      color: AppColors.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildBottomBar() {
    return Container(
      padding: EdgeInsets.fromLTRB(
        20,
        12,
        20,
        MediaQuery.of(context).padding.bottom + 18,
      ),
      decoration: BoxDecoration(
        color: AppColors.surfaceAlt.withValues(alpha: 0.95),
        border: const Border(
          top: BorderSide(color: AppColors.outlineVariant, width: 1),
        ),
      ),
      child: ListenableBuilder(
        listenable: widget.viewModel,
        builder: (context, _) {
          final isLast = _currentStep == 2;
          return Row(
            children: [
              if (_currentStep > 0) ...[
                Expanded(
                  child: ClayButton(
                    label: 'Kembali',
                    variant: ClayButtonVariant.secondary,
                    onPressed: widget.viewModel.isSaving ? null : _goPrev,
                  ),
                ),
                const SizedBox(width: 12),
              ],
              Expanded(
                child: ClayButton(
                  label: isLast ? 'Buat Tim' : 'Lanjut',
                  isLoading: widget.viewModel.isSaving,
                  onPressed: widget.viewModel.isSaving ? null : _goNext,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _DashedRRectPainter extends CustomPainter {
  final Color color;
  final double radius;
  final double strokeWidth;

  const _DashedRRectPainter({
    required this.color,
    required this.radius,
    required this.strokeWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final rrect = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(radius),
    );
    final path = ui.Path()..addRRect(rrect);
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke;

    const dash = 8.0;
    const gap = 6.0;
    for (final metric in path.computeMetrics()) {
      double dist = 0;
      while (dist < metric.length) {
        final next = dist + dash;
        canvas.drawPath(
          metric.extractPath(dist, next.clamp(0, metric.length)),
          paint,
        );
        dist += dash + gap;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedRRectPainter old) =>
      old.color != color ||
      old.radius != radius ||
      old.strokeWidth != strokeWidth;
}
