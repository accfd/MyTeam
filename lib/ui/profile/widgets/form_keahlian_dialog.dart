import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/clay_widgets.dart';
import '../../../utils/validators.dart';
import '../../../data/model/keahlian_model.dart';

class FormKeahlianDialog extends StatefulWidget {
  final KeahlianModel? item;
  final Future<bool> Function(String keahlian, String desc) onSave;

  const FormKeahlianDialog({
    super.key,
    this.item,
    required this.onSave,
  });

  static Future<void> show(
    BuildContext context, {
    KeahlianModel? item,
    required Future<bool> Function(String keahlian, String desc) onSave,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: AppColors.onSurface.withValues(alpha: 0.5),
      builder: (ctx) => FormKeahlianDialog(item: item, onSave: onSave),
    );
  }

  @override
  State<FormKeahlianDialog> createState() => _FormKeahlianDialogState();
}

class _FormKeahlianDialogState extends State<FormKeahlianDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _keahlianCtrl;
  late final TextEditingController _descCtrl;
  bool _isSaving = false;

  static const List<String> _saranKeahlian = [
    'Flutter & Dart',
    'UI/UX Design',
    'Figma',
    'Node.js & Express',
    'Python & AI',
    'Machine Learning',
    'MySQL / Database',
    'Project Management',
  ];

  @override
  void initState() {
    super.initState();
    _keahlianCtrl = TextEditingController(text: widget.item?.keahlian ?? '');
    _descCtrl =
        TextEditingController(text: widget.item?.deskripsiKeahlian ?? '');
  }

  @override
  void dispose() {
    _keahlianCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  bool get _hasChanges {
    final existing = widget.item;
    if (existing == null) return true;
    return _keahlianCtrl.text.trim() != existing.keahlian.trim() ||
        _descCtrl.text.trim() != existing.deskripsiKeahlian.trim();
  }

  Future<void> _submit() async {
    if (!_hasChanges || !_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);
    final ok = await widget.onSave(
      _keahlianCtrl.text.trim(),
      _descCtrl.text.trim(),
    );
    if (mounted) setState(() => _isSaving = false);

    if (mounted) {
      if (ok) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Keahlian berhasil disimpan!'),
            backgroundColor: AppColors.primary,
            behavior: SnackBarBehavior.floating,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Gagal menyimpan keahlian.'),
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
                          color: AppColors.tertiaryContainer,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.auto_awesome_rounded,
                          color: AppColors.onTertiaryContainer,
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
                                  ? 'Tambah Keahlian'
                                  : 'Edit Keahlian',
                              style: AppTextStyles.headlineMd,
                            ),
                            Text(
                              'Tampilkan kompetensi teknis atau non-teknis Anda',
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

                  Text(
                    'Rekomendasi Keahlian Populer',
                    style: AppTextStyles.labelMd,
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _saranKeahlian.map((saran) {
                      return GestureDetector(
                        onTap: () => setState(() => _keahlianCtrl.text = saran),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.primaryContainer,
                            borderRadius: BorderRadius.circular(9999),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.primary.withValues(alpha: 0.06),
                                blurRadius: 6,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Text(
                            saran,
                            style: AppTextStyles.labelSm.copyWith(
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 16),

                  ClayTextField(
                    controller: _keahlianCtrl,
                    hint: 'Nama Keahlian (Skill)',
                    prefixIcon: Icons.code_rounded,
                    validator: (v) =>
                        Validators.validateMinLength(v, 'Nama keahlian', 2),
                  ),
                  const SizedBox(height: 12),

                  ClayTextField(
                    controller: _descCtrl,
                    hint: 'Deskripsi Keahlian',
                    prefixIcon: Icons.notes_rounded,
                    maxLines: 3,
                    validator: (v) => Validators.validateMinLength(
                      v,
                      'Deskripsi keahlian',
                      5,
                    ),
                  ),
                  const SizedBox(height: 20),

                  ListenableBuilder(
                    listenable: Listenable.merge([_keahlianCtrl, _descCtrl]),
                    builder: (context, _) {
                      final canSubmit = !_isSaving && _hasChanges;
                      return ClayButton(
                        label: 'Simpan Keahlian',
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
