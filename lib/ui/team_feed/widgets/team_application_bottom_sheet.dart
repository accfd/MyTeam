import 'package:flutter/material.dart';
import '../../../data/services/team_feed_service.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/clay_widgets.dart';

/// Modal Bottom Sheet Formulir Pengajuan Bergabung ke Tim
/// Mengikuti desain Stitch ("MyTeam — Ajukan Bergabung")
class TeamApplicationBottomSheet extends StatefulWidget {
  final String idTim;
  final String namaTim;
  final List<dynamic> kebutuhanTim;
  final String? initialPosisi;
  final void Function(String posisi) onSuccess;

  const TeamApplicationBottomSheet({
    super.key,
    required this.idTim,
    required this.namaTim,
    required this.kebutuhanTim,
    this.initialPosisi,
    required this.onSuccess,
  });

  @override
  State<TeamApplicationBottomSheet> createState() =>
      _TeamApplicationBottomSheetState();
}

class _TeamApplicationBottomSheetState
    extends State<TeamApplicationBottomSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _pesanController;

  String? _selectedPosisi;
  bool _isSubmitting = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _pesanController = TextEditingController();

    if (widget.kebutuhanTim.isNotEmpty) {
      dynamic initialItem;
      if (widget.initialPosisi != null &&
          widget.initialPosisi!.trim().isNotEmpty) {
        initialItem = widget.kebutuhanTim.firstWhere(
          (k) =>
              (k['posisi_dibutuhkan'] ?? k['posisi'] ?? '')
                  .toString()
                  .trim()
                  .toLowerCase() ==
              widget.initialPosisi!.trim().toLowerCase(),
          orElse: () => widget.kebutuhanTim.first,
        );
      } else {
        initialItem = widget.kebutuhanTim.first;
      }

      _selectedPosisi = (initialItem['posisi_dibutuhkan'] ??
              initialItem['posisi'] ??
              'Anggota')
          .toString();
    } else {
      _selectedPosisi = widget.initialPosisi ?? 'Anggota';
    }
  }

  @override
  void dispose() {
    _pesanController.dispose();
    super.dispose();
  }

  void _selectPosisi(dynamic k) {
    if (_isSubmitting) return;
    setState(() {
      _selectedPosisi =
          (k['posisi_dibutuhkan'] ?? k['posisi'] ?? 'Anggota').toString();
      _errorMessage = null;
    });
  }

  Future<void> _submitApplication() async {
    if (_isSubmitting) return;

    if (_selectedPosisi == null || _selectedPosisi!.trim().isEmpty) {
      setState(() {
        _errorMessage = 'Harap pilih posisi yang ingin Anda lamar.';
      });
      return;
    }

    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });

    final posisi = _selectedPosisi!.trim();
    final pesan = _pesanController.text.trim();

    try {
      await TeamFeedService.applyToTeam(
        idTim: widget.idTim,
        posisi: posisi,
        pesanPengajuan: pesan,
      );

      if (!mounted) return;
      Navigator.of(context).pop();
      widget.onSuccess(posisi);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isSubmitting = false;
        _errorMessage = e.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final maxSheetHeight = MediaQuery.of(context).size.height * 0.90;

    return AnimatedPadding(
      padding: EdgeInsets.only(bottom: bottomInset),
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOut,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxSheetHeight),
        child: ClayBottomSheetContainer(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Ajukan Bergabung',
                              style: AppTextStyles.headlineMd,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              widget.namaTim,
                              style: AppTextStyles.bodyMd.copyWith(
                                color: AppColors.onSurfaceVariant,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      ClayIconButton(
                        icon: Icons.close_rounded,
                        size: 36,
                        iconSize: 18,
                        iconColor: AppColors.onSurfaceVariant,
                        onPressed:
                            _isSubmitting ? null : () => Navigator.pop(context),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  if (_errorMessage != null) ...[
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.statusDangerBg,
                        borderRadius: BorderRadius.circular(16),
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
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                  ],

                  // Pilih Posisi
                  Text('Pilih Posisi', style: AppTextStyles.titleMd),
                  const SizedBox(height: 10),

                  if (widget.kebutuhanTim.isEmpty)
                    ClayInsetBox(
                      child: Row(
                        children: [
                          const Icon(
                            Icons.work_outline_rounded,
                            color: AppColors.primary,
                            size: 18,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'Posisi: ${_selectedPosisi ?? "Anggota"}',
                              style: AppTextStyles.labelMd,
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    Column(
                      children: widget.kebutuhanTim.map((k) {
                        final posisiName = (k['posisi_dibutuhkan'] ??
                                k['posisi'] ??
                                'Anggota')
                            .toString();
                        final quota =
                            (k['jumlah_anggota_dibutuhkan'] as num?)?.toInt() ??
                                1;
                        final isSelected =
                            _selectedPosisi?.trim().toLowerCase() ==
                                posisiName.trim().toLowerCase();

                        return Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: GestureDetector(
                            onTap: _isSubmitting ? null : () => _selectPosisi(k),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 160),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 14,
                              ),
                              decoration: BoxDecoration(
                                gradient: isSelected
                                    ? const LinearGradient(
                                        begin: Alignment.topLeft,
                                        end: Alignment.bottomRight,
                                        colors: [
                                          Color(0xFFF4F8FF),
                                          AppColors.primaryContainer,
                                        ],
                                      )
                                    : AppColors.cardGradient,
                                borderRadius: BorderRadius.circular(24),
                                border: Border.all(
                                  color: isSelected
                                      ? AppColors.primaryMid
                                      : Colors.white.withValues(alpha: 0.9),
                                  width: isSelected ? 2.0 : 1.5,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: AppColors.primary.withValues(
                                      alpha: isSelected ? 0.18 : 0.10,
                                    ),
                                    blurRadius: 20,
                                    spreadRadius: -4,
                                    offset: const Offset(0, 8),
                                  ),
                                ],
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          posisiName,
                                          style: AppTextStyles.titleMd,
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          '$quota posisi tersisa',
                                          style: AppTextStyles.labelSm.copyWith(
                                            color: AppColors.primary,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Container(
                                    width: 20,
                                    height: 20,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: isSelected
                                            ? AppColors.primary
                                            : AppColors.outline,
                                        width: 2,
                                      ),
                                    ),
                                    alignment: Alignment.center,
                                    child: isSelected
                                        ? Container(
                                            width: 10,
                                            height: 10,
                                            decoration: const BoxDecoration(
                                              shape: BoxShape.circle,
                                              color: AppColors.primary,
                                            ),
                                          )
                                        : null,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),

                  const SizedBox(height: 12),

                  // Pesan Pengajuan
                  ClayTextField(
                    controller: _pesanController,
                    enabled: !_isSubmitting,
                    label: 'Pesan Pengajuan',
                    hint: 'Ceritakan kenapa kamu cocok untuk posisi ini',
                    prefixIcon: Icons.edit_note_rounded,
                    maxLines: 4,
                    maxLength: 500,
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Pesan pengajuan wajib diisi.';
                      }
                      if (value.trim().length < 10) {
                        return 'Tuliskan pesan pengajuan minimal 10 karakter.';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 20),

                  Row(
                    children: [
                      Expanded(
                        child: ClayButton(
                          label: 'Batal',
                          variant: ClayButtonVariant.secondary,
                          onPressed: _isSubmitting
                              ? null
                              : () => Navigator.pop(context),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: ClayButton(
                          label: 'Kirim Pengajuan',
                          isLoading: _isSubmitting,
                          onPressed: _submitApplication,
                        ),
                      ),
                    ],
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
