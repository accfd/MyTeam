import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';

/// Pill status rekrutmen tim / lamaran / undangan — MyTeam Claymorphism
class TeamStatusBadge extends StatelessWidget {
  final String status;
  final bool compact;

  const TeamStatusBadge({
    super.key,
    required this.status,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final s = status.trim().toLowerCase();

    Color bg = AppColors.surfaceVariant;
    Color fg = AppColors.onSurfaceVariant;
    IconData? icon;
    String label = status;

    switch (s) {
      case 'terbuka':
      case 'open':
      case 'rekrutmen aktif':
        bg = AppColors.primaryContainer;
        fg = AppColors.primary;
        icon = Icons.check_circle_outline_rounded;
        label = s == 'open' ? 'Open' : 'Rekrutmen Aktif';
        break;
      case 'ditutup':
      case 'closed':
      case 'penuh':
        bg = AppColors.surfaceVariant;
        fg = AppColors.onSurfaceVariant;
        icon = Icons.lock_outline_rounded;
        label = s == 'closed' ? 'Closed' : (s == 'penuh' ? 'Penuh' : 'Ditutup');
        break;
      case 'menunggu':
      case 'pending':
        bg = AppColors.secondary;
        fg = const Color(0xFF2A1C00);
        icon = Icons.schedule_rounded;
        label = 'Menunggu';
        break;
      case 'diterima':
      case 'accepted':
        bg = AppColors.primaryContainer;
        fg = AppColors.primary;
        icon = Icons.check_circle_rounded;
        label = 'Diterima';
        break;
      case 'ditolak':
      case 'rejected':
        bg = AppColors.statusDangerBg;
        fg = AppColors.statusDangerText;
        icon = Icons.cancel_rounded;
        label = 'Ditolak';
        break;
      case 'terpenuhi':
        bg = AppColors.primaryContainer;
        fg = AppColors.primary;
        label = 'Terpenuhi';
        break;
    }

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 8 : 10,
        vertical: compact ? 3 : 4,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(9999),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.08),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: compact ? 11 : 13, color: fg),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: AppTextStyles.labelSm.copyWith(
              color: fg,
              fontSize: compact ? 10 : 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
