import 'package:flutter/material.dart';
import 'package:flutter_hris_app/core/shared/builder/responsive_builder.dart';
import 'package:flutter_hris_app/core/theme/app_theme.dart';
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

/// Ringkasan KPI Produksi Borongan sesuai stitch.
///
/// Mobile: satu kartu penuh Total Upah Borongan + dua kartu mini
/// (Catatan Kerja, Total Output). Web: tiga kartu datar tanpa ikon
/// (Total Catatan Kerja, Total Output Produksi, Total Upah Borongan).
/// Seluruh nilai berasal dari agregasi terfilter pada [PieceRateProvider].
class PieceRateKpiRow extends StatelessWidget {
  const PieceRateKpiRow({super.key});

  @override
  Widget build(BuildContext context) {
    return Selector<PieceRateProvider, (int, double, double)>(
      selector: (_, p) =>
          (p.entryTotal, p.entriesTotalQuantity, p.entriesTotalAmount),
      builder: (_, kpi, _) {
        final (totalEntries, totalQty, totalAmount) = kpi;
        return ResponsiveBuilder(
          mobile: _buildMobile(totalEntries, totalQty, totalAmount),
          tablet: _buildWeb(totalEntries, totalQty, totalAmount),
        );
      },
    );
  }

  Widget _buildMobile(int totalEntries, double totalQty, double amount) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(AppSpacing.gutterLg),
          decoration: _cardDecoration(),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Total Upah Borongan',
                      style: AppTypography.labelSm.copyWith(
                        color: AppColors.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      formatPieceRateRp(amount),
                      style: AppTypography.headlineLg.copyWith(
                        color: AppColors.primary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.gutterSm),
              Text(
                'Bulan Ini',
                style: AppTypography.labelSm.copyWith(
                  color: AppColors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.gutterSm),
        Row(
          children: [
            Expanded(child: _miniCard('Catatan Kerja', '$totalEntries')),
            const SizedBox(width: AppSpacing.gutterSm),
            Expanded(
              child: _miniCard('Total Output', '${_qtyLabel(totalQty)} unit'),
            ),
          ],
        ),
      ],
    );
  }

  Widget _miniCard(String label, String value) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.gutterMd),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: AppTypography.labelSm.copyWith(
              color: AppColors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: AppTypography.headlineLg.copyWith(
              fontSize: 20,
              height: 28 / 20,
              fontWeight: FontWeight.w600,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildWeb(int totalEntries, double totalQty, double amount) {
    return Row(
      children: [
        Expanded(
          child: _webCard(
            label: 'Total Catatan Kerja',
            value: '$totalEntries',
            caption: 'Entri tercatat',
            valueColor: AppColors.onSurface,
          ),
        ),
        const SizedBox(width: AppSpacing.gutterLg),
        Expanded(
          child: _webCard(
            label: 'Total Output Produksi',
            value: _qtyLabel(totalQty),
            caption: 'Unit terselesaikan',
            valueColor: AppColors.onSurface,
          ),
        ),
        const SizedBox(width: AppSpacing.gutterLg),
        Expanded(
          child: _webCard(
            label: 'Total Upah Borongan',
            value: formatPieceRateRp(amount),
            caption: 'Sesuai filter aktif',
            valueColor: AppColors.primary,
          ),
        ),
      ],
    );
  }

  Widget _webCard({
    required String label,
    required String value,
    required String caption,
    required Color valueColor,
  }) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.gutterLg),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: AppTypography.labelSm.copyWith(
              color: AppColors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: AppSpacing.gutterXs),
          Text(
            value,
            style: AppTypography.displayLg.copyWith(color: valueColor),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: AppSpacing.gutterXs),
          Text(
            caption,
            style: AppTypography.labelSm.copyWith(
              color: AppColors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  BoxDecoration _cardDecoration() {
    return BoxDecoration(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(AppSpacing.radiusDefault),
      border: Border.all(color: AppColors.outlineVariant),
    );
  }
}
