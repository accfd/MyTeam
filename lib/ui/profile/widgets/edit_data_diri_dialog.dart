import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/clay_widgets.dart';
import '../../../utils/validators.dart';
import '../../../data/model/data_diri_model.dart';

class EditDataDiriDialog extends StatefulWidget {
  final String? initialNama;
  final DataDiriModel? dataDiri;
  final Future<bool> Function({
    String? namaPengguna,
    required String deskripsiSingkat,
    required String kontak,
    required String programStudi,
    required String fakultas,
    required double ipk,
  }) onSave;

  const EditDataDiriDialog({
    super.key,
    this.initialNama,
    required this.dataDiri,
    required this.onSave,
  });

  static Future<void> show(
    BuildContext context, {
    String? initialNama,
    required DataDiriModel? dataDiri,
    required Future<bool> Function({
      String? namaPengguna,
      required String deskripsiSingkat,
      required String kontak,
      required String programStudi,
      required String fakultas,
      required double ipk,
    }) onSave,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: AppColors.onSurface.withValues(alpha: 0.5),
      builder: (ctx) => EditDataDiriDialog(
        initialNama: initialNama,
        dataDiri: dataDiri,
        onSave: onSave,
      ),
    );
  }

  @override
  State<EditDataDiriDialog> createState() => _EditDataDiriDialogState();
}

