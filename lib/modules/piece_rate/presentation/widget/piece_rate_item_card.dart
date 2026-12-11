import 'package:flutter/material.dart';
import 'package:flutter_hris_app/core/theme/app_theme.dart';
import 'package:flutter_hris_app/modules/piece_rate/domain/entity/piece_rate_item.dart';
import 'package:flutter_hris_app/modules/piece_rate/presentation/widget/piece_rate_avatar.dart';

/// Kartu mobile satu item katalog produksi (sesuai stitch mobile):
/// chip kode mono + pill status, nama, deskripsi, tarif/satuan,
/// aksi teks Edit dan Nonaktifkan/Aktifkan. Tanpa thumbnail & hapus.
class PieceRateItemCard extends StatelessWidget {
  final PieceRateItem item;
  final bool canManage;
  final VoidCallback? onEdit;
  final VoidCallback? onToggleActive;

  const PieceRateItemCard({
    super.key,
    required this.item,
    this.canManage = false,
    this.onEdit,
    this.onToggleActive,
  });

  @override
  Widget build(BuildContext context) {
    final showActions = canManage && (onEdit != null || onToggleActive != null);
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
              PieceRateCodeChip(code: item.code, muted: !item.isActive),
              const Spacer(),
              PieceRateStatusPill(isActive: item.isActive),
            ],
          ),
          const SizedBox(height: AppSpacing.gutterSm),
          Text(item.name, style: AppTypography.titleMd),
          if (item.description.trim().isNotEmpty) ...[
            const SizedBox(height: 2),
            Text(
              item.description,
              style: AppTypography.labelSm.copyWith(
                color: AppColors.onSurfaceVariant,
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.gutterSm),
          Container(
            padding: const EdgeInsets.only(top: AppSpacing.gutterSm),
            decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: AppColors.outlineVariant)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    '${formatPieceRateRp(item.rate)} / ${item.unit}',
                    style: AppTypography.labelLg.copyWith(
                      color: item.isActive
                          ? AppColors.onSurface
                          : AppColors.onSurfaceVariant,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (showActions) ...[
                  if (onEdit != null)
                    _textAction('Edit', AppColors.primary, onEdit!),
                  if (onEdit != null && onToggleActive != null)
                    const SizedBox(width: AppSpacing.gutterMd),
                  if (onToggleActive != null)
                    _textAction(
                      item.isActive ? 'Nonaktifkan' : 'Aktifkan',
                      item.isActive
                          ? AppColors.statusDanger
                          : AppColors.primary,
                      onToggleActive!,
                    ),
                ],
              ],
            ),
          ),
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
