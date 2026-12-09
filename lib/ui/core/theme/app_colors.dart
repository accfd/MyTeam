import 'package:flutter/material.dart';

/// Design Tokens — MyTeam Claymorphism Design System
/// Mengacu pada desain Google Stitch ("MyTeam Claymorphism").
abstract final class AppColors {
  // ─── Brand & Deep Navy Gradient ───────────────────────────────────────────
  static const Color primary = Color(0xFF10284E);
  static const Color primaryStart = Color(0xFF1E3A6E);
  static const Color primaryMid = Color(0xFF1A3564);
  static const Color primaryEnd = Color(0xFF10284E);

  /// Alias kompatibilitas kode lama ke warna primer baru
  static const Color primaryContainer = Color(0xFFDCE6F7);
  static const Color primarySolid = Color(0xFF1E3A6E);
  static const Color primaryDark = Color(0xFF0F1D36);
  static const Color primarySoft = Color(0xFFDCE6F7);
  static const Color primaryOutline = Color(0xFFD6DFEC);
  static const Color onPrimary = Color(0xFFFFFFFF);
  static const Color onPrimaryContainer = Color(0xFF10284E);

  // ─── Secondary (Warm Gold) & Tertiary (Royal Sky Blue) ───────────────────
  static const Color secondary = Color(0xFFD4A853);
  static const Color onSecondary = Color(0xFF261A00);
  static const Color secondaryContainer = Color(0xFFFFF3D6);
  static const Color onSecondaryContainer = Color(0xFF523A00);

  static const Color tertiary = Color(0xFF2B6CB0);
  static const Color onTertiary = Color(0xFFFFFFFF);
  static const Color tertiaryContainer = Color(0xFFDCEEFF);
  static const Color onTertiaryContainer = Color(0xFF0B355E);

  // ─── Canvas & Clay Surfaces ──────────────────────────────────────────────
  static const Color background = Color(0xFFEFF3F9);
  static const Color surface = Color(0xFFEFF3F9);
  static const Color surfaceAlt = Color(0xFFE3E9F4);
  static const Color surfaceCard = Color(0xFFF8FAFD);
  static const Color surfaceWhite = Color(0xFFFFFFFF);
  static const Color surfaceVariant = Color(0xFFE6ECF5);
  static const Color surfaceContainerLow = Color(0xFFF0F4FA);
  static const Color surfaceContainer = Color(0xFFE6ECF5);

  static const Color outline = Color(0xFFBAC4D4);
  static const Color outlineVariant = Color(0xFFD6DFEC);
  static const Color border = Color(0xFFD6DFEC);
  static const Color borderFocused = Color(0xFF10284E);

  // ─── Typography ──────────────────────────────────────────────────────────
  static const Color text = Color(0xFF0F1D36);
  static const Color onSurface = Color(0xFF0F1D36);
  static const Color onSurfaceVariant = Color(0xFF404959);
  static const Color textMuted = Color(0xFF6E7A8E);

  // ─── Error & Danger ──────────────────────────────────────────────────────
  static const Color error = Color(0xFFF28B82);
  static const Color onError = Color(0xFF410002);
  static const Color dangerStart = Color(0xFFD33F37);
  static const Color dangerEnd = Color(0xFFB91C1C);

  // ─── Semantic Status & Categories ────────────────────────────────────────
  static const Color statusSuccessBg = Color(0xFFDCE6F7);
  static const Color statusSuccessText = Color(0xFF10284E);

  static const Color statusPendingBg = Color(0xFFFFF3D6);
  static const Color statusPendingText = Color(0xFF523A00);

  static const Color statusDangerBg = Color(0xFFFEE2E2);
  static const Color statusDangerText = Color(0xFFB91C1C);

  static const Color categoryCompetitionBg = Color(0xFFFFF3D6);
  static const Color categoryCompetitionText = Color(0xFF8A5D00);

  static const Color categoryResearchBg = Color(0xFFDCEEFF);
  static const Color categoryResearchText = Color(0xFF0B355E);

  static const Color categoryProjectBg = Color(0xFFDCE6F7);
  static const Color categoryProjectText = Color(0xFF10284E);

  // ─── Gradients ───────────────────────────────────────────────────────────
  static const LinearGradient canvasGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [surface, surfaceAlt],
  );

  static const LinearGradient primaryButtonGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [primaryStart, primaryEnd],
  );

  static const LinearGradient cardGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [surfaceWhite, surfaceCard],
  );

  static const LinearGradient insetGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [surfaceVariant, Color(0xFFF4F7FC)],
  );

  static const LinearGradient dangerButtonGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [dangerStart, dangerEnd],
  );
}
