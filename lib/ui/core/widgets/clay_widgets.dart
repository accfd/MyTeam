import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

/// Latar belakang kanvas gradasi lembut khas MyTeam Claymorphism (#EFF3F9 -> #E3E9F4).
class ClayBackground extends StatelessWidget {
  final Widget child;
  const ClayBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Container(
        decoration: const BoxDecoration(gradient: AppColors.canvasGradient),
        child: child,
      ),
    );
  }
}

/// Container Claymorphism elevated card (`.clay-card`) dengan shadow luar lembut
/// dan highlight putih di sisi atas-kiri.
class ClayCard extends StatefulWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final double borderRadius;
  final VoidCallback? onTap;
  final Gradient? gradient;
  final Color? borderColor;
  final List<BoxShadow>? customShadows;

  const ClayCard({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.borderRadius = 28,
    this.onTap,
    this.gradient,
    this.borderColor,
    this.customShadows,
  });

  @override
  State<ClayCard> createState() => _ClayCardState();
}

class _ClayCardState extends State<ClayCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final card = AnimatedScale(
      scale: (widget.onTap != null && _pressed) ? 0.97 : 1.0,
      duration: const Duration(milliseconds: 120),
      curve: Curves.easeOut,
      child: Container(
        margin: widget.margin,
        decoration: BoxDecoration(
          gradient: widget.gradient ?? AppColors.cardGradient,
          borderRadius: BorderRadius.circular(widget.borderRadius),
          border: Border.all(
            color: widget.borderColor ?? Colors.white.withValues(alpha: 0.90),
            width: 1.5,
          ),
          boxShadow: widget.customShadows ??
              [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.12),
                  blurRadius: 24,
                  spreadRadius: -4,
                  offset: const Offset(0, 12),
                ),
                BoxShadow(
                  color: Colors.white.withValues(alpha: 0.95),
                  blurRadius: 8,
                  offset: const Offset(-2, -2),
                ),
              ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(widget.borderRadius - 1),
          child: CustomPaint(
            painter: _ClayInnerHighlightPainter(
              radius: widget.borderRadius - 1,
              isInset: false,
            ),
            child: Padding(
              padding: widget.padding ?? const EdgeInsets.all(16),
              child: widget.child,
            ),
          ),
        ),
      ),
    );

    if (widget.onTap == null) return card;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) => setState(() => _pressed = false),
      onTapCancel: () => setState(() => _pressed = false),
      onTap: widget.onTap,
      child: card,
    );
  }
}

/// Container cekung (`.clay-inset` / `.clay-input`) untuk input atau blok info terbenam.
class ClayInsetBox extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final double borderRadius;
  final bool isFocused;

  const ClayInsetBox({
    super.key,
    required this.child,
    this.padding,
    this.borderRadius = 20,
    this.isFocused = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: AppColors.insetGradient,
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(
          color: isFocused
              ? AppColors.primary.withValues(alpha: 0.45)
              : Colors.white.withValues(alpha: 0.80),
          width: isFocused ? 1.5 : 1.0,
        ),
        boxShadow: isFocused
            ? [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.14),
                  blurRadius: 8,
                  spreadRadius: 1,
                ),
              ]
            : null,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius - 1),
        child: CustomPaint(
          painter: _ClayInnerHighlightPainter(
            radius: borderRadius - 1,
            isInset: true,
          ),
          child: Padding(
            padding: padding ??
                const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: child,
          ),
        ),
      ),
    );
  }
}

/// Field input form bergaya `.clay-input` yang mendukung validasi form penuh
/// dengan tampilan pesan error presisi di bawah kotak input (tidak terpotong sudut).
class ClayTextField extends StatefulWidget {
  final TextEditingController? controller;
  final String? label;
  final String? hint;
  final String? errorText;
  final IconData? prefixIcon;
  final Widget? suffixIcon;
  final bool obscureText;
  final bool readOnly;
  final int maxLines;
  final int? maxLength;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final String? Function(String?)? validator;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final VoidCallback? onTap;
  final bool enabled;

