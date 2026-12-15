import 'package:flutter/material.dart';
import 'package:flutter_hris_app/core/shared/builder/responsive_builder.dart';
import 'package:flutter_hris_app/core/theme/app_theme.dart';
import 'package:flutter_hris_app/modules/piece_rate/domain/entity/piece_rate_enums.dart';

/// Pilihan rentang tanggal Hasil Borongan Saya: Bulan Ini / 7 Hari /
/// Pilih Tanggal. Web tampil sebagai segmented control dalam wadah
/// surface ber-border; mobile sebagai baris chip terpisah (sesuai stitch).
class MyPieceRateFilterBar extends StatelessWidget {
  /// Rentang cepat terpilih; `null` berarti rentang kustom (Pilih Tanggal).
  final ValueNotifier<PieceRateQuickRange?> quickRangeNotifier;
  final ValueChanged<PieceRateQuickRange> onQuickRangeSelected;
  final VoidCallback onPickCustomDate;

  const MyPieceRateFilterBar({
    super.key,
    required this.quickRangeNotifier,
    required this.onQuickRangeSelected,
    required this.onPickCustomDate,
  });

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<PieceRateQuickRange?>(
      valueListenable: quickRangeNotifier,
      builder: (_, selected, _) {
        return ResponsiveBuilder(
          mobile: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _chip(
                  'Bulan Ini',
                  selected == PieceRateQuickRange.thisMonth,
                  () => onQuickRangeSelected(PieceRateQuickRange.thisMonth),
                ),
                const SizedBox(width: AppSpacing.gutterXs),
                _chip(
                  '7 Hari',
                  selected == PieceRateQuickRange.last7Days,
                  () => onQuickRangeSelected(PieceRateQuickRange.last7Days),
                ),
                const SizedBox(width: AppSpacing.gutterXs),
                _chip('Pilih Tanggal', selected == null, onPickCustomDate),
              ],
            ),
          ),
          tablet: Container(
            padding: const EdgeInsets.all(AppSpacing.gutterXs),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(AppSpacing.radiusDefault),
              border: Border.all(color: AppColors.outlineVariant),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _segment(
                  'Bulan Ini',
                  selected == PieceRateQuickRange.thisMonth,
                  () => onQuickRangeSelected(PieceRateQuickRange.thisMonth),
                ),
                _segment(
                  '7 Hari',
                  selected == PieceRateQuickRange.last7Days,
                  () => onQuickRangeSelected(PieceRateQuickRange.last7Days),
                ),
                _segment('Pilih Tanggal', selected == null, onPickCustomDate),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _segment(String label, bool isSelected, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.small),
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.gutterMd,
          vertical: 6,
        ),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primaryTint : Colors.transparent,
          borderRadius: BorderRadius.circular(AppRadius.small),
        ),
        child: Text(
          label,
          style: AppTypography.labelSm.copyWith(
            color: isSelected ? AppColors.primary : AppColors.onSurfaceVariant,
          ),
        ),
      ),
    );
  }

  Widget _chip(String label, bool isSelected, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.small),
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.gutterMd,
          vertical: 6,
        ),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primaryTint : AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.small),
          border: Border.all(
            color: isSelected
                ? AppColors.statusSuccessBorder
                : AppColors.outlineVariant,
          ),
        ),
        child: Text(
          label,
          style: AppTypography.labelSm.copyWith(
            color: isSelected ? AppColors.primary : AppColors.onSurface,
          ),
        ),
      ),
    );
  }
}
