import 'package:flutter/material.dart';
import 'package:flutter_hris_app/core/theme/app_colors.dart';
import 'package:flutter_hris_app/core/theme/app_spacing.dart';
import 'package:flutter_hris_app/core/theme/app_typography.dart';

/// Tombol pemilih tanggal bergaya input field 40px / 44px.
class AppDatePickerField extends StatelessWidget {
  final DateTime date;
  final ValueChanged<DateTime> onDateSelected;
  final double height;
  final String? semanticsLabel;

  const AppDatePickerField({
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
                  AppDatePickerHelper.formatShortDate(date),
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

/// Helper format tanggal berbahasa Indonesia konsisten tanpa ketergantungan inisialisasi intl eksternal.
class AppDatePickerHelper {
  AppDatePickerHelper._();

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