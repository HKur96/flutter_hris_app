import 'package:flutter/material.dart';
import 'package:flutter_hris_app/core/theme/app_theme.dart';
import 'package:flutter_hris_app/core/utils/date_formatter.dart';
import 'package:flutter_hris_app/modules/piece_rate/domain/entity/piece_rate_entry.dart';
import 'package:flutter_hris_app/modules/piece_rate/presentation/widget/piece_rate_avatar.dart';

/// Baris riwayat web pada panel Daftar/Riwayat (container divide-y):
/// kode mono + nama item, detail tanggal · qty × tarif (· catatan bila ada),
/// dan total upah primary di kanan.
class MyPieceRateEntryRow extends StatelessWidget {
  final PieceRateEntry entry;

  const MyPieceRateEntryRow({super.key, required this.entry});

  @override
  Widget build(BuildContext context) {
    final notes = entry.notes?.trim() ?? '';
    final detail =
        '${DateFormatter.dateTimeToString(entry.workDate, 'dd MMM yyyy')} · '
        '${entry.quantityLabel} ${entry.itemUnit} × ${formatPieceRateRp(entry.rate)}'
        '${notes.isNotEmpty ? ' · $notes' : ''}';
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
                    if (entry.itemCode.isNotEmpty) ...[
                      Text(entry.itemCode, style: AppTypography.monoSm),
                      const SizedBox(width: AppSpacing.gutterSm),
                    ],
                    Flexible(
                      child: Text(
                        entry.itemName,
                        style: AppTypography.labelLg,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  detail,
                  style: AppTypography.labelSm,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.gutterMd),
          Text(
            formatPieceRateRp(entry.totalAmount),
            style: AppTypography.titleMd.copyWith(color: AppColors.primary),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