  const ClayTextField({
    super.key,
    this.controller,
    this.label,
    this.hint,
    this.errorText,
    this.prefixIcon,
    this.suffixIcon,
    this.obscureText = false,
    this.readOnly = false,
    this.maxLines = 1,
    this.maxLength,
    this.keyboardType,
    this.textInputAction,
    this.validator,
    this.onChanged,
    this.onSubmitted,
    this.onTap,
    this.enabled = true,
  });

  @override
  State<ClayTextField> createState() => _ClayTextFieldState();
}

class _ClayTextFieldState extends State<ClayTextField> {
  final FocusNode _focusNode = FocusNode();
  bool _focused = false;

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(() {
      if (mounted) setState(() => _focused = _focusNode.hasFocus);
    });
  }

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FormField<String>(
      initialValue: widget.controller?.text ?? '',
      validator: widget.validator == null
          ? null
          : (value) => widget.validator!(widget.controller?.text ?? value),
      builder: (fieldState) {
        final effectiveError = widget.errorText ?? fieldState.errorText;
        final hasError =
            effectiveError != null && effectiveError.trim().isNotEmpty;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (widget.label != null && widget.label!.isNotEmpty) ...[
              Text(
                widget.label!,
                style: AppTextStyles.labelMd.copyWith(
                  color: AppColors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 6),
            ],
            Container(
              decoration: BoxDecoration(
                gradient: AppColors.insetGradient,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: hasError
                      ? AppColors.error.withValues(alpha: 0.9)
                      : (_focused
                          ? AppColors.primary.withValues(alpha: 0.5)
                          : Colors.white.withValues(alpha: 0.78)),
                  width: (hasError || _focused) ? 1.5 : 1,
                ),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(19),
                child: CustomPaint(
                  painter: _ClayInnerHighlightPainter(radius: 19, isInset: true),
                  child: TextField(
                    focusNode: _focusNode,
                    controller: widget.controller,
                    obscureText: widget.obscureText,
                    readOnly: widget.readOnly,
                    enabled: widget.enabled,
                    maxLines: widget.maxLines,
                    maxLength: widget.maxLength,
                    keyboardType: widget.keyboardType,
                    textInputAction: widget.textInputAction,
                    onChanged: (val) {
                      fieldState.didChange(val);
                      widget.onChanged?.call(val);
                    },
                    onSubmitted: widget.onSubmitted,
                    onTap: widget.onTap,
                    style: AppTextStyles.bodyMd.copyWith(
                      color: widget.readOnly
                          ? AppColors.onSurfaceVariant
                          : AppColors.onSurface,
                      fontWeight:
                          widget.readOnly ? FontWeight.w500 : FontWeight.w400,
                    ),
                    decoration: InputDecoration(
                      hintText: widget.hint,
                      hintStyle: AppTextStyles.bodyMd.copyWith(
                        color: AppColors.textMuted,
                      ),
                      filled: false,
                      isDense: false,
                      counterText: widget.maxLength != null ? '' : null,
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: widget.prefixIcon != null ? 8 : 16,
                        vertical: 14,
                      ),
                      prefixIcon: widget.prefixIcon != null
                          ? Icon(
                              widget.prefixIcon,
                              size: 20,
                              color: hasError
                                  ? AppColors.statusDangerText
                                  : (_focused
                                      ? AppColors.primary
                                      : AppColors.onSurfaceVariant),
                            )
                          : null,
                      suffixIcon: widget.suffixIcon,
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      errorBorder: InputBorder.none,
                      focusedErrorBorder: InputBorder.none,
                      disabledBorder: InputBorder.none,
                    ),
                  ),
                ),
              ),
            ),
            if (hasError)
              Padding(
                padding: const EdgeInsets.fromLTRB(6, 6, 6, 0),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Padding(
                      padding: EdgeInsets.only(top: 1.5),
                      child: Icon(
                        Icons.error_outline_rounded,
                        size: 14,
                        color: AppColors.statusDangerText,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        effectiveError,
                        style: AppTextStyles.labelSm.copyWith(
                          color: AppColors.statusDangerText,
                          fontWeight: FontWeight.w500,
                          height: 1.35,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }
}

enum ClayButtonVariant { primary, secondary, danger }

/// Tombol pil 3D Claymorphism (`.clay-btn-primary`, `.clay-btn-secondary`, `.clay-btn-danger`).
class ClayButton extends StatefulWidget {
  final String label;
  final VoidCallback? onPressed;
  final ClayButtonVariant variant;
  final IconData? icon;
  final bool isLoading;
  final EdgeInsetsGeometry? padding;
  final double? fontSize;
  final bool expanded;

  const ClayButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = ClayButtonVariant.primary,
    this.icon,
    this.isLoading = false,
    this.padding,
    this.fontSize,
    this.expanded = true,
  });

  @override
  State<ClayButton> createState() => _ClayButtonState();
}

class _ClayButtonState extends State<ClayButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final disabled = widget.onPressed == null || widget.isLoading;

    final Gradient gradient;
    final List<BoxShadow> shadows;
    final Color fgColor;
    final Border? border;

    switch (widget.variant) {
      case ClayButtonVariant.primary:
        gradient = AppColors.primaryButtonGradient;
        fgColor = Colors.white;
        border = null;
        shadows = [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: disabled ? 0.16 : 0.36),
            blurRadius: 22,
            spreadRadius: -4,
            offset: const Offset(0, 10),
          ),
        ];
        break;
      case ClayButtonVariant.danger:
        gradient = AppColors.dangerButtonGradient;
        fgColor = Colors.white;
        border = null;
        shadows = [
          BoxShadow(
            color: AppColors.dangerEnd.withValues(alpha: disabled ? 0.16 : 0.34),
            blurRadius: 22,
            spreadRadius: -4,
            offset: const Offset(0, 10),
          ),
        ];
        break;
      case ClayButtonVariant.secondary:
        gradient = AppColors.cardGradient;
        fgColor = AppColors.onSurface;
        border = Border.all(
          color: Colors.white.withValues(alpha: 0.92),
          width: 1.5,
        );
        shadows = [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.12),
            blurRadius: 18,
            spreadRadius: -4,
            offset: const Offset(0, 8),
          ),
        ];
        break;
    }

    final content = AnimatedScale(
      scale: (!disabled && _pressed) ? 0.97 : 1.0,
      duration: const Duration(milliseconds: 120),
      curve: Curves.easeOut,
      child: Opacity(
        opacity: disabled ? 0.58 : 1.0,
        child: Container(
          width: widget.expanded ? double.infinity : null,
          padding: widget.padding ??
              const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
          decoration: BoxDecoration(
            gradient: gradient,
            borderRadius: BorderRadius.circular(999),
            border: border,
            boxShadow: shadows,
          ),
          child: Row(
            mainAxisSize: widget.expanded ? MainAxisSize.max : MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (widget.isLoading) ...[
                SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.2,
                    color: fgColor,
                  ),
                ),
                const SizedBox(width: 10),
              ] else if (widget.icon != null) ...[
                Icon(widget.icon, size: 18, color: fgColor),
                const SizedBox(width: 8),
              ],
              Flexible(
                child: Text(
                  widget.label,
                  style: AppTextStyles.labelLg.copyWith(
                    color: fgColor,
                    fontSize: widget.fontSize ?? 15,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: disabled ? null : (_) => setState(() => _pressed = true),
      onTapUp: disabled ? null : (_) => setState(() => _pressed = false),
      onTapCancel: disabled ? null : () => setState(() => _pressed = false),
      onTap: disabled ? null : widget.onPressed,
      child: content,
    );
  }
}

/// Tombol ikon bulat clay (`.clay-btn-secondary` / `.clay-btn-primary` circular).
class ClayIconButton extends StatefulWidget {
  final IconData icon;
  final VoidCallback? onPressed;
  final bool isPrimary;
  final double size;
  final double iconSize;
  final Color? iconColor;
  final String? tooltip;
  final int badgeCount;

  const ClayIconButton({
    super.key,
    required this.icon,
    required this.onPressed,
    this.isPrimary = false,
    this.size = 40,
    this.iconSize = 20,
    this.iconColor,
    this.tooltip,
    this.badgeCount = 0,
  });

  @override
  State<ClayIconButton> createState() => _ClayIconButtonState();
}

class _ClayIconButtonState extends State<ClayIconButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final btn = AnimatedScale(
      scale: (widget.onPressed != null && _pressed) ? 0.94 : 1.0,
      duration: const Duration(milliseconds: 120),
      curve: Curves.easeOut,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: widget.size,
            height: widget.size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: widget.isPrimary
                  ? AppColors.primaryButtonGradient
                  : AppColors.cardGradient,
              border: widget.isPrimary
                  ? null
                  : Border.all(
                      color: Colors.white.withValues(alpha: 0.92),
                      width: 1.5,
                    ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withValues(
                    alpha: widget.isPrimary ? 0.34 : 0.12,
                  ),
                  blurRadius: 16,
                  spreadRadius: -4,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Icon(
              widget.icon,
              size: widget.iconSize,
              color: widget.iconColor ??
                  (widget.isPrimary ? Colors.white : AppColors.onSurface),
            ),
          ),
          if (widget.badgeCount > 0)
            Positioned(
              top: -2,
              right: -2,
              child: Container(
                constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
                padding: const EdgeInsets.symmetric(horizontal: 4),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.dangerStart,
                  borderRadius: BorderRadius.circular(99),
                  border: Border.all(color: Colors.white, width: 1.5),
                ),
                child: Text(
                  widget.badgeCount > 99 ? '99+' : '${widget.badgeCount}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 8.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
        ],
      ),
    );

    final interactive = GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: widget.onPressed == null
          ? null
          : (_) => setState(() => _pressed = true),
      onTapUp: widget.onPressed == null
          ? null
          : (_) => setState(() => _pressed = false),
      onTapCancel: widget.onPressed == null
          ? null
          : () => setState(() => _pressed = false),
      onTap: widget.onPressed,
      child: btn,
    );

    if (widget.tooltip != null) {
      return Tooltip(message: widget.tooltip!, child: interactive);
    }
    return interactive;
  }
}

