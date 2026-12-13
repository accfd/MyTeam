import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/clay_widgets.dart';
import '../../../utils/validators.dart';
import '../../../data/model/minat_model.dart';

class FormMinatDialog extends StatefulWidget {
  final MinatModel? item;
  final Future<bool> Function(String minat, String desc) onSave;

  const FormMinatDialog({
    super.key,
    this.item,
    required this.onSave,
  });

  static Future<void> show(
    BuildContext context, {
    MinatModel? item,
    required Future<bool> Function(String minat, String desc) onSave,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: AppColors.onSurface.withValues(alpha: 0.5),
      builder: (ctx) => FormMinatDialog(item: item, onSave: onSave),
    );
  }

  @override
  State<FormMinatDialog> createState() => _FormMinatDialogState();
}

class _FormMinatDialogState extends State<FormMinatDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _minatCtrl;
  late final TextEditingController _descCtrl;
  bool _isSaving = false;

  static const List<String> _saranMinat = [
    'Mobile App Development',
    'Web Development',
    'Artificial Intelligence',
    'UI/UX Design & Research',
    'Data Science & Analytics',
    'Cyber Security',
    'Internet of Things (IoT)',
    'Competitive Programming',
  ];

  @override
  void initState() {
    super.initState();
    _minatCtrl = TextEditingController(text: widget.item?.minat ?? '');
    _descCtrl = TextEditingController(text: widget.item?.deskripsiMinat ?? '');
  }

  @override
  void dispose() {
    _minatCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  bool get _hasChanges {
    final existing = widget.item;
    if (existing == null) return true;
    return _minatCtrl.text.trim() != existing.minat.trim() ||
        _descCtrl.text.trim() != existing.deskripsiMinat.trim();
  }

  Future<void> _submit() async {
    if (!_hasChanges || !_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);
    final ok = await widget.onSave(
      _minatCtrl.text.trim(),
      _descCtrl.text.trim(),
    );
    if (mounted) setState(() => _isSaving = false);

    if (mounted) {
      if (ok) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Minat berhasil disimpan!'),
            backgroundColor: AppColors.primary,
            behavior: SnackBarBehavior.floating,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Gagal menyimpan minat.'),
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
                          color: AppColors.secondaryContainer,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.star_rounded,
                          color: AppColors.onSecondaryContainer,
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
                                  ? 'Tambah Minat Bidang'
                                  : 'Edit Minat Bidang',
                              style: AppTextStyles.headlineMd,
                            ),
                            Text(
                              'Tentukan topik kegiatan atau kompetisi yang Anda minati',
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

                  Text('Rekomendasi Topik Minat', style: AppTextStyles.labelMd),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _saranMinat.map((saran) {
                      return GestureDetector(
                        onTap: () => setState(() => _minatCtrl.text = saran),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.secondaryContainer,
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
                              color: AppColors.onSecondaryContainer,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 16),

                  ClayTextField(
                    controller: _minatCtrl,
                    hint: 'Bidang Minat',
                    prefixIcon: Icons.grid_view_rounded,
                    validator: (v) =>
                        Validators.validateMinLength(v, 'Bidang minat', 3),
                  ),
                  const SizedBox(height: 12),

                  ClayTextField(
                    controller: _descCtrl,
                    hint: 'Deskripsi Minat',
                    prefixIcon: Icons.notes_rounded,
                    maxLines: 3,
                    validator: (v) =>
                        Validators.validateMinLength(v, 'Deskripsi minat', 5),
                  ),
                  const SizedBox(height: 20),

                  ListenableBuilder(
                    listenable: Listenable.merge([_minatCtrl, _descCtrl]),
                    builder: (context, _) {
                      final canSubmit = !_isSaving && _hasChanges;
                      return ClayButton(
                        label: 'Simpan Minat',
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
