import 'package:flutter/material.dart';
import 'package:flutter_hris_app/core/components/app_data_table.dart';
import 'package:flutter_hris_app/core/theme/app_theme.dart';
import 'package:flutter_hris_app/core/utils/date_formatter.dart';
import 'package:flutter_hris_app/modules/piece_rate/domain/entity/piece_rate_entry.dart';
import 'package:flutter_hris_app/modules/piece_rate/presentation/widget/piece_rate_avatar.dart';

class _Header extends StatelessWidget {
  final String label;
  final TextAlign textAlign;

  const _Header(this.label, {this.textAlign = TextAlign.left});

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      textAlign: textAlign,
      style: AppTypography.labelSm.copyWith(color: AppColors.onSurfaceVariant),
    );
  }
}

/// Tabel web Catatan Hasil Kerja (sesuai stitch produksi_borongan web).
class PieceRateEntryTable extends StatelessWidget {
  final List<PieceRateEntry> entries;
  final bool canManage;
  final void Function(PieceRateEntry entry)? onEdit;
  final void Function(PieceRateEntry entry)? onDelete;

  const PieceRateEntryTable({
    super.key,
    required this.entries,
    this.canManage = false,
    this.onEdit,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return AppDataTable(
      columns: [
        const DataColumn(label: _Header('Tanggal')),
        const DataColumn(label: _Header('Karyawan')),
        const DataColumn(label: _Header('Item Pekerjaan')),
        const DataColumn(
          label: _Header('Kuantitas', textAlign: TextAlign.right),
        ),
        const DataColumn(
          label: _Header('Tarif / Unit', textAlign: TextAlign.right),
        ),
        const DataColumn(
          label: _Header('Total Upah', textAlign: TextAlign.right),
        ),
        const DataColumn(label: _Header('Catatan')),
        if (canManage)
          const DataColumn(label: _Header('Aksi', textAlign: TextAlign.right)),
      ],
      rows: entries.map((entry) {
        final notes = entry.notes?.trim() ?? '';
        return DataRow(
          cells: [
            DataCell(
              Text(
                DateFormatter.dateTimeToString(entry.workDate, 'dd MMM yyyy'),
                style: AppTypography.bodyMd,
              ),
            ),
            DataCell(
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    entry.employeeName,
                    style: AppTypography.labelLg,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(entry.employeeNik, style: AppTypography.monoSm),
                      const SizedBox(width: AppSpacing.gutterXs),
                      PieceRateCompensationPill(
                        type: entry.employeeCompensationType,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            DataCell(
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(entry.itemCode, style: AppTypography.monoSm),
                  const SizedBox(height: 2),
                  Text(
                    entry.itemName,
                    style: AppTypography.bodyMd,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            DataCell(
              Align(
                alignment: Alignment.centerRight,
                child: Text(
                  '${entry.quantityLabel} ${entry.itemUnit}',
                  style: AppTypography.bodyMd,
                  textAlign: TextAlign.right,
                ),
              ),
            ),
            DataCell(
              Align(
                alignment: Alignment.centerRight,
                child: Text(
                  formatPieceRateRp(entry.rate),
                  style: AppTypography.bodyMd,
                  textAlign: TextAlign.right,
                ),
              ),
            ),
            DataCell(
              Align(
                alignment: Alignment.centerRight,
                child: Text(
                  formatPieceRateRp(entry.totalAmount),
                  style: AppTypography.labelLg,
                  textAlign: TextAlign.right,
                ),
              ),
            ),
            DataCell(
              Text(
                notes.isEmpty ? '-' : notes,
                style: AppTypography.bodyMd.copyWith(
                  color: AppColors.onSurfaceVariant,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (canManage)
              DataCell(
                Align(
                  alignment: Alignment.centerRight,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        onPressed: onEdit == null ? null : () => onEdit!(entry),
                        icon: const Icon(Icons.edit_outlined, size: 16),
                        color: AppColors.onSurfaceVariant,
                        tooltip: 'Edit catatan',
                        constraints: const BoxConstraints(
                          minWidth: 36,
                          minHeight: 36,
                        ),
                        padding: EdgeInsets.zero,
                      ),
                      IconButton(
                        onPressed: onDelete == null
                            ? null
                            : () => onDelete!(entry),
                        icon: const Icon(Icons.delete_outline, size: 16),
                        color: AppColors.onSurfaceVariant,
                        tooltip: 'Hapus catatan',
                        constraints: const BoxConstraints(
                          minWidth: 36,
                          minHeight: 36,
                        ),
                        padding: EdgeInsets.zero,
                      ),
                    ],
                  ),
                ),
              ),
          ],
        );
      }).toList(),
    );
  }
}
