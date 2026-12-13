import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/clay_widgets.dart';
import '../../../config/app_config.dart';
import '../../../data/model/team_model.dart';
import 'team_category_badge.dart';

class TeamCard extends StatelessWidget {
  final TeamModel team;
  final VoidCallback onTap;
  final VoidCallback? onDelete;
  final VoidCallback? onEdit;
  final bool isHighlighted;

  const TeamCard({
    super.key,
    required this.team,
    required this.onTap,
    this.onDelete,
    this.onEdit,
    this.isHighlighted = false,
  });

  String _resolveImageUrl(String pathFile) {
    if (pathFile.startsWith('http://') || pathFile.startsWith('https://')) {
      return pathFile;
    }
    final rootUrl = AppConfig.baseUrl.replaceAll('/api/v1', '');
    String cleaned = pathFile.replaceAll(r'\', '/');
    if (cleaned.startsWith('/')) cleaned = cleaned.substring(1);
    if (!cleaned.startsWith('storage/')) cleaned = 'storage/$cleaned';
    return '$rootUrl/$cleaned';
  }

  Widget _buildPosterThumbnail({double size = 64}) {
    DokumenPendukungModel? posterDoc;
    for (final d in team.dokumenPendukung.reversed) {
      final name = d.namaFile.toLowerCase();
      final p = d.pathFile.toLowerCase();
      if (d.jenisDokumen == 'poster' ||
          name.endsWith('.jpg') ||
          name.endsWith('.jpeg') ||
          name.endsWith('.png') ||
          name.endsWith('.webp') ||
          p.endsWith('.jpg') ||
          p.endsWith('.jpeg') ||
          p.endsWith('.png') ||
          p.endsWith('.webp')) {
        posterDoc = d;
        break;
      }
    }

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.08),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: posterDoc != null
          ? Image.network(
              _resolveImageUrl(posterDoc.pathFile),
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => Image.asset(
                'assets/images/default_poster.png',
                fit: BoxFit.cover,
              ),
            )
          : Image.asset(
              'assets/images/default_poster.png',
              fit: BoxFit.cover,
            ),
    );
  }

  Widget _buildRightBadge() {
    if (team.isOwner && team.pendingApplicationsCount > 0) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
        decoration: BoxDecoration(
          color: AppColors.secondary,
          borderRadius: BorderRadius.circular(9999),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withValues(alpha: 0.08),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Text(
          '${team.pendingApplicationsCount} Pelamar',
          style: AppTextStyles.labelSm.copyWith(
            color: const Color(0xFF2A1C00),
            fontWeight: FontWeight.w600,
          ),
        ),
      );
    }

    final isTerpenuhi = team.statusTim.toLowerCase() == 'ditutup' ||
        team.statusTim.toLowerCase() == 'closed';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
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
        isTerpenuhi
            ? 'Terpenuhi'
            : (team.isOwner ? 'Pemilik' : 'Anggota'),
        style: AppTextStyles.labelSm.copyWith(
          color: AppColors.primary,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildPopupMenu(BuildContext context) {
    return PopupMenuButton<String>(
      padding: EdgeInsets.zero,
      tooltip: 'Opsi Tim',
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      elevation: 6,
      color: AppColors.surfaceCard,
      onSelected: (value) {
        if (value == 'edit' && onEdit != null) onEdit!();
        if (value == 'delete' && onDelete != null) onDelete!();
      },
      itemBuilder: (context) => [
        if (onEdit != null)
          PopupMenuItem<String>(
            value: 'edit',
            height: 44,
            child: Row(
              children: [
                const Icon(Icons.edit_outlined, size: 18, color: AppColors.primary),
                const SizedBox(width: 10),
                Text('Ubah Tim', style: AppTextStyles.labelMd),
              ],
            ),
          ),
        if (onEdit != null && onDelete != null) const PopupMenuDivider(height: 1),
        if (onDelete != null)
          PopupMenuItem<String>(
            value: 'delete',
            height: 44,
            child: Row(
              children: [
                const Icon(
                  Icons.delete_outline_rounded,
                  size: 18,
                  color: AppColors.statusDangerText,
                ),
                const SizedBox(width: 10),
                Text(
                  'Hapus Tim',
                  style: AppTextStyles.labelMd.copyWith(
                    color: AppColors.statusDangerText,
                  ),
                ),
              ],
            ),
          ),
      ],
      child: const Padding(
        padding: EdgeInsets.all(4),
        child: Icon(
          Icons.more_horiz_rounded,
          size: 20,
          color: AppColors.onSurfaceVariant,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final totalKebutuhan = team.kebutuhanTim.fold<int>(
      0,
      (sum, item) => sum + item.jumlahAnggotaDibutuhkan,
    );
    final totalKapasitas = totalKebutuhan > 0
        ? team.anggotaTim.length + totalKebutuhan
        : team.anggotaTim.length;
    final anggotaText = totalKapasitas > team.anggotaTim.length
        ? '${team.anggotaTim.length}/$totalKapasitas anggota'
        : '${team.anggotaTim.length} anggota';

    return LayoutBuilder(
      builder: (context, constraints) {
        final isCompact = constraints.maxWidth < 220;
        return ClayCard(
          onTap: onTap,
          padding: EdgeInsets.all(isCompact ? 10 : 16),
          borderRadius: isCompact ? 22 : 28,
          borderColor: isHighlighted ? AppColors.primary : null,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (isCompact) ...[
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildPosterThumbnail(size: 42),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            team.namaTim,
                            style: AppTextStyles.labelLg,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            team.namaKegiatan,
                            style: AppTextStyles.bodyMd.copyWith(
                              fontSize: 11.5,
                              color: AppColors.onSurfaceVariant,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    TeamCategoryBadge(
                      kategori: team.kategoriKegiatan,
                      compact: true,
                    ),
                    _buildRightBadge(),
                    if (team.isOwner && team.pendingApplicationsCount > 0)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primaryContainer,
                          borderRadius: BorderRadius.circular(9999),
                        ),
                        child: Text(
                          'Pemilik',
                          style: AppTextStyles.labelSm.copyWith(
                            color: AppColors.primary,
                            fontSize: 10,
                          ),
                        ),
                      ),
                  ],
                ),
              ] else
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildPosterThumbnail(size: 64),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Wrap(
                            spacing: 6,
                            runSpacing: 4,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              TeamCategoryBadge(kategori: team.kategoriKegiatan),
                              _buildRightBadge(),
                              if (team.isOwner &&
                                  team.pendingApplicationsCount > 0)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.primaryContainer,
                                    borderRadius: BorderRadius.circular(9999),
                                  ),
                                  child: Text(
                                    'Pemilik',
                                    style: AppTextStyles.labelSm.copyWith(
                                      color: AppColors.primary,
                                      fontSize: 10,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            team.namaTim,
                            style: AppTextStyles.titleMd,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            team.namaKegiatan,
                            style: AppTextStyles.bodyMd.copyWith(
                              color: AppColors.onSurfaceVariant,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              SizedBox(height: isCompact ? 8 : 12),
              Container(
                padding: EdgeInsets.only(top: isCompact ? 6 : 10),
                decoration: const BoxDecoration(
                  border: Border(
                    top: BorderSide(color: AppColors.outlineVariant, width: 1),
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.groups_rounded,
                      size: 18,
                      color: AppColors.primary,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        anggotaText,
                        style: AppTextStyles.labelSm.copyWith(
                          color: AppColors.onSurfaceVariant,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (team.isOwner && (onEdit != null || onDelete != null)) ...[
                      _buildPopupMenu(context),
                      const SizedBox(width: 4),
                    ],
                    const Icon(
                      Icons.chevron_right_rounded,
                      size: 20,
                      color: AppColors.primary,
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
