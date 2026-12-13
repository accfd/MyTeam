import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import 'clay_widgets.dart';

/// Shows a Claymorphism confirmation dialog with an optional `catatan_respon`
/// text field (up to 300 characters).
///
/// Returns `null` when dismissed or cancelled, and returns the trimmed note
/// string (possibly empty) when confirmed.
Future<String?> showClayDecisionNoteDialog({
  required BuildContext context,
  required bool isAccept,
  required IconData icon,
  required String title,
  required String subtitle,
  required String noteLabel,
  required String noteHint,
  required String confirmLabel,
  double badgeSize = 64,
  bool withHalo = false,
  Widget? extraContent,
}) {
  return showGeneralDialog<String?>(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Tutup dialog konfirmasi',
    barrierColor: AppColors.onSurface.withValues(alpha: 0.35),
    transitionDuration: const Duration(milliseconds: 240),
    transitionBuilder: (context, animation, _, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
      );
      return FadeTransition(
        opacity: animation,
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.94, end: 1.0).animate(curved),
          child: child,
        ),
      );
    },
    pageBuilder: (ctx, _, _) => _ClayDecisionNoteDialog(
      isAccept: isAccept,
      icon: icon,
      title: title,
      subtitle: subtitle,
      noteLabel: noteLabel,
      noteHint: noteHint,
      confirmLabel: confirmLabel,
      badgeSize: badgeSize,
      withHalo: withHalo,
      extraContent: extraContent,
    ),
  );
}

class _ClayDecisionNoteDialog extends StatefulWidget {
  const _ClayDecisionNoteDialog({
    required this.isAccept,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.noteLabel,
    required this.noteHint,
    required this.confirmLabel,
    required this.badgeSize,
    required this.withHalo,
    this.extraContent,
  });

  final bool isAccept;
  final IconData icon;
  final String title;
  final String subtitle;
  final String noteLabel;
  final String noteHint;
  final String confirmLabel;
  final double badgeSize;
  final bool withHalo;
  final Widget? extraContent;

  @override
  State<_ClayDecisionNoteDialog> createState() =>
      _ClayDecisionNoteDialogState();
}

class _ClayDecisionNoteDialogState extends State<_ClayDecisionNoteDialog> {
  final TextEditingController _noteController = TextEditingController();

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final badge = Clay3DBadgeIcon(
      icon: widget.icon,
      isDanger: !widget.isAccept,
      size: widget.badgeSize,
    );

    return AnimatedPadding(
      padding: MediaQuery.viewInsetsOf(context) +
          const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOutCubic,
      child: Center(
        child: Material(
          color: Colors.transparent,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 380),
            child: SingleChildScrollView(
              child: ClayCard(
                borderRadius: 28,
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (widget.withHalo)
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: widget.isAccept
                              ? AppColors.primaryContainer
                                  .withValues(alpha: 0.6)
                              : AppColors.error.withValues(alpha: 0.2),
                        ),
                        child: badge,
                      )
                    else
                      badge,
                    const SizedBox(height: 16),
                    Text(
                      widget.title,
                      style: AppTextStyles.headlineMd,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      widget.subtitle,
                      style: AppTextStyles.bodyMd.copyWith(
                        color: AppColors.onSurfaceVariant,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    if (widget.extraContent != null) ...[
                      const SizedBox(height: 14),
                      widget.extraContent!,
                    ],
                    const SizedBox(height: 16),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        widget.noteLabel,
                        style: AppTextStyles.labelLg.copyWith(
                          color: AppColors.onSurfaceVariant,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    ClayInsetBox(
                      borderRadius: 18,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                      child: TextField(
                        controller: _noteController,
                        minLines: 2,
                        maxLines: 3,
                        maxLength: 300,
                        textCapitalization: TextCapitalization.sentences,
                        style: AppTextStyles.bodyMd.copyWith(
                          color: AppColors.onSurface,
                        ),
                        decoration: InputDecoration(
                          hintText: widget.noteHint,
                          hintStyle: AppTextStyles.bodySm.copyWith(
                            color: AppColors.onSurfaceVariant
                                .withValues(alpha: 0.75),
                          ),
                          border: InputBorder.none,
                          isDense: true,
                          contentPadding: EdgeInsets.zero,
                          counterStyle: AppTextStyles.bodySm.copyWith(
                            fontSize: 11,
                            color: AppColors.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        Expanded(
                          child: ClayButton(
                            label: 'Batal',
                            variant: ClayButtonVariant.secondary,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 18,
                              vertical: 13,
                            ),
                            onPressed: () => Navigator.pop(context),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ClayButton(
                            label: widget.confirmLabel,
                            variant: widget.isAccept
                                ? ClayButtonVariant.primary
                                : ClayButtonVariant.danger,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 18,
                              vertical: 13,
                            ),
                            onPressed: () => Navigator.pop(
                              context,
                              _noteController.text.trim(),
                            ),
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
      ),
    );
  }
}
