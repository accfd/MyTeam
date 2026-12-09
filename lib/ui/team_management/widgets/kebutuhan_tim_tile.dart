import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/clay_widgets.dart';
import '../../../data/model/team_model.dart';

/// Kartu kebutuhan posisi anggota tim — Stitch "MyTeam — Buat Tim (Step 2) & Edit Tim"
class KebutuhanTimTile extends StatelessWidget {
  final KebutuhanTimModel kebutuhan;
  final int index;
  final VoidCallback onRemove;
  final ValueChanged<KebutuhanTimModel> onChanged;

  const KebutuhanTimTile({
    super.key,
    required this.kebutuhan,
    required this.index,
    required this.onRemove,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      child: ClayCard(
        padding: const EdgeInsets.all(16),
        borderRadius: 28,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Posisi ${index + 1}',
                  style: AppTextStyles.titleMd,
                ),
                ClayIconButton(
                  icon: Icons.delete_outline_rounded,
                  iconColor: AppColors.onError,
                  size: 34,
                  iconSize: 18,
                  tooltip: 'Hapus Posisi ${index + 1}',
                  onPressed: onRemove,
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              'Posisi yang Dibutuhkan',
              style: AppTextStyles.labelMd,
            ),
            const SizedBox(height: 6),
            ClayInsetBox(
              borderRadius: 18,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
              child: TextFormField(
                key: ValueKey('pos_${kebutuhan.idKebutuhan ?? index}_$index'),
                initialValue: kebutuhan.posisiDibutuhkan,
                style: AppTextStyles.bodyMd,
                decoration: InputDecoration(
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  hintText: 'Contoh: UI/UX Designer',
                  hintStyle: AppTextStyles.bodyMd.copyWith(
                    color: AppColors.onSurfaceVariant,
                  ),
                  prefixIcon: const Icon(
                    Icons.badge_outlined,
                    size: 20,
                    color: AppColors.primary,
                  ),
                  prefixIconConstraints: const BoxConstraints(
                    minWidth: 36,
                    minHeight: 24,
                  ),
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(vertical: 10),
                ),
                onChanged: (val) =>
                    onChanged(kebutuhan.copyWith(posisiDibutuhkan: val)),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Keahlian yang Dibutuhkan',
              style: AppTextStyles.labelMd,
            ),
            const SizedBox(height: 6),
            ClayInsetBox(
              borderRadius: 18,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
              child: TextFormField(
                key: ValueKey('skill_${kebutuhan.idKebutuhan ?? index}_$index'),
                initialValue: kebutuhan.keahlianDibutuhkan,
                style: AppTextStyles.bodyMd,
                decoration: InputDecoration(
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  hintText: 'Pisahkan dengan koma',
                  hintStyle: AppTextStyles.bodyMd.copyWith(
                    color: AppColors.onSurfaceVariant,
                  ),
                  prefixIcon: const Icon(
                    Icons.psychology_outlined,
                    size: 20,
                    color: AppColors.primary,
                  ),
                  prefixIconConstraints: const BoxConstraints(
                    minWidth: 36,
                    minHeight: 24,
                  ),
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(vertical: 10),
                ),
                onChanged: (val) =>
                    onChanged(kebutuhan.copyWith(keahlianDibutuhkan: val)),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Text(
                  'Kuota Anggota',
                  style: AppTextStyles.labelMd,
                ),
                const Spacer(),
                _StepperButton(
                  icon: Icons.remove_rounded,
                  onTap: kebutuhan.jumlahAnggotaDibutuhkan > 1
                      ? () => onChanged(
                            kebutuhan.copyWith(
                              jumlahAnggotaDibutuhkan:
                                  kebutuhan.jumlahAnggotaDibutuhkan - 1,
                            ),
                          )
                      : null,
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  child: Text(
                    '${kebutuhan.jumlahAnggotaDibutuhkan}',
                    style: AppTextStyles.titleMd,
                  ),
                ),
                _StepperButton(
                  icon: Icons.add_rounded,
                  isPrimary: true,
                  onTap: () => onChanged(
                    kebutuhan.copyWith(
                      jumlahAnggotaDibutuhkan:
                          kebutuhan.jumlahAnggotaDibutuhkan + 1,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _StepperButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;
  final bool isPrimary;

  const _StepperButton({
    required this.icon,
    this.onTap,
    this.isPrimary = false,
  });

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: enabled && isPrimary
              ? const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [AppColors.primaryStart, AppColors.primary],
                )
              : null,
          color: !enabled
              ? AppColors.surfaceVariant
              : (isPrimary ? null : Colors.white),
          border: Border.all(
            color: !enabled
                ? AppColors.outlineVariant
                : (isPrimary ? Colors.transparent : Colors.white),
          ),
          boxShadow: enabled
              ? [
                  BoxShadow(
                    color: AppColors.primary.withValues(
                      alpha: isPrimary ? 0.3 : 0.1,
                    ),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ]
              : null,
        ),
        child: Icon(
          icon,
          size: 18,
          color: !enabled
              ? AppColors.textMuted
              : (isPrimary ? Colors.white : AppColors.primary),
        ),
      ),
    );
  }
}