class _EditDataDiriDialogState extends State<EditDataDiriDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _namaCtrl;
  late final TextEditingController _bioCtrl;
  late final TextEditingController _kontakCtrl;
  late final TextEditingController _prodiCtrl;
  late final TextEditingController _fakultasCtrl;
  late final TextEditingController _ipkCtrl;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _namaCtrl = TextEditingController(text: widget.initialNama ?? '');
    _bioCtrl = TextEditingController(
      text: widget.dataDiri?.deskripsiSingkat ?? '',
    );
    _kontakCtrl = TextEditingController(text: widget.dataDiri?.kontak ?? '');
    _prodiCtrl = TextEditingController(
      text: widget.dataDiri?.programStudi ?? 'Sistem Informasi',
    );
    _fakultasCtrl = TextEditingController(
      text: widget.dataDiri?.fakultas ?? 'Teknologi Informasi',
    );
    _ipkCtrl = TextEditingController(
      text: (widget.dataDiri?.ipk ?? 3.88).toStringAsFixed(2),
    );
    _bioCtrl.addListener(() {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _namaCtrl.dispose();
    _bioCtrl.dispose();
    _kontakCtrl.dispose();
    _prodiCtrl.dispose();
    _fakultasCtrl.dispose();
    _ipkCtrl.dispose();
    super.dispose();
  }

  bool get _hasChanges {
    final existing = widget.dataDiri;
    if (existing == null) return true;

    if (_namaCtrl.text.trim() != (widget.initialNama ?? '').trim()) return true;
    if (_bioCtrl.text.trim() != existing.deskripsiSingkat.trim()) return true;
    if (_kontakCtrl.text.trim() != existing.kontak.trim()) return true;
    if (_prodiCtrl.text.trim() != existing.programStudi.trim()) return true;
    if (_fakultasCtrl.text.trim() != existing.fakultas.trim()) return true;

    final parsedIpk =
        double.tryParse(_ipkCtrl.text.trim().replaceAll(',', '.'));
    if (parsedIpk == null) return true;
    if ((parsedIpk - existing.ipk).abs() > 0.001) return true;

    return false;
  }

  Future<void> _submit() async {
    if (!_hasChanges || !_formKey.currentState!.validate()) return;

    final parsedIpk = double.parse(_ipkCtrl.text.trim());

    setState(() => _isSaving = true);
    final ok = await widget.onSave(
      namaPengguna: _namaCtrl.text.trim(),
      deskripsiSingkat: _bioCtrl.text.trim(),
      kontak: _kontakCtrl.text.trim(),
      programStudi: _prodiCtrl.text.trim(),
      fakultas: _fakultasCtrl.text.trim(),
      ipk: parsedIpk,
    );
    if (mounted) setState(() => _isSaving = false);

    if (mounted) {
      if (ok) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Biodata & data akademik berhasil diperbarui!'),
            backgroundColor: AppColors.primary,
            behavior: SnackBarBehavior.floating,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Gagal memperbarui biodata. Periksa koneksi backend.'),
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
                          Icons.person_rounded,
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
                              'Edit Tentang Saya',
                              style: AppTextStyles.headlineMd,
                            ),
                            Text(
                              'Ceritakan fokus keahlian, info akademik, dan kontak Anda',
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
                  const SizedBox(height: 18),

                  Text('Nama Lengkap', style: AppTextStyles.labelMd),
                  const SizedBox(height: 6),
                  ClayTextField(
                    controller: _namaCtrl,
                    hint: 'Contoh: Fuadi Dhiyaulhaq',
                    prefixIcon: Icons.badge_outlined,
                    validator: (v) =>
                        Validators.validateMinLength(v, 'Nama lengkap', 2),
                  ),
                  const SizedBox(height: 14),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Deskripsi Singkat', style: AppTextStyles.labelMd),
                      Text(
                        '${_bioCtrl.text.length} / 250',
                        style: AppTextStyles.labelSm.copyWith(
                          color: AppColors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  ClayTextField(
                    controller: _bioCtrl,
                    hint:
                        'Ceritakan latar belakang, fokus studi, atau minat kolaborasi...',
                    prefixIcon: Icons.notes_rounded,
                    maxLines: 3,
                    validator: (v) =>
                        Validators.validateMinLength(v, 'Bio', 5),
                  ),
                  const SizedBox(height: 14),

                  Text('Program Studi', style: AppTextStyles.labelMd),
                  const SizedBox(height: 6),
                  ClayTextField(
                    controller: _prodiCtrl,
                    hint: 'Contoh: Sistem Informasi',
                    prefixIcon: Icons.school_rounded,
                    validator: (v) =>
                        Validators.validateRequired(v, 'Program studi'),
                  ),
                  const SizedBox(height: 14),

                  Text('Fakultas', style: AppTextStyles.labelMd),
                  const SizedBox(height: 6),
                  ClayTextField(
                    controller: _fakultasCtrl,
                    hint: 'Contoh: Teknologi Informasi',
                    prefixIcon: Icons.account_balance_rounded,
                    validator: (v) =>
                        Validators.validateRequired(v, 'Fakultas'),
                  ),
                  const SizedBox(height: 14),

                  Text('IPK', style: AppTextStyles.labelMd),
                  const SizedBox(height: 6),
                  ClayTextField(
                    controller: _ipkCtrl,
                    hint: 'Rentang 0.00 s/d 4.00 (contoh: 3.88)',
                    prefixIcon: Icons.grade_rounded,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    validator: Validators.validateIpk,
                  ),
                  const SizedBox(height: 14),

                  Text('WhatsApp', style: AppTextStyles.labelMd),
                  const SizedBox(height: 6),
                  ClayTextField(
                    controller: _kontakCtrl,
                    hint: 'Contoh: 081267891011',
                    prefixIcon: Icons.chat_rounded,
                    keyboardType: TextInputType.phone,
                    validator: Validators.validatePhone,
                  ),
                  const SizedBox(height: 20),

                  ListenableBuilder(
                    listenable: Listenable.merge([
                      _namaCtrl,
                      _bioCtrl,
                      _kontakCtrl,
                      _prodiCtrl,
                      _fakultasCtrl,
                      _ipkCtrl,
                    ]),
                    builder: (context, _) {
                      final canSubmit = !_isSaving && _hasChanges;
                      return ClayButton(
                        label: 'Simpan Perubahan',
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