/// Chip pil clay (`.clay-chip`).
class ClayChip extends StatelessWidget {
  final String label;
  final Color? backgroundColor;
  final Color? textColor;
  final IconData? icon;
  final VoidCallback? onTap;
  final VoidCallback? onDelete;
  final bool selected;
  final EdgeInsetsGeometry? padding;

  const ClayChip({
    super.key,
    required this.label,
    this.backgroundColor,
    this.textColor,
    this.icon,
    this.onTap,
    this.onDelete,
    this.selected = false,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    final bg = selected
        ? AppColors.primary
        : (backgroundColor ?? AppColors.surfaceVariant);
    final fg = selected
        ? Colors.white
        : (textColor ?? AppColors.onSurfaceVariant);

    final widgetChild = Container(
      padding:
          padding ?? const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
      decoration: BoxDecoration(
        color: selected ? null : bg,
        gradient: selected ? AppColors.primaryButtonGradient : null,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: selected
              ? Colors.transparent
              : Colors.white.withValues(alpha: 0.85),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: selected ? 0.25 : 0.08),
            blurRadius: 10,
            spreadRadius: -2,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 13, color: fg),
            const SizedBox(width: 4),
          ],
          Flexible(
            child: Text(
              label,
              style: AppTextStyles.labelSm.copyWith(
                color: fg,
                fontWeight: FontWeight.w600,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (onDelete != null) ...[
            const SizedBox(width: 4),
            GestureDetector(
              onTap: onDelete,
              child: Icon(Icons.close_rounded, size: 13, color: fg),
            ),
          ],
        ],
      ),
    );

    if (onTap == null) return widgetChild;
    return GestureDetector(onTap: onTap, child: widgetChild);
  }
}

