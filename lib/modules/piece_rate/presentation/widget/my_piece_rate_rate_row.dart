import 'package:flutter/material.dart';
import 'package:flutter_hris_app/core/theme/app_theme.dart';
import 'package:flutter_hris_app/modules/piece_rate/domain/entity/piece_rate_item.dart';
import 'package:flutter_hris_app/modules/piece_rate/presentation/widget/piece_rate_avatar.dart';

/// Baris Daftar Tarif Berlaku versi web (panel divide-y):
/// chip kode mono + nama item, deskripsi di bawahnya, tarif/satuan di kanan.
class MyPieceRateRateRow extends StatelessWidget {
  final PieceRateItem item;

  const MyPieceRateRateRow({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    final description = item.description.trim();
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.gutterLg),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    if (item.code.isNotEmpty) ...[
                      PieceRateCodeChip(code: item.code),
                      const SizedBox(width: AppSpacing.gutterSm),
                    ],
                    Flexible(
                      child: Text(
                        item.name,
                        style: AppTypography.labelLg,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                if (description.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    description,
                    style: AppTypography.labelSm,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.gutterMd),
          Text(
            '${formatPieceRateRp(item.rate)} / ${item.unit}',
            style: AppTypography.titleMd,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
