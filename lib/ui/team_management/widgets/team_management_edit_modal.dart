import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/clay_widgets.dart';
import '../../../config/app_constants.dart';
import '../../../data/model/platform_upload_file.dart';
import '../../../data/model/team_model.dart';
import '../../../utils/validators.dart';
import '../utils/media_permission_helper.dart';
import '../view_models/team_management_viewmodel.dart';
import 'kebutuhan_tim_tile.dart';

class TeamManagementEditModal extends StatefulWidget {
  final TeamModel team;
  final TeamManagementViewModel viewModel;

  const TeamManagementEditModal({
    super.key,
    required this.team,
    required this.viewModel,
  });

  static Future<bool?> show(
    BuildContext context, {
    required TeamModel team,
    required TeamManagementViewModel viewModel,
  }) {
    return showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      barrierColor: AppColors.onSurface.withValues(alpha: 0.5),
      builder: (ctx) => TeamManagementEditModal(
        team: team,
        viewModel: viewModel,
      ),
    );
  }

  @override
  State<TeamManagementEditModal> createState() =>
      _TeamManagementEditModalState();
}

class _TeamManagementEditModalState extends State<TeamManagementEditModal> {
  late final TextEditingController _namaTimCtrl;
  late final TextEditingController _namaKegiatanCtrl;
  late final TextEditingController _deskripsiCtrl;
  late List<KebutuhanTimModel> _kebutuhan;
  late final List<KebutuhanTimModel> _initialKebutuhan;
  late String _statusTim;

