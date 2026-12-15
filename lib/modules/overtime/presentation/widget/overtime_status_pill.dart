import 'package:flutter/material.dart';
import 'package:flutter_hris_app/core/theme/app_theme.dart';
import 'package:flutter_hris_app/modules/overtime/domain/entity/overtime_enums.dart';

enum OvertimePillTone { pending, approved, rejected, cancelled, neutral }

class OvertimeStatusPill extends StatelessWidget {
  final String label;
  final OvertimePillTone tone;

  const OvertimeStatusPill({
    super.key,
    required this.label,
    required this.tone,
  });

  factory OvertimeStatusPill.fromStatus(OvertimeStatus status) {
    final tone = switch (status) {
      OvertimeStatus.pending => OvertimePillTone.pending,
      OvertimeStatus.approved => OvertimePillTone.approved,
      OvertimeStatus.rejected => OvertimePillTone.rejected,
      OvertimeStatus.cancelled => OvertimePillTone.cancelled,
    };
    return OvertimeStatusPill(
      label: status.label,
      tone: tone,
    );
  }

  @override
  Widget build(BuildContext context) {
    final (bg, border, fg) = switch (tone) {
      OvertimePillTone.pending => (
        AppColors.statusWarningBg,
        AppColors.statusWarningBorder,
        AppColors.statusWarning,
      ),
      OvertimePillTone.approved => (
        AppColors.statusSuccessBg,
        AppColors.statusSuccessBorder,
        AppColors.statusSuccess,
      ),
      OvertimePillTone.rejected => (
        AppColors.statusDangerBg,
        AppColors.statusDangerBorder,
        AppColors.statusDanger,
      ),
      OvertimePillTone.cancelled => (
        const Color(0xFFF1F5F9),
        AppColors.outlineVariant,
        AppColors.onSurfaceVariant,
      ),
      OvertimePillTone.neutral => (
        const Color(0xFFF1F5F9),
        AppColors.outlineVariant,
        AppColors.onSurfaceVariant,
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
      child: Text(
        label,
        style: AppTypography.labelSm.copyWith(color: fg),
      ),
    );
  }
}