/// Floating rounded pill bottom navigation bar (`.clay-nav`) mengikuti Stitch.
class ClayFloatingNavBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;
  final int statusBadgeCount;

  const ClayFloatingNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
    this.statusBadgeCount = 0,
  });

  static const _items = [
    (Icons.home_outlined, Icons.home_rounded, 'Beranda'),
    (Icons.person_search_outlined, Icons.person_search_rounded, 'Talenta'),
    (Icons.groups_outlined, Icons.groups_rounded, 'MyTeam'),
    (Icons.assignment_outlined, Icons.assignment_rounded, 'Status'),
    (Icons.person_outline_rounded, Icons.person_rounded, 'Profil'),
  ];

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        child: Center(
          heightFactor: 1.0,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
              decoration: BoxDecoration(
                gradient: AppColors.cardGradient,
                borderRadius: BorderRadius.circular(28),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.94),
                  width: 1.5,
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.18),
                    blurRadius: 32,
                    spreadRadius: -6,
                    offset: const Offset(0, 14),
                  ),
                ],
              ),
              child: Row(
                children: List.generate(_items.length, (i) {
                  final item = _items[i];
                  final active = currentIndex == i;
                  return Expanded(
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => onTap(i),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 3),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 160),
                              width: 20,
                              height: 4,
                              margin: const EdgeInsets.only(bottom: 3),
                              decoration: BoxDecoration(
                                color: active
                                    ? AppColors.primary
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(99),
                              ),
                            ),
                            Stack(
                              clipBehavior: Clip.none,
                              children: [
                                Icon(
                                  active ? item.$2 : item.$1,
                                  size: 22,
                                  color: active
                                      ? AppColors.primary
                                      : AppColors.onSurfaceVariant,
                                ),
                                if (i == 3 && statusBadgeCount > 0)
                                  Positioned(
                                    top: -3,
                                    right: -6,
                                    child: Container(
                                      width: 8,
                                      height: 8,
                                      decoration: BoxDecoration(
                                        color: AppColors.dangerStart,
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: Colors.white,
                                          width: 1.2,
                                        ),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 2),
                            Text(
                              item.$3,
                              style: AppTextStyles.labelSm.copyWith(
                                fontSize: 10.5,
                                fontWeight:
                                    active ? FontWeight.w700 : FontWeight.w500,
                                color: active
                                    ? AppColors.primary
                                    : AppColors.onSurfaceVariant,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Header sub-halaman Stitch: tombol kembali bulat putih + judul + aksi kanan opsional.
class ClaySubPageHeader extends StatelessWidget {
  final String title;
  final VoidCallback? onBack;
  final List<Widget>? actions;

  const ClaySubPageHeader({
    super.key,
    required this.title,
    this.onBack,
    this.actions,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
      child: Row(
        children: [
          ClayIconButton(
            icon: Icons.arrow_back_rounded,
            size: 42,
            iconSize: 20,
            tooltip: 'Kembali',
            onPressed: onBack ?? () => Navigator.of(context).maybePop(),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              title,
              style: AppTextStyles.headlineMd,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          ...?actions,
        ],
      ),
    );
  }
}

/// Container Modal Bottom Sheet (`.clay-sheet`) mengikuti Stitch.
class ClayBottomSheetContainer extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;

  const ClayBottomSheetContainer({
    super.key,
    required this.child,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Colors.white, AppColors.surfaceCard],
        ),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        border: Border(
          top: BorderSide(color: Colors.white.withValues(alpha: 0.95), width: 1.5),
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.onSurface.withValues(alpha: 0.22),
            blurRadius: 40,
            offset: const Offset(0, -12),
          ),
        ],
      ),
      padding: padding ?? const EdgeInsets.fromLTRB(24, 14, 24, 24),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 44,
                height: 5,
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: AppColors.outline.withValues(alpha: 0.55),
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
            ),
            Flexible(child: child),
          ],
        ),
      ),
    );
  }
}