  final List<PlatformUploadFile> _newDokumenFiles = [];
  late List<DokumenPendukungModel> _existingDokumen;
  final List<String> _deletedDokumenIds = [];
  final _formKey = GlobalKey<FormState>();
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    final t = widget.team;
    _namaTimCtrl = TextEditingController(text: t.namaTim);
    _namaKegiatanCtrl = TextEditingController(text: t.namaKegiatan);
    _deskripsiCtrl = TextEditingController(text: t.deskripsi);
    _kebutuhan = List.from(
      t.kebutuhanTim.isNotEmpty
          ? t.kebutuhanTim
          : [
              const KebutuhanTimModel(
                posisiDibutuhkan: '',
                keahlianDibutuhkan: '',
              ),
            ],
    );
    _initialKebutuhan = List.from(_kebutuhan);
    _statusTim = t.statusTim;
    _existingDokumen = List.from(t.dokumenPendukung);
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
      setState(() => _newDokumenFiles.addAll(files));
    }
  }

  bool get _hasChanges {
    final t = widget.team;
    if (_namaTimCtrl.text.trim() != t.namaTim.trim()) return true;
    if (_namaKegiatanCtrl.text.trim() != t.namaKegiatan.trim()) return true;
    if (_deskripsiCtrl.text.trim() != t.deskripsi.trim()) return true;
    if (_statusTim.toLowerCase() != t.statusTim.toLowerCase()) return true;
    if (_newDokumenFiles.isNotEmpty || _deletedDokumenIds.isNotEmpty) {
      return true;
    }
    if (_kebutuhan.length != _initialKebutuhan.length) return true;
    for (var i = 0; i < _kebutuhan.length; i++) {
      final curr = _kebutuhan[i];
      final init = _initialKebutuhan[i];
      if (curr.posisiDibutuhkan.trim() != init.posisiDibutuhkan.trim() ||
          curr.keahlianDibutuhkan.trim() != init.keahlianDibutuhkan.trim() ||
          curr.jumlahAnggotaDibutuhkan != init.jumlahAnggotaDibutuhkan) {
        return true;
      }
    }
    return false;
  }

  Future<void> _handleUpdate() async {
    if (!_hasChanges || !_formKey.currentState!.validate()) return;

    final invalidItem = _kebutuhan.indexWhere(
      (k) =>
          k.posisiDibutuhkan.trim().isEmpty ||
          k.keahlianDibutuhkan.trim().isEmpty ||
          k.jumlahAnggotaDibutuhkan < 1 ||
          k.jumlahAnggotaDibutuhkan > 50,
    );
    if (_kebutuhan.isEmpty || invalidItem != -1) {
      setState(() {
        _errorMessage = invalidItem == -1
            ? 'Minimal harus ada 1 kebutuhan posisi anggota tim.'
            : 'Lengkapi posisi, keahlian, dan jumlah anggota (1–50) pada baris ${invalidItem + 1}.';
      });
      return;
    }

    setState(() => _errorMessage = null);

    final success = await widget.viewModel.updateTeam(
      idTim: widget.team.idTim,
      namaTim: _namaTimCtrl.text.trim(),
      namaKegiatan: _namaKegiatanCtrl.text.trim(),
      deskripsi: _deskripsiCtrl.text.trim(),
      statusTim: _statusTim,
      kebutuhan: _kebutuhan,
      dokumenFiles: _newDokumenFiles.isNotEmpty ? _newDokumenFiles : null,
      deletedDokumenIds:
          _deletedDokumenIds.isNotEmpty ? _deletedDokumenIds : null,
    );

    if (mounted) {
      if (success) {
        Navigator.pop(context, true);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Tim berhasil diperbarui.'),
            backgroundColor: AppColors.primary,
            behavior: SnackBarBehavior.floating,
          ),
        );
      } else {
        setState(() {
          _errorMessage = widget.viewModel.saveError ?? 'Gagal memperbarui tim.';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final keyboardHeight = MediaQuery.of(context).viewInsets.bottom;
    final screenHeight = MediaQuery.of(context).size.height;

    final isOpen = _statusTim.toLowerCase() ==
            AppConstants.statusTimTerbuka.toLowerCase() ||
        _statusTim.toLowerCase() == 'open';

    return PopScope(
      canPop: !widget.viewModel.isSaving,
      child: Padding(
        padding: EdgeInsets.only(bottom: keyboardHeight),
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: screenHeight * 0.9),
          child: ClayBottomSheetContainer(
            padding: EdgeInsets.zero,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Edit Tim', style: AppTextStyles.headlineMd),
                      ClayIconButton(
                        icon: Icons.close_rounded,
                        size: 36,
                        iconSize: 18,
                        onPressed: widget.viewModel.isSaving
                            ? null
                            : () => Navigator.pop(context),
                      ),
                    ],
                  ),
                ),
                const Divider(color: AppColors.outlineVariant, height: 1),

                Flexible(
                  child: Form(
                    key: _formKey,
                    child: ListView(
                      shrinkWrap: true,
                      padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
                      children: [
                        if (_errorMessage != null) ...[
                          Container(
                            margin: const EdgeInsets.only(bottom: 14),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: AppColors.statusDangerBg,
                              borderRadius: BorderRadius.circular(18),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.error_outline_rounded,
                                  color: AppColors.statusDangerText,
                                  size: 18,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    _errorMessage!,
                                    style: AppTextStyles.bodySm.copyWith(
                                      color: AppColors.statusDangerText,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],

                        Text('Nama Tim', style: AppTextStyles.labelMd),
                        const SizedBox(height: 6),
                        ClayTextField(
                          controller: _namaTimCtrl,
                          hint: 'Nama tim Anda',
                          validator: Validators.validateTeamName,
                        ),
                        const SizedBox(height: 14),

                        Text('Nama Kegiatan', style: AppTextStyles.labelMd),
                        const SizedBox(height: 6),
                        ClayTextField(
                          controller: _namaKegiatanCtrl,
                          hint: 'Nama kompetisi / kegiatan',
                          validator: Validators.validateActivityName,
                        ),
                        const SizedBox(height: 14),

                        Text('Status Tim', style: AppTextStyles.labelMd),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            ClayChip(
                              label: 'Open',
                              selected: isOpen,
                              onTap: () => setState(
                                () => _statusTim = AppConstants.statusTimTerbuka,
                              ),
                            ),
                            const SizedBox(width: 8),
                            ClayChip(
                              label: 'Closed',
                              selected: !isOpen,
                              onTap: () => setState(
                                () => _statusTim = AppConstants.statusTimDitutup,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),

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
                          hint: 'Jelaskan tujuan dan target tim (maks. 250 kata)...',
                          maxLines: 3,
                          validator: Validators.validateTeamDescription,
                        ),
                        const SizedBox(height: 18),

                        Text('Kebutuhan Tim', style: AppTextStyles.labelMd),
                        const SizedBox(height: 10),
                        ...List.generate(_kebutuhan.length, (i) {
                          return KebutuhanTimTile(
                            kebutuhan: _kebutuhan[i],
                            index: i,
                            onRemove: () {
                              if (_kebutuhan.length == 1) return;
                              setState(() => _kebutuhan.removeAt(i));
                            },
                            onChanged: (updated) {
                              setState(() => _kebutuhan[i] = updated);
                            },
                          );
                        }),
                        GestureDetector(
                          onTap: () => setState(() {
                            _kebutuhan.add(
                              const KebutuhanTimModel(
                                posisiDibutuhkan: '',
                                keahlianDibutuhkan: '',
                              ),
                            );
                          }),
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(9999),
                              border: Border.all(
                                color: AppColors.primary,
                                width: 1.5,
                              ),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(
                                  Icons.add_rounded,
                                  size: 18,
                                  color: AppColors.primary,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  'Tambah Posisi',
                                  style: AppTextStyles.labelMd.copyWith(
                                    color: AppColors.primary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 18),

                        Text('Dokumen Pendukung', style: AppTextStyles.labelMd),
                        const SizedBox(height: 8),
                        ..._existingDokumen.map((doc) {
                          return Container(
                            margin: const EdgeInsets.only(bottom: 8),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.surfaceCard,
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(
                                color: AppColors.outlineVariant,
                              ),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.picture_as_pdf_rounded,
                                  size: 20,
                                  color: AppColors.tertiary,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    doc.namaFile,
                                    style: AppTextStyles.labelMd,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(
                                    Icons.delete_outline_rounded,
                                    size: 18,
                                    color: AppColors.onError,
                                  ),
                                  padding: EdgeInsets.zero,
                                  constraints: const BoxConstraints(),
                                  onPressed: () {
                                    setState(() {
                                      if (doc.idDokumen != null &&
                                          doc.idDokumen!.isNotEmpty) {
                                        _deletedDokumenIds.add(doc.idDokumen!);
                                      }
                                      _existingDokumen.remove(doc);
                                    });
                                  },
                                ),
                              ],
                            ),
                          );
                        }),
                        ...List.generate(_newDokumenFiles.length, (i) {
                          final doc = _newDokumenFiles[i];
                          final isPdf = doc.name.toLowerCase().endsWith('.pdf');
                          return Container(
                            margin: const EdgeInsets.only(bottom: 8),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.surfaceCard,
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(
                                color: AppColors.primary.withValues(alpha: 0.3),
                              ),
                            ),
                            child: Row(
                              children: [
                                if (isPdf)
                                  const Icon(
                                    Icons.picture_as_pdf_rounded,
                                    size: 20,
                                    color: AppColors.tertiary,
                                  )
                                else
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(8),
                                    child: Image.memory(
                                      Uint8List.fromList(doc.bytes),
                                      width: 28,
                                      height: 28,
                                      fit: BoxFit.cover,
                                      errorBuilder: (_, _, _) => const Icon(
                                        Icons.image_rounded,
                                        size: 20,
                                        color: AppColors.primary,
                                      ),
                                    ),
                                  ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    doc.name,
                                    style: AppTextStyles.labelMd,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(
                                    Icons.close_rounded,
                                    size: 18,
                                    color: AppColors.onSurfaceVariant,
                                  ),
                                  padding: EdgeInsets.zero,
                                  constraints: const BoxConstraints(),
                                  onPressed: () => setState(
                                    () => _newDokumenFiles.removeAt(i),
                                  ),
                                ),
                              ],
                            ),
                          );
                        }),
                        GestureDetector(
                          onTap: _pickDocument,
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(9999),
                              border: Border.all(
                                color: AppColors.primary,
                                width: 1.5,
                              ),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(
                                  Icons.add_rounded,
                                  size: 18,
                                  color: AppColors.primary,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  'Tambah Dokumen',
                                  style: AppTextStyles.labelMd.copyWith(
                                    color: AppColors.primary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                Container(
                  padding: EdgeInsets.fromLTRB(
                    20,
                    12,
                    20,
                    MediaQuery.of(context).padding.bottom + 16,
                  ),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    border: Border(
                      top: BorderSide(color: AppColors.outlineVariant, width: 1),
                    ),
                  ),
                  child: ListenableBuilder(
                    listenable: Listenable.merge([
                      widget.viewModel,
                      _namaTimCtrl,
                      _namaKegiatanCtrl,
                      _deskripsiCtrl,
                    ]),
                    builder: (context, _) {
                      final canSubmit =
                          !widget.viewModel.isSaving && _hasChanges;
                      return ClayButton(
                        label: 'Simpan Perubahan',
                        isLoading: widget.viewModel.isSaving,
                        onPressed: canSubmit ? _handleUpdate : null,
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
