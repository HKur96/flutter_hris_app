import 'package:flutter/material.dart';
import 'package:flutter_hris_app/core/theme/app_theme.dart';
import 'package:flutter_hris_app/modules/shift/domain/entity/shift_enums.dart';

/// Nada warna pill badge pada modul Shift & Presensi.
enum ShiftPillTone { success, warning, danger, info, neutral }

/// Pill badge terstandarisasi sesuai token Stitch.
class ShiftPillBadge extends StatelessWidget {
  final String label;
  final ShiftPillTone tone;

  const ShiftPillBadge({super.key, required this.label, required this.tone});

  factory ShiftPillBadge.shiftActive({required bool isActive}) {
    return ShiftPillBadge(
      label: isActive ? 'Aktif' : 'Nonaktif',
      tone: isActive ? ShiftPillTone.success : ShiftPillTone.danger,
    );
  }

  factory ShiftPillBadge.overnight() {
    return const ShiftPillBadge(
      label: 'Lintas Hari',
      tone: ShiftPillTone.warning,
    );
  }

  factory ShiftPillBadge.attendanceStatus(AttendanceStatus status) {
    final tone = switch (status) {
      AttendanceStatus.present => ShiftPillTone.success,
      AttendanceStatus.late => ShiftPillTone.warning,
      AttendanceStatus.leave => ShiftPillTone.info,
      AttendanceStatus.absent => ShiftPillTone.danger,
    };
    return ShiftPillBadge(label: status.display, tone: tone);
  }

  @override
  Widget build(BuildContext context) {
    final (bg, border, fg) = switch (tone) {
      ShiftPillTone.success => (
        AppColors.statusSuccessBg,
        AppColors.statusSuccessBorder,
        AppColors.statusSuccess,
      ),
      ShiftPillTone.warning => (
        AppColors.statusWarningBg,
        AppColors.statusWarningBorder,
        AppColors.statusWarning,
      ),
      ShiftPillTone.danger => (
        AppColors.statusDangerBg,
        AppColors.statusDangerBorder,
        AppColors.statusDanger,
      ),
      ShiftPillTone.info => (
        AppColors.statusInfoBg,
        AppColors.statusInfoBorder,
        AppColors.statusInfo,
      ),
      ShiftPillTone.neutral => (
        const Color(0xFFF1F5F9),
        AppColors.outlineVariant,
        AppColors.onSurface,
      ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.gutterSm,
        vertical: 2,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppRadius.small),
        border: Border.all(color: border),
      ),
      child: Text(label, style: AppTypography.labelSm.copyWith(color: fg)),
    );
  }
}

/// Input pencarian konsisten pada modul Shift & Presensi.
class ShiftSearchField extends StatelessWidget {
  final TextEditingController controller;
  final String hintText;
  final double minHeight;
  final ValueChanged<String> onChanged;

  const ShiftSearchField({
    super.key,
    required this.controller,
    required this.hintText,
    required this.onChanged,
    this.minHeight = 40,
  });

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: minHeight),
      child: TextField(
        controller: controller,
        onChanged: onChanged,
        style: AppTypography.bodyMd.copyWith(color: AppColors.onSurface),
        decoration: InputDecoration(
          hintText: hintText,
          hintStyle: AppTypography.bodyMd.copyWith(color: AppColors.textMuted),
          prefixIcon: const Icon(
            Icons.search,
            size: 18,
            color: AppColors.onSurfaceVariant,
          ),
          filled: true,
          fillColor: AppColors.surface,
          isDense: true,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.gutterMd,
            vertical: 10,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppSpacing.radiusDefault),
            borderSide: const BorderSide(color: AppColors.outlineVariant),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppSpacing.radiusDefault),
            borderSide: const BorderSide(color: AppColors.outlineVariant),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppSpacing.radiusDefault),
            borderSide: const BorderSide(color: AppColors.onSurface),
          ),
        ),
      ),
    );
  }
}
