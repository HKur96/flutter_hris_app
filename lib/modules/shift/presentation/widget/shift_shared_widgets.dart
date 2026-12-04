import 'package:flutter/material.dart';
import 'package:flutter_hris_app/core/theme/app_theme.dart';
import 'package:flutter_hris_app/modules/shift/domain/entity/shift_enums.dart';

/// Nada warna pill badge pada modul Shift & Presensi.
enum ShiftPillTone { success, warning, danger, info, neutral }

/// Pill badge terstandarisasi sesuai token Stitch.
class ShiftPillBadge extends StatelessWidget {
  final String label;
  final ShiftPillTone tone;

  const ShiftPillBadge({
    super.key,
    required this.label,
    required this.tone,
  });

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
    return ShiftPillBadge(label: status.label, tone: tone);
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
      child: Text(
        label,
        style: AppTypography.labelSm.copyWith(color: fg),
      ),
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

/// Dropdown filter tanpa label untuk bar filter.
class ShiftFilterDropdown<T> extends StatelessWidget {
  final T value;
  final List<DropdownMenuItem<T>> items;
  final ValueChanged<T?> onChanged;
  final double height;

  const ShiftFilterDropdown({
    super.key,
    required this.value,
    required this.items,
    required this.onChanged,
    this.height = 40,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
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

/// Tombol pemilih tanggal bergaya input field 40px / 44px.
class ShiftDatePickerField extends StatelessWidget {
  final DateTime date;
  final ValueChanged<DateTime> onDateSelected;
  final double height;
  final String? semanticsLabel;

  const ShiftDatePickerField({
    super.key,
    required this.date,
    required this.onDateSelected,
    this.height = 40,
    this.semanticsLabel,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: semanticsLabel,
      button: true,
      child: InkWell(
        onTap: () async {
          final picked = await showDatePicker(
            context: context,
            initialDate: date,
            firstDate: DateTime(2024),
            lastDate: DateTime(2030),
          );
          if (picked != null) {
            onDateSelected(picked);
          }
        },
        borderRadius: BorderRadius.circular(AppSpacing.radiusDefault),
        child: Container(
          height: height,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.gutterMd),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppSpacing.radiusDefault),
            border: Border.all(color: AppColors.outlineVariant),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  ShiftDateHelper.formatShortDate(date),
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.bodyMd.copyWith(
                    color: AppColors.onSurface,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.gutterXs),
              const Icon(
                Icons.calendar_today_outlined,
                size: 16,
                color: AppColors.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Pembungkus DataTable dengan sudut melengkung (`borderRadius`) & horizontal scroll penuh lebar.
class ShiftDataTableCard extends StatelessWidget {
  final List<DataColumn> columns;
  final List<DataRow> rows;

  const ShiftDataTableCard({
    super.key,
    required this.columns,
    required this.rows,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(color: AppColors.outlineVariant),
      ),
      clipBehavior: Clip.antiAlias,
      child: LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: ConstrainedBox(
              constraints: BoxConstraints(minWidth: constraints.maxWidth),
              child: DataTable(
                headingRowColor: WidgetStateProperty.all(
                  AppColors.surfaceContainerLow,
                ),
                headingRowHeight: 44,
                dataRowMinHeight: 56,
                dataRowMaxHeight: 68,
                horizontalMargin: AppSpacing.gutterLg,
                columnSpacing: AppSpacing.gutterLg,
                dividerThickness: 1,
                columns: columns,
                rows: rows,
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Kartu Empty State generik untuk sub-tab modul Shift & Presensi.
class ShiftEmptyStateCard extends StatelessWidget {
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  const ShiftEmptyStateCard({
    super.key,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(40),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(color: AppColors.outlineVariant),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            message,
            textAlign: TextAlign.center,
            style: AppTypography.titleMd.copyWith(color: AppColors.onSurface),
          ),
          if (actionLabel != null && onAction != null) ...[
            const SizedBox(height: AppSpacing.gutterMd),
            ElevatedButton.icon(
              onPressed: onAction,
              icon: const Icon(Icons.add, size: 18),
              label: Text(actionLabel!),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(0, 40),
                elevation: 0,
                backgroundColor: AppColors.primary,
                foregroundColor: AppColors.onPrimary,
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.gutterLg,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppSpacing.radiusDefault),
                ),
                textStyle: AppTypography.labelLg,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Helper format tanggal berbahasa Indonesia konsisten tanpa ketergantungan inisialisasi intl eksternal.
class ShiftDateHelper {
  ShiftDateHelper._();

  static const _monthsShort = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'Mei',
    'Jun',
    'Jul',
    'Agu',
    'Sep',
    'Okt',
    'Nov',
    'Des',
  ];

  static const _weekdaysShort = [
    'Sen',
    'Sel',
    'Rab',
    'Kam',
    'Jum',
    'Sab',
    'Min',
  ];

  static String shortWeekday(DateTime date) =>
      _weekdaysShort[date.weekday - 1];

  static String dayTwoDigits(DateTime date) =>
      date.day.toString().padLeft(2, '0');

  /// Contoh: `03 Des 2026`
  static String formatShortDate(DateTime date) {
    final dd = dayTwoDigits(date);
    final mmm = _monthsShort[date.month - 1];
    return '$dd $mmm ${date.year}';
  }

  /// Contoh: `Rab, 03 Des 2026`
  static String formatDayDate(DateTime date) =>
      '${shortWeekday(date)}, ${formatShortDate(date)}';

  static bool isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  static DateTime dateOnly(DateTime date) =>
      DateTime(date.year, date.month, date.day);
}
