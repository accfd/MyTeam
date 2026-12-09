import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/clay_widgets.dart';

/// Reusable Claymorphism Text Field untuk Halaman Autentikasi (`.clay-input`)
class AuthTextField extends StatelessWidget {
  final String? label;
  final String hint;
  final TextEditingController controller;
  final IconData prefixIcon;
  final bool isPassword;
  final bool obscureText;
  final VoidCallback? onToggleVisibility;
  final TextInputType keyboardType;
  final String? Function(String?)? validator;
  final bool readOnly;

  const AuthTextField({
    super.key,
    this.label,
    required this.hint,
    required this.controller,
    required this.prefixIcon,
    this.isPassword = false,
    this.obscureText = false,
    this.onToggleVisibility,
    this.keyboardType = TextInputType.text,
    this.validator,
    this.readOnly = false,
  });

  @override
  Widget build(BuildContext context) {
    return ClayTextField(
      controller: controller,
      label: label,
      hint: hint,
      prefixIcon: prefixIcon,
      obscureText: isPassword ? obscureText : false,
      readOnly: readOnly,
      keyboardType: keyboardType,
      validator: validator,
      suffixIcon: isPassword
          ? IconButton(
              icon: Icon(
                obscureText
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined,
                color: AppColors.onSurfaceVariant,
                size: 20,
              ),
              onPressed: onToggleVisibility,
            )
          : (readOnly
              ? const Icon(
                  Icons.lock_rounded,
                  color: AppColors.textMuted,
                  size: 18,
                )
              : null),
    );
  }
}