/// Ikon bola 3D untuk dialog konfirmasi Stitch (`.clay-3d-badge` & `.clay-3d-badge-coral`).
class Clay3DBadgeIcon extends StatelessWidget {
  final IconData icon;
  final bool isDanger;
  final double size;

  const Clay3DBadgeIcon({
    super.key,
    required this.icon,
    this.isDanger = false,
    this.size = 72,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          center: const Alignment(-0.35, -0.45),
          radius: 0.9,
          colors: isDanger
              ? const [
                  Color(0xFFFCA5A5),
                  Color(0xFFF28B82),
                  Color(0xFFE0534A),
                  Color(0xFFC62828),
                ]
              : const [
                  Color(0xFF93C5FD),
                  Color(0xFF60A5FA),
                  Color(0xFF1A3564),
                  Color(0xFF1E3A6E),
                ],
        ),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.78),
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: (isDanger ? AppColors.dangerEnd : AppColors.primary)
                .withValues(alpha: 0.38),
            blurRadius: 24,
            spreadRadius: -4,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Icon(icon, color: Colors.white, size: size * 0.46),
    );
  }
}

/// Bola dekoratif 3D untuk layar Auth (`Login` & `Register`).
class ClayOrb extends StatelessWidget {
  final double size;
  final bool isGold;
  final double borderRadius;
  final double rotationAngle;

