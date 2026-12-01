import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';

/// Skala tipografi mobile-first KaryaHR sesuai Tahap 1 — Design Foundation.
/// Menggunakan font Plus Jakarta Sans dan JetBrains Mono untuk kode/ID.
class AppTypography {
  AppTypography._();

  // Typography
  static TextStyle get headlineLg => GoogleFonts.plusJakartaSans(
    fontSize: 24,
    height: 32 / 24,
    letterSpacing: -0.015 * 24,
    fontWeight: FontWeight.w700,
    color: AppColors.onSurface,
  );

  static TextStyle get titleMd => GoogleFonts.plusJakartaSans(
    fontSize: 16,
    height: 24 / 16,
    letterSpacing: -0.005 * 16,
    fontWeight: FontWeight.w600,
    color: AppColors.onSurface,
  );

  static TextStyle get labelLg => GoogleFonts.plusJakartaSans(
    fontSize: 14,
    height: 20 / 14,
    fontWeight: FontWeight.w600,
    color: AppColors.onSurface,
  );

  static TextStyle get bodyMd => GoogleFonts.plusJakartaSans(
    fontSize: 14,
    height: 20 / 14,
    fontWeight: FontWeight.w400,
    color: AppColors.onSurface,
  );

  static TextStyle get labelSm => GoogleFonts.plusJakartaSans(
    fontSize: 12,
    height: 16 / 12,
    letterSpacing: 0.01 * 12,
    fontWeight: FontWeight.w500,
    color: AppColors.onSurfaceVariant,
  );

  static TextStyle get displayLg => headlineLg;

  static TextStyle get monoSm => GoogleFonts.jetBrainsMono(
    fontSize: 12,
    height: 16 / 12,
    fontWeight: FontWeight.w500,
    color: AppColors.onSurfaceVariant,
  );

  // Backward compatibility aliases
  static TextStyle get headline => headlineLg;
  static TextStyle get sectionHeader => titleMd;
  static TextStyle get bodyRegular => bodyMd;
  static TextStyle get bodyMedium => bodyMd;
  static TextStyle get bodySemiBold => labelLg;
  static TextStyle get caption => labelSm;
  static TextStyle get captionMedium => labelSm;
  static TextStyle get badge => labelSm;
  static TextStyle get micro => labelSm;
  static TextStyle get code => monoSm;
}
