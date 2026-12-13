import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/clay_widgets.dart';
import '../../../utils/validators.dart';
import '../../../data/model/pengalaman_model.dart';

class FormPengalamanDialog extends StatefulWidget {
  final PengalamanModel? item;
  final Future<bool> Function({
    required String namaKegiatan,
    required String peran,
    required int tahun,
    required String deskripsi,
  }) onSave;

  const FormPengalamanDialog({
    super.key,
    this.item,
    required this.onSave,
  });

  static Future<void> show(
    BuildContext context, {
    PengalamanModel? item,
    required Future<bool> Function({
      required String namaKegiatan,
      required String peran,
      required int tahun,
      required String deskripsi,
    }) onSave,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: AppColors.onSurface.withValues(alpha: 0.5),
      builder: (ctx) => FormPengalamanDialog(item: item, onSave: onSave),
    );
  }

  @override
  State<FormPengalamanDialog> createState() => _FormPengalamanDialogState();
}

class _FormPengalamanDialogState extends State<FormPengalamanDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _kegiatanCtrl;
  late final TextEditingController _peranCtrl;
  late final TextEditingController _tahunCtrl;
  late final TextEditingController _descCtrl;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _kegiatanCtrl =
        TextEditingController(text: widget.item?.namaKegiatan ?? '');
    _peranCtrl = TextEditingController(text: widget.item?.peran ?? '');
    _tahunCtrl = TextEditingController(
      text: '${widget.item?.tahun ?? DateTime.now().year}',
    );
    _descCtrl = TextEditingController(
      text: widget.item?.deskripsiPengalaman ?? '',
    );
  }

  @override
  void dispose() {
    _kegiatanCtrl.dispose();
    _peranCtrl.dispose();
    _tahunCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  bool get _hasChanges {
    final existing = widget.item;
    if (existing == null) return true;
    final parsedTahun = int.tryParse(_tahunCtrl.text.trim());
    return _kegiatanCtrl.text.trim() != existing.namaKegiatan.trim() ||
        _peranCtrl.text.trim() != existing.peran.trim() ||
        parsedTahun != existing.tahun ||
        _descCtrl.text.trim() != existing.deskripsiPengalaman.trim();
  }

  Future<void> _submit() async {
    if (!_hasChanges || !_formKey.currentState!.validate()) return;

    final parsedTahun = int.parse(_tahunCtrl.text.trim());

    setState(() => _isSaving = true);
    final ok = await widget.onSave(
      namaKegiatan: _kegiatanCtrl.text.trim(),
      peran: _peranCtrl.text.trim(),
      tahun: parsedTahun,
      deskripsi: _descCtrl.text.trim(),
    );
    if (mounted) setState(() => _isSaving = false);

    if (mounted) {
      if (ok) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Riwayat pengalaman berhasil disimpan!'),
            backgroundColor: AppColors.primary,
            behavior: SnackBarBehavior.floating,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Gagal menyimpan pengalaman.'),
            backgroundColor: AppColors.statusDangerText,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final maxH = MediaQuery.of(context).size.height * 0.9;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxH),
        child: ClayBottomSheetContainer(
          padding: EdgeInsets.fromLTRB(
            20,
            12,
            20,
            MediaQuery.of(context).padding.bottom + 20,
          ),
          child: Form(
            key: _formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: const BoxDecoration(
                          color: AppColors.primaryContainer,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.workspace_premium_rounded,
                          color: AppColors.primary,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.item == null
                                  ? 'Tambah Riwayat Pengalaman'
                                  : 'Edit Riwayat Pengalaman',
                              style: AppTextStyles.headlineMd,
                            ),
                            Text(
                              'Kegiatan lomba, riset, atau proyek yang pernah diikuti',
                              style: AppTextStyles.bodyMd.copyWith(
                                color: AppColors.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      ClayIconButton(
                        icon: Icons.close_rounded,
                        size: 36,
                        iconSize: 18,
                        onPressed: () => Navigator.pop(context),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  ClayTextField(
                    controller: _kegiatanCtrl,
                    hint: 'Nama Kegiatan / Lomba / Proyek',
                    prefixIcon: Icons.emoji_events_rounded,
                    validator: (v) =>
                        Validators.validateMinLength(v, 'Nama kegiatan', 3),
                  ),
                  const SizedBox(height: 12),

                  ClayTextField(
                    controller: _peranCtrl,
                    hint: 'Peran dalam Tim',
                    prefixIcon: Icons.badge_rounded,
                    validator: (v) =>
                        Validators.validateMinLength(v, 'Peran kegiatan', 2),
                  ),
                  const SizedBox(height: 12),

                  Text('Tahun Pelaksanaan', style: AppTextStyles.labelMd),
                  const SizedBox(height: 6),
                  ClayTextField(
                    controller: _tahunCtrl,
                    hint: 'Contoh: 2026',
                    prefixIcon: Icons.calendar_today_rounded,
                    keyboardType: TextInputType.number,
                    validator: Validators.validateTahun,
                  ),
                  const SizedBox(height: 12),

                  ClayTextField(
                    controller: _descCtrl,
                    hint: 'Deskripsi Pengalaman & Kontribusi',
                    prefixIcon: Icons.notes_rounded,
                    maxLines: 3,
                    validator: (v) => Validators.validateMinLength(
                      v,
                      'Deskripsi pengalaman',
                      5,
                    ),
                  ),
                  const SizedBox(height: 20),

                  ListenableBuilder(
                    listenable: Listenable.merge([
                      _kegiatanCtrl,
                      _peranCtrl,
                      _tahunCtrl,
                      _descCtrl,
                    ]),
                    builder: (context, _) {
                      final canSubmit = !_isSaving && _hasChanges;
                      return ClayButton(
                        label: 'Simpan Pengalaman',
                        icon: Icons.check_circle_rounded,
                        isLoading: _isSaving,
                        onPressed: canSubmit ? _submit : null,
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
