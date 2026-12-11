import 'package:flutter/material.dart';
import 'package:flutter_hris_app/core/components/app_data_table.dart';
import 'package:flutter_hris_app/core/theme/app_theme.dart';
import 'package:flutter_hris_app/modules/piece_rate/domain/entity/piece_rate_item.dart';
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

/// Tabel web Katalog Item Borongan (sesuai stitch produksi_borongan web).
/// Aksi teks: Edit + Hapus untuk item aktif, Edit + Aktifkan untuk nonaktif.
class PieceRateItemTable extends StatelessWidget {
  final List<PieceRateItem> items;
  final bool canManage;
  final void Function(PieceRateItem item)? onEdit;
  final void Function(PieceRateItem item)? onToggleActive;
  final void Function(PieceRateItem item)? onDelete;

  const PieceRateItemTable({
    super.key,
    required this.items,
    this.canManage = false,
    this.onEdit,
    this.onToggleActive,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return AppDataTable(
      columns: [
        const DataColumn(label: _Header('Kode')),
        const DataColumn(label: _Header('Nama Item & Deskripsi')),
        const DataColumn(label: _Header('Tarif', textAlign: TextAlign.right)),
        const DataColumn(label: _Header('Satuan')),
        const DataColumn(label: _Header('Status')),
        if (canManage)
          const DataColumn(label: _Header('Aksi', textAlign: TextAlign.right)),
      ],
      rows: items.map((item) {
        final muted = !item.isActive;
        final mutedColor = AppColors.onSurfaceVariant;
        return DataRow(
          cells: [
            DataCell(PieceRateCodeChip(code: item.code, muted: muted)),
            DataCell(
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    item.name,
                    style: AppTypography.labelLg.copyWith(
                      color: muted ? mutedColor : null,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (item.description.trim().isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      item.description,
                      style: AppTypography.labelSm.copyWith(
                        color: AppColors.onSurfaceVariant,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ],
              ),
            ),
            DataCell(
              Align(
                alignment: Alignment.centerRight,
                child: Text(
                  formatPieceRateRp(item.rate),
                  style: AppTypography.labelLg.copyWith(
                    color: muted ? mutedColor : null,
                  ),
                  textAlign: TextAlign.right,
                ),
              ),
            ),
            DataCell(
              Text(
                item.unit,
                style: AppTypography.bodyMd.copyWith(
                  color: muted ? mutedColor : null,
                ),
              ),
            ),
            DataCell(PieceRateStatusPill(isActive: item.isActive)),
            if (canManage)
              DataCell(
                Align(
                  alignment: Alignment.centerRight,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _textAction(
                        'Edit',
                        AppColors.primary,
                        onEdit == null ? null : () => onEdit!(item),
                      ),
                      const SizedBox(width: AppSpacing.gutterSm),
                      if (item.isActive)
                        _textAction(
                          'Hapus',
                          AppColors.statusDanger,
                          onDelete == null ? null : () => onDelete!(item),
                        )
                      else
                        _textAction(
                          'Aktifkan',
                          AppColors.primary,
                          onToggleActive == null
                              ? null
                              : () => onToggleActive!(item),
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

  Widget _textAction(String label, Color color, VoidCallback? onPressed) {
    return TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        foregroundColor: color,
        textStyle: AppTypography.labelSm.copyWith(color: color),
        padding: EdgeInsets.zero,
        minimumSize: const Size(0, 36),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
      child: Text(label),
    );
  }
}
