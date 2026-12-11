import 'package:flutter/material.dart';
import 'package:flutter_hris_app/core/theme/app_theme.dart';
import 'package:flutter_hris_app/core/utils/date_formatter.dart';
import 'package:flutter_hris_app/modules/piece_rate/domain/entity/piece_rate_entry.dart';
import 'package:flutter_hris_app/modules/piece_rate/presentation/widget/piece_rate_avatar.dart';

/// Kartu mobile satu catatan hasil kerja (sesuai stitch mobile Produksi Borongan).
class PieceRateEntryCard extends StatelessWidget {
  final PieceRateEntry entry;
  final bool canManage;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  const PieceRateEntryCard({
    super.key,
    required this.entry,
    this.canManage = false,
    this.onEdit,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final notes = entry.notes?.trim() ?? '';
    final showActions = canManage && (onEdit != null || onDelete != null);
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
                  style: AppTypography.labelSm.copyWith(
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
              ),
              Text(
                formatPieceRateRp(entry.totalAmount),
                style: AppTypography.labelLg.copyWith(color: AppColors.primary),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.gutterSm),
          Row(
            children: [
              Flexible(
                child: Text(
                  entry.employeeName,
                  style: AppTypography.titleMd,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: AppSpacing.gutterXs),
              PieceRateCompensationPill(type: entry.employeeCompensationType),
            ],
          ),
          const SizedBox(height: 2),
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
            style: AppTypography.bodyMd,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: AppSpacing.gutterSm),
          Row(
            children: [
              Expanded(
                child: Text(
                  '${entry.quantityLabel} ${entry.itemUnit} × ${formatPieceRateRp(entry.rate)}',
                  style: AppTypography.labelSm.copyWith(
                    color: AppColors.onSurfaceVariant,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (notes.isNotEmpty) ...[
                const SizedBox(width: AppSpacing.gutterSm),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 140),
                  child: Text(
                    notes,
                    style: AppTypography.labelSm.copyWith(
                      color: AppColors.onSurfaceVariant,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.end,
                  ),
                ),
              ],
            ],
          ),
          if (showActions) ...[
            const SizedBox(height: AppSpacing.gutterSm),
            Container(
              padding: const EdgeInsets.only(top: AppSpacing.gutterSm),
              decoration: const BoxDecoration(
                border: Border(
                  top: BorderSide(color: AppColors.outlineVariant),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  if (onEdit != null)
                    _textAction('Ubah', AppColors.primary, onEdit!),
                  if (onEdit != null && onDelete != null)
                    const SizedBox(width: AppSpacing.gutterLg),
                  if (onDelete != null)
                    _textAction('Hapus', AppColors.statusDanger, onDelete!),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _textAction(String label, Color color, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 36),
        alignment: Alignment.center,
        child: Text(label, style: AppTypography.labelSm.copyWith(color: color)),
      ),
    );
  }
}
