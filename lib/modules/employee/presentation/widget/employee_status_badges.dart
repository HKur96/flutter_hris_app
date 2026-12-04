import 'package:flutter/material.dart';
import 'package:flutter_hris_app/core/config/enum.dart';
import 'package:flutter_hris_app/core/theme/app_theme.dart';

/// Nada visual badge status pada modul Karyawan & Akun.
enum EmployeePillTone { success, warning, info, danger, neutral }

/// Pill badge modular dengan pemetaan warna seragam sesuai token tema.
class EmployeePillBadge extends StatelessWidget {
  final String label;
  final EmployeePillTone tone;

  const EmployeePillBadge({
    super.key,
    required this.label,
    required this.tone,
  });

  factory EmployeePillBadge.activeStatus({required bool isActive}) {
    return EmployeePillBadge(
      label: isActive ? 'ACTIVE' : 'INACTIVE',
      tone: isActive ? EmployeePillTone.success : EmployeePillTone.danger,
    );
  }

  factory EmployeePillBadge.accountStatus({required bool isActive}) {
    return EmployeePillBadge(
      label: isActive ? 'Aktif' : 'Nonaktif',
      tone: isActive ? EmployeePillTone.success : EmployeePillTone.danger,
    );
  }

  factory EmployeePillBadge.compensation(
    CompensationType type, {
    bool detailed = false,
  }) {
    final (label, tone) = switch (type) {
      CompensationType.hybrid => (
        detailed ? 'Hybrid (Tetap + Borongan)' : 'Hybrid',
        EmployeePillTone.warning,
      ),
      CompensationType.performance => (
        detailed ? 'Borongan (Performance)' : 'Borongan',
        EmployeePillTone.info,
      ),
      CompensationType.fixed => (
        detailed ? 'Tetap (Fixed)' : 'Tetap',
        EmployeePillTone.neutral,
      ),
    };
    return EmployeePillBadge(label: label, tone: tone);
  }

  factory EmployeePillBadge.role(Role role) {
    final tone = switch (role) {
      Role.owner => EmployeePillTone.success,
      Role.admin || Role.manager => EmployeePillTone.info,
      Role.employee => EmployeePillTone.neutral,
    };
    return EmployeePillBadge(label: role.display, tone: tone);
  }

  @override
  Widget build(BuildContext context) {
    final (bg, border, fg) = switch (tone) {
      EmployeePillTone.success => (
        AppColors.statusSuccessBg,
        AppColors.statusSuccessBorder,
        AppColors.statusSuccess,
      ),
      EmployeePillTone.warning => (
        AppColors.statusWarningBg,
        AppColors.statusWarningBorder,
        AppColors.statusWarning,
      ),
      EmployeePillTone.info => (
        AppColors.statusInfoBg,
        AppColors.statusInfoBorder,
        AppColors.statusInfo,
      ),
      EmployeePillTone.danger => (
        AppColors.statusDangerBg,
        AppColors.statusDangerBorder,
        AppColors.statusDanger,
      ),
      EmployeePillTone.neutral => (
        AppColors.surfaceContainerLow,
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
      child: Text(
        label,
        style: AppTypography.labelSm.copyWith(color: fg),
      ),
    );
  }
}

/// Input pencarian konsisten untuk tab Data Karyawan & Akun Login.
class EmployeeSearchField extends StatelessWidget {
  final TextEditingController controller;
  final String hintText;
  final double minHeight;
  final ValueChanged<String> onChanged;

  const EmployeeSearchField({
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

/// Dropdown filter ringkas untuk bar filter tablet & desktop.
class EmployeeFilterDropdown<T> extends StatelessWidget {
  final T value;
  final List<DropdownMenuItem<T>> items;
  final ValueChanged<T?> onChanged;

  const EmployeeFilterDropdown({
    super.key,
    required this.value,
    required this.items,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 40,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.gutterMd),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusDefault),
        border: Border.all(color: AppColors.outlineVariant),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<T>(
          value: value,
          isExpanded: true,
          dropdownColor: AppColors.surface,
          icon: const Icon(
            Icons.keyboard_arrow_down,
            size: 18,
            color: AppColors.onSurfaceVariant,
          ),
          style: AppTypography.bodyMd.copyWith(color: AppColors.onSurface),
          items: items,
          onChanged: onChanged,
        ),
      ),
    );
  }
}
