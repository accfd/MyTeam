import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';

/// Badge kategori kegiatan (Lomba, Penelitian, Proyek, Lainnya) — MyTeam Claymorphism
class TeamCategoryBadge extends StatelessWidget {
  final String kategori;
  final bool compact;

  const TeamCategoryBadge({
    super.key,
    required this.kategori,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final normalized = kategori.trim();
    final Color bg;
    final Color fg;

    switch (normalized.toLowerCase()) {
      case 'lomba':
        bg = AppColors.tertiaryContainer;
        fg = AppColors.onTertiaryContainer;
        break;
      case 'penelitian':
      case 'riset':
        bg = AppColors.primaryContainer;
        fg = AppColors.primary;
        break;
      case 'proyek':
        bg = AppColors.secondaryContainer;
        fg = AppColors.onSecondaryContainer;
        break;
      default:
        bg = AppColors.surfaceVariant;
        fg = AppColors.onSurfaceVariant;
    }

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 8 : 11,
        vertical: compact ? 3 : 4,
      ),
      decoration: BoxDecoration(
        color: bg,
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
        normalized.isEmpty ? 'Lainnya' : normalized,
        style: AppTextStyles.labelSm.copyWith(
          color: fg,
          fontSize: compact ? 10 : 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
