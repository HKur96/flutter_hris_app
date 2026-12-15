import 'package:flutter/material.dart';
import 'package:flutter_hris_app/core/shared/builder/responsive_builder.dart';
import 'package:flutter_hris_app/core/theme/app_theme.dart';
import 'package:flutter_hris_app/core/utils/date_formatter.dart';
import 'package:flutter_hris_app/modules/piece_rate/presentation/provider/piece_rate_provider.dart';
import 'package:flutter_hris_app/modules/piece_rate/presentation/widget/piece_rate_avatar.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

String _qtyLabel(double value) {
  if (value == value.truncateToDouble()) {
    return NumberFormat('#,##0', 'id_ID').format(value.toInt());
  }
  return value
      .toStringAsFixed(2)
      .replaceAll(RegExp(r'0+$'), '')
      .replaceAll(RegExp(r'\.$'), '');
}

String _periodCaption(DateTime? start, DateTime? end) {
  if (start == null || end == null) return 'Periode dipilih';
  String full(DateTime d) => DateFormatter.dateTimeToString(d, 'd MMMM yyyy');
  if (start.year == end.year &&
      start.month == end.month &&
      start.day == end.day) {
    return 'Periode ${full(start)}';
  }
  if (start.year == end.year && start.month == end.month) {
    return 'Periode ${start.day}–${full(end)}';
  }
  return 'Periode ${full(start)} – ${full(end)}';
}

TextStyle get _displayStyle => AppTypography.headlineLg.copyWith(
  fontSize: 28,
  height: 36 / 28,
  letterSpacing: -0.02 * 28,
);

TextStyle get _titleLgStyle => AppTypography.headlineLg.copyWith(
  fontSize: 20,
  height: 28 / 20,
  fontWeight: FontWeight.w600,
);

/// Dua kartu ringkasan Hasil Borongan Saya.
///
/// Web: dua kartu sejajar — Total Unit Dihasilkan (display on-surface,
/// caption periode) dan Akumulasi Upah Borongan (display primary).
/// Mobile: kartu penuh Akumulasi Upah Borongan lalu baris ringkas
/// Total Unit Dihasilkan (sesuai stitch).
class MyPieceRateSummaryCards extends StatelessWidget {
  const MyPieceRateSummaryCards({super.key});

  @override
  Widget build(BuildContext context) {
    return Selector<PieceRateProvider, (double, double, DateTime?, DateTime?)>(
      selector: (_, p) => (
        p.entriesTotalQuantity,
        p.entriesTotalAmount,
        p.entryStartDate,
        p.entryEndDate,
      ),
      builder: (_, values, _) {
        final (totalQty, totalAmount, start, end) = values;
        return ResponsiveBuilder(
          mobile: _buildMobile(totalQty, totalAmount),
          tablet: _buildWeb(totalQty, totalAmount, start, end),
        );
      },
    );
  }

  BoxDecoration _decoration() {
    return BoxDecoration(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(AppSpacing.radiusDefault),
      border: Border.all(color: AppColors.outlineVariant),
    );
  }

  Widget _buildWeb(
    double totalQty,
    double totalAmount,
    DateTime? start,
    DateTime? end,
  ) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(AppSpacing.gutterXl),
            decoration: _decoration(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Total Unit Dihasilkan', style: AppTypography.labelSm),
                const SizedBox(height: AppSpacing.gutterXs),
                Text(
                  '${_qtyLabel(totalQty)} unit',
                  style: _displayStyle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: AppSpacing.gutterXs),
                Text(_periodCaption(start, end), style: AppTypography.labelSm),
              ],
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.gutterLg),
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(AppSpacing.gutterXl),
            decoration: _decoration(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Akumulasi Upah Borongan', style: AppTypography.labelSm),
                const SizedBox(height: AppSpacing.gutterXs),
                Text(
                  formatPieceRateRp(totalAmount),
                  style: _displayStyle.copyWith(color: AppColors.primary),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: AppSpacing.gutterXs),
                Text(
                  'Estimasi komponen borongan periode dipilih',
                  style: AppTypography.labelSm,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMobile(double totalQty, double totalAmount) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(AppSpacing.gutterLg),
          decoration: _decoration(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Akumulasi Upah Borongan', style: AppTypography.labelSm),
              const SizedBox(height: 2),
              Text(
                formatPieceRateRp(totalAmount),
                style: _displayStyle.copyWith(color: AppColors.primary),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 2),
              Text(
                'Estimasi komponen borongan periode dipilih',
                style: AppTypography.labelSm,
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.gutterSm),
        Container(
          padding: const EdgeInsets.all(AppSpacing.gutterMd),
          decoration: _decoration(),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  'Total Unit Dihasilkan',
                  style: AppTypography.labelSm,
                ),
              ),
              const SizedBox(width: AppSpacing.gutterSm),
              Text(
                '${_qtyLabel(totalQty)} unit',
                style: _titleLgStyle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
