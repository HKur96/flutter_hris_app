import 'package:flutter/material.dart';
import 'package:flutter_hris_app/core/theme/app_theme.dart';
import 'package:flutter_hris_app/core/utils/date_formatter.dart';
import 'package:flutter_hris_app/modules/piece_rate/domain/entity/piece_rate_entry.dart';
import 'package:flutter_hris_app/modules/piece_rate/presentation/widget/piece_rate_avatar.dart';

/// Kartu riwayat mobile: baris tanggal & nominal, judul kode · nama item,
/// dan detail qty × tarif (· catatan bila ada).
class MyPieceRateEntryCard extends StatelessWidget {
  final PieceRateEntry entry;

  const MyPieceRateEntryCard({super.key, required this.entry});

  @override
  Widget build(BuildContext context) {
    final notes = entry.notes?.trim() ?? '';
    final detail =
        '${entry.quantityLabel} ${entry.itemUnit} × ${formatPieceRateRp(entry.rate)}'
        '${notes.isNotEmpty ? ' · $notes' : ''}';
    return Container(
      padding: const EdgeInsets.all(AppSpacing.gutterLg),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusDefault),
        border: Border.all(color: AppColors.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  DateFormatter.dateTimeToString(entry.workDate, 'dd MMM yyyy'),
                  style: AppTypography.labelSm,
                ),
              ),
              Text(
                formatPieceRateRp(entry.totalAmount),
                style: AppTypography.labelLg.copyWith(color: AppColors.primary),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.gutterXs),
          Text.rich(
            TextSpan(
              children: [
                if (entry.itemCode.isNotEmpty)
                  TextSpan(
                    text: entry.itemCode,
                    style: AppTypography.monoSm.copyWith(
                      color: AppColors.onSurfaceVariant,
                    ),
                  ),
                if (entry.itemCode.isNotEmpty) const TextSpan(text: ' · '),
                TextSpan(text: entry.itemName),
              ],
            ),
            style: AppTypography.titleMd,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: AppSpacing.gutterXs),
          Text(
            detail,
            style: AppTypography.labelSm,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
