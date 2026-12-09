import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/clay_widgets.dart';
import '../../../data/services/team_draft_service.dart';
import 'team_category_badge.dart';

/// Bottom sheet modal daftar draf pembuatan tim — Stitch "MyTeam — Daftar Draf Tim"
class TeamDraftsModal extends StatefulWidget {
  final String? activeDraftId;

  const TeamDraftsModal({super.key, this.activeDraftId});

  static Future<TeamDraftModel?> show(
    BuildContext context, {
    String? activeDraftId,
  }) {
    return showModalBottomSheet<TeamDraftModel>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: AppColors.onSurface.withValues(alpha: 0.5),
      builder: (_) => TeamDraftsModal(activeDraftId: activeDraftId),
    );
  }

  @override
  State<TeamDraftsModal> createState() => _TeamDraftsModalState();
}

class _TeamDraftsModalState extends State<TeamDraftsModal> {
  List<TeamDraftModel> _drafts = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadDrafts();
  }

  Future<void> _loadDrafts() async {
    setState(() => _isLoading = true);
    final list = await TeamDraftService.getAllDrafts();
    if (mounted) {
      setState(() {
        _drafts = list;
        _isLoading = false;
      });
    }
  }

  Future<void> _deleteDraft(String idDraft) async {
    await TeamDraftService.deleteDraft(idDraft);
    _loadDrafts();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Draf berhasil dihapus.'),
          behavior: SnackBarBehavior.floating,
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  Future<void> _clearAll() async {
    final confirmed = await showDialog<bool>(
      context: context,
      barrierColor: AppColors.onSurface.withValues(alpha: 0.45),
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 24),
        child: ClayCard(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Clay3DBadgeIcon(
                icon: Icons.delete_sweep_rounded,
                isDanger: true,
                size: 64,
              ),
              const SizedBox(height: 16),
              Text(
                'Hapus Semua Draf?',
                style: AppTextStyles.headlineMd,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                'Seluruh draf pembuatan tim yang tersimpan di perangkat ini akan dihapus permanen.',
                style: AppTextStyles.bodyMd.copyWith(
                  color: AppColors.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: ClayButton(
                      label: 'Batal',
                      variant: ClayButtonVariant.secondary,
                      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                      onPressed: () => Navigator.pop(ctx, false),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ClayButton(
                      label: 'Hapus Semua',
                      variant: ClayButtonVariant.danger,
                      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                      onPressed: () => Navigator.pop(ctx, true),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );

    if (confirmed == true) {
      await TeamDraftService.clearAllDrafts();
      _loadDrafts();
    }
  }

  String _formatTime(DateTime dt) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
      'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
    ];
    final h = dt.hour.toString().padLeft(2, '0');
    final min = dt.minute.toString().padLeft(2, '0');
    return 'Disimpan ${dt.day} ${months[dt.month - 1]} ${dt.year}, $h:$min';
  }

  @override
  Widget build(BuildContext context) {
    final maxHeight = MediaQuery.of(context).size.height * 0.85;

    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: maxHeight),
      child: ClayBottomSheetContainer(
        padding: EdgeInsets.fromLTRB(
          20,
          12,
          20,
          MediaQuery.of(context).padding.bottom + 20,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Modal Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Daftar Draf Tim', style: AppTextStyles.headlineMd),
                if (!_isLoading && _drafts.isNotEmpty)
                  TextButton(
                    onPressed: _clearAll,
                    child: Text(
                      'Hapus Semua',
                      style: AppTextStyles.labelMd.copyWith(
                        color: AppColors.onError,
                      ),
                    ),
                  )
                else
                  ClayIconButton(
                    icon: Icons.close_rounded,
                    size: 36,
                    iconSize: 18,
                    onPressed: () => Navigator.pop(context),
                  ),
              ],
            ),
            const SizedBox(height: 12),

            if (_isLoading)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 48),
                child: CircularProgressIndicator(color: AppColors.primary),
              )
            else if (_drafts.isEmpty)
              _buildEmptyState()
            else
              Flexible(child: _buildDraftsList()),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: const BoxDecoration(
              color: AppColors.primaryContainer,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.drafts_outlined,
              size: 36,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: 16),
          Text('Belum Ada Draf Tersimpan', style: AppTextStyles.titleMd),
          const SizedBox(height: 6),
          Text(
            'Saat Anda mengisi formulir Buat Tim, ketuk "Simpan Draf" untuk menyimpan progres Anda di sini.',
            style: AppTextStyles.bodyMd.copyWith(
              color: AppColors.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          ClayButton(
            label: 'Tutup',
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }

  Widget _buildDraftsList() {
    return ListView.separated(
      shrinkWrap: true,
      itemCount: _drafts.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, i) {
        final d = _drafts[i];
        final isActive = d.idDraft == widget.activeDraftId;
        final isUntitled = d.namaTim.trim().isEmpty;

        return Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () => Navigator.pop(context, d),
            borderRadius: BorderRadius.circular(24),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surfaceCard,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: isActive
                      ? AppColors.primary.withValues(alpha: 0.35)
                      : AppColors.outlineVariant,
                  width: isActive ? 2 : 1,
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.06),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Wrap(
                          spacing: 6,
                          runSpacing: 4,
                          children: [
                            TeamCategoryBadge(kategori: d.kategoriKegiatan),
                            if (isActive)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.primaryContainer,
                                  borderRadius: BorderRadius.circular(9999),
                                ),
                                child: Text(
                                  'Aktif',
                                  style: AppTextStyles.labelSm.copyWith(
                                    color: AppColors.primary,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          isUntitled ? 'Tanpa Nama' : d.namaTim,
                          style: AppTextStyles.titleMd.copyWith(
                            color: isUntitled
                                ? AppColors.onSurfaceVariant
                                : AppColors.onSurface,
                            fontStyle:
                                isUntitled ? FontStyle.italic : FontStyle.normal,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          d.namaKegiatan.isEmpty
                              ? 'Belum ada nama kegiatan'
                              : d.namaKegiatan,
                          style: AppTextStyles.bodyMd.copyWith(
                            color: AppColors.onSurfaceVariant,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            const Icon(
                              Icons.schedule_rounded,
                              size: 14,
                              color: AppColors.onSurfaceVariant,
                            ),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                _formatTime(d.savedAt),
                                style: AppTextStyles.labelSm.copyWith(
                                  color: AppColors.onSurfaceVariant,
                                  fontWeight: FontWeight.w400,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  ClayIconButton(
                    icon: Icons.delete_outline_rounded,
                    iconColor: AppColors.onError,
                    size: 36,
                    iconSize: 18,
                    tooltip: 'Hapus draf',
                    onPressed: () => _deleteDraft(d.idDraft),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
