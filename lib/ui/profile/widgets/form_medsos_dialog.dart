import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/clay_widgets.dart';
import '../../../utils/validators.dart';
import '../../../data/model/media_sosial_model.dart';

class FormMedsosDialog extends StatefulWidget {
  final MediaSosialModel? item;
  final Future<bool> Function(String nama, String link) onSave;

  const FormMedsosDialog({
    super.key,
    this.item,
    required this.onSave,
  });

  static Future<void> show(
    BuildContext context, {
    MediaSosialModel? item,
    required Future<bool> Function(String nama, String link) onSave,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: AppColors.onSurface.withValues(alpha: 0.5),
      builder: (ctx) => FormMedsosDialog(item: item, onSave: onSave),
    );
  }

  @override
  State<FormMedsosDialog> createState() => _FormMedsosDialogState();
}

class _FormMedsosDialogState extends State<FormMedsosDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _namaCtrl;
  late final TextEditingController _linkCtrl;
  bool _isSaving = false;

  static const List<String> _presetPlatforms = [
    'LinkedIn',
    'GitHub',
    'Instagram',
    'Portofolio Website',
    'GitLab',
    'Twitter / X',
  ];

  @override
  void initState() {
    super.initState();
    _namaCtrl = TextEditingController(
      text: widget.item?.namaMediaSosial ?? 'LinkedIn',
    );
    _linkCtrl = TextEditingController(text: widget.item?.linkMediaSosial ?? '');
  }

  @override
  void dispose() {
    _namaCtrl.dispose();
    _linkCtrl.dispose();
    super.dispose();
  }

  bool get _hasChanges {
    final existing = widget.item;
    if (existing == null) return true;
    return _namaCtrl.text.trim() != existing.namaMediaSosial.trim() ||
        _linkCtrl.text.trim() != existing.linkMediaSosial.trim();
  }

  Future<void> _submit() async {
    if (!_hasChanges || !_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);
    final ok = await widget.onSave(
      _namaCtrl.text.trim(),
      _linkCtrl.text.trim(),
    );
    if (mounted) setState(() => _isSaving = false);

    if (mounted) {
      if (ok) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Tautan kontak & media sosial berhasil disimpan!'),
            backgroundColor: AppColors.primary,
            behavior: SnackBarBehavior.floating,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Gagal menyimpan tautan media sosial.'),
            backgroundColor: AppColors.statusDangerText,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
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
                        Icons.alternate_email_rounded,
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
                                ? 'Tambah Kontak & Tautan'
                                : 'Edit Kontak & Tautan',
                            style: AppTextStyles.headlineMd,
                          ),
                          Text(
                            'Perbarui tautan agar mudah dihubungi tim',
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

                Text('Pilih Platform', style: AppTextStyles.labelMd),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _presetPlatforms.map((platform) {
                    final selected =
                        _namaCtrl.text.toLowerCase() == platform.toLowerCase();
                    return ClayChip(
                      label: platform,
                      selected: selected,
                      onTap: () => setState(() => _namaCtrl.text = platform),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 14),

                Text('Nama Platform', style: AppTextStyles.labelMd),
                const SizedBox(height: 6),
                ClayTextField(
                  controller: _namaCtrl,
                  hint: 'Misal: GitHub / LinkedIn',
                  prefixIcon: Icons.code_rounded,
                  validator: (v) =>
                      Validators.validateRequired(v, 'Nama platform'),
                ),
                const SizedBox(height: 14),

                Text('Tautan / URL Profil', style: AppTextStyles.labelMd),
                const SizedBox(height: 6),
                ClayTextField(
                  controller: _linkCtrl,
                  hint: 'https://linkedin.com/in/username',
                  prefixIcon: Icons.link_rounded,
                  keyboardType: TextInputType.url,
                  validator: Validators.validateUrl,
                ),
                const SizedBox(height: 20),

                Row(
                  children: [
                    Expanded(
                      child: ClayButton(
                        label: 'Batal',
                        variant: ClayButtonVariant.secondary,
                        onPressed: () => Navigator.pop(context),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ListenableBuilder(
                        listenable: Listenable.merge([_namaCtrl, _linkCtrl]),
                        builder: (context, _) {
                          final canSubmit = !_isSaving && _hasChanges;
                          return ClayButton(
                            label: 'Simpan',
                            icon: Icons.check_circle_rounded,
                            isLoading: _isSaving,
                            onPressed: canSubmit ? _submit : null,
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
