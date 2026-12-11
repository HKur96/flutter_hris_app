import 'package:flutter/material.dart';
import 'package:flutter_hris_app/core/theme/app_theme.dart';
import 'package:flutter_hris_app/modules/piece_rate/domain/entity/piece_rate_item.dart';
import 'package:flutter_hris_app/modules/piece_rate/presentation/widget/piece_rate_avatar.dart';

/// Kartu Daftar Tarif mobile: kode mono + nama item di kiri,
/// tarif/satuan label-lg di kanan.
class MyPieceRateRateCard extends StatelessWidget {
  final PieceRateItem item;

  const MyPieceRateRateCard({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.gutterLg),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusDefault),
        border: Border.all(color: AppColors.outlineVariant),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (item.code.isNotEmpty)
                  Text(item.code, style: AppTypography.monoSm),
                if (item.code.isNotEmpty) const SizedBox(height: 2),
                Text(
                  item.name,
                  style: AppTypography.titleMd,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.gutterSm),
          Text(
            '${formatPieceRateRp(item.rate)} / ${item.unit}',
            style: AppTypography.labelLg,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