  const ClayOrb({
    super.key,
    required this.size,
    this.isGold = false,
    this.borderRadius = 999,
    this.rotationAngle = 0,
  });

  @override
  Widget build(BuildContext context) {
    final orb = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        gradient: RadialGradient(
          center: const Alignment(-0.35, -0.45),
          radius: 0.9,
          colors: isGold
              ? const [
                  Color(0xFFFDE68A),
                  Color(0xFFF6C453),
                  Color(0xFFD99B26),
                ]
              : const [
                  Color(0xFF93C5FD),
                  Color(0xFF60A5FA),
                  Color(0xFF1A3564),
                  Color(0xFF1E3A6E),
                ],
        ),
        boxShadow: [
          BoxShadow(
            color: (isGold ? const Color(0xFFD99B26) : AppColors.primary)
                .withValues(alpha: 0.32),
            blurRadius: 26,
            spreadRadius: -6,
            offset: const Offset(0, 16),
          ),
        ],
      ),
    );
    if (rotationAngle == 0) return orb;
    return Transform.rotate(angle: rotationAngle, child: orb);
  }
}

/// CustomPainter ringan untuk highlight putih di sisi atas-kiri atau inset shadow.
class _ClayInnerHighlightPainter extends CustomPainter {
  final double radius;
  final bool isInset;

  const _ClayInnerHighlightPainter({
    required this.radius,
    required this.isInset,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final rrect = RRect.fromRectAndRadius(rect, Radius.circular(radius));

    if (isInset) {
      final topShadow = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.5
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3)
        ..color = AppColors.primary.withValues(alpha: 0.09);
      canvas.save();
      canvas.clipRRect(rrect);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          rect.translate(2, 2),
          Radius.circular(radius),
        ),
        topShadow,
      );
      canvas.restore();
    } else {
      final highlight = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.5)
        ..color = Colors.white.withValues(alpha: 0.92);
      canvas.save();
      canvas.clipRRect(rrect);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          rect.translate(1.5, 1.5),
          Radius.circular(radius),
        ),
        highlight,
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _ClayInnerHighlightPainter oldDelegate) =>
      oldDelegate.radius != radius || oldDelegate.isInset != isInset;
}
