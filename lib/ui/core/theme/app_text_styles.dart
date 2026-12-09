import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

/// Typography Scale — MyTeam Claymorphism Design System
/// Font: Poppins (via Google Fonts)
abstract final class AppTextStyles {
  static TextStyle get displayLg => GoogleFonts.poppins(
        fontSize: 36,
        fontWeight: FontWeight.w700,
        color: AppColors.text,
        letterSpacing: -0.5,
        height: 44 / 36,
      );

  static TextStyle get displayLgMobile => GoogleFonts.poppins(
        fontSize: 28,
        fontWeight: FontWeight.w700,
        color: AppColors.text,
        letterSpacing: -0.25,
        height: 36 / 28,
      );

  static TextStyle get headlineXl => displayLgMobile;

  static TextStyle get headlineLg => GoogleFonts.poppins(
        fontSize: 24,
        fontWeight: FontWeight.w700,
        color: AppColors.text,
        letterSpacing: -0.2,
        height: 32 / 24,
      );

  static TextStyle get headlineMd => GoogleFonts.poppins(
        fontSize: 20,
        fontWeight: FontWeight.w700,
        color: AppColors.text,
        letterSpacing: -0.1,
        height: 28 / 20,
      );

  static TextStyle get titleMd => GoogleFonts.poppins(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: AppColors.text,
        letterSpacing: 0,
        height: 24 / 16,
      );

  static TextStyle get bodyLg => GoogleFonts.poppins(
        fontSize: 16,
        fontWeight: FontWeight.w400,
        color: AppColors.text,
        letterSpacing: 0,
        height: 24 / 16,
      );

  static TextStyle get bodyMd => GoogleFonts.poppins(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        color: AppColors.text,
        letterSpacing: 0,
        height: 21 / 14,
      );

  static TextStyle get bodySm => GoogleFonts.poppins(
        fontSize: 12,
        fontWeight: FontWeight.w400,
        color: AppColors.textMuted,
        height: 18 / 12,
      );

  static TextStyle get labelLg => GoogleFonts.poppins(
        fontSize: 15,
        fontWeight: FontWeight.w600,
        color: AppColors.text,
        letterSpacing: 0.1,
        height: 20 / 15,
      );

  static TextStyle get labelMd => GoogleFonts.poppins(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: AppColors.text,
        letterSpacing: 0.1,
        height: 18 / 13,
      );

  static TextStyle get labelSm => GoogleFonts.poppins(
        fontSize: 11,
        fontWeight: FontWeight.w500,
        color: AppColors.onSurfaceVariant,
        letterSpacing: 0.2,
        height: 16 / 11,
      );
}
