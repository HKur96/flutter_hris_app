import 'package:flutter/material.dart';
import 'package:flutter_hris_app/core/components/app_button.dart';
import 'package:flutter_hris_app/core/theme/app_theme.dart';
import 'package:flutter_hris_app/core/utils/currency_formatter.dart';
import 'package:flutter_hris_app/modules/piece_rate/domain/entity/piece_rate_item.dart';
import 'package:flutter_hris_app/modules/piece_rate/presentation/widget/piece_rate_avatar.dart';

/// Dialog hapus item produksi sesuai stitch: ringkasan item, peringatan
/// amber, Batal / Hapus Permanen. Backend menolak (409 ITEM_IN_USE) bila
/// item sudah memiliki riwayat entri — pesan errornya diteruskan provider.
Future<bool?> showPieceRateDeleteItemDialog(
  BuildContext context,
  PieceRateItem item,
) {
  return showDialog<bool>(
    context: context,
    builder: (_) => _PieceRateDeleteItemDialog(item: item),
  );
}

class _PieceRateDeleteItemDialog extends StatelessWidget {
  final PieceRateItem item;

  const _PieceRateDeleteItemDialog({required this.item});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.large),
        side: const BorderSide(color: AppColors.border),
      ),
      contentPadding: const EdgeInsets.all(AppSpacing.gutterXl),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppColors.statusDangerBg,
                    borderRadius: BorderRadius.circular(
                      AppSpacing.radiusDefault,
                    ),
                  ),
                  alignment: Alignment.center,
                  child: const Icon(
                    Icons.warning_amber_rounded,
                    color: AppColors.statusDanger,
                    size: 20,
                  ),
                ),
                const SizedBox(width: AppSpacing.gutterMd),
                Expanded(
                  child: Text(
                    'Hapus Item Produksi?',
                    style: AppTypography.titleMd,
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(false),
                  icon: const Icon(Icons.close, size: 20),
                  color: AppColors.textSecondary,
                  tooltip: 'Tutup',
                  constraints: const BoxConstraints(
                    minWidth: 36,
                    minHeight: 36,
                  ),
                  padding: EdgeInsets.zero,
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.gutterMd),
            Row(
              children: [
                PieceRateItemThumb(image: item.image, size: 48),
                const SizedBox(width: AppSpacing.gutterMd),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(item.name, style: AppTypography.labelLg),
                      Text(item.code, style: AppTypography.monoSm),
                      const SizedBox(height: 4),
                      Text(
                        '${CurrencyFormatter.format(item.rate)} / ${item.unit}',
                        style: AppTypography.labelLg.copyWith(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.gutterMd),
            Container(
              padding: const EdgeInsets.all(AppSpacing.gutterMd),
              decoration: BoxDecoration(
                color: AppColors.statusWarningBg,
                borderRadius: BorderRadius.circular(AppSpacing.radiusDefault),
                border: Border.all(color: AppColors.statusWarningBorder),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.info_outline,
                    size: 18,
                    color: AppColors.statusWarning,
                  ),
                  const SizedBox(width: AppSpacing.gutterSm),
                  Expanded(
                    child: Text.rich(
                      TextSpan(
                        text: 'Item yang sudah memiliki riwayat pencatatan kerja tidak dapat dihapus permanen dari sistem. ',
                        style: AppTypography.bodyMd.copyWith(
                          color: AppColors.statusWarning,
                        ),
                        children: [
                          TextSpan(
                            text: 'Nonaktifkan item sebagai gantinya agar tidak muncul pada input baru, namun riwayat lama tetap aman.',
                            style: AppTypography.bodyMd.copyWith(
                              color: AppColors.statusWarning,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.gutterXl),
            Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 44,
                    child: OutlinedButton(
                      onPressed: () => Navigator.of(context).pop(false),
                      style: OutlinedButton.styleFrom(
                        backgroundColor: AppColors.surface,
                        foregroundColor: AppColors.onSurface,
                        side: const BorderSide(color: AppColors.outlineVariant),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(
                            AppSpacing.radiusDefault,
                          ),
                        ),
                        textStyle: AppTypography.labelLg,
                      ),
                      child: const Text('Batal'),
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.gutterMd),
                Expanded(
                  child: AppButton(
                    text: 'Hapus Permanen',
                    variant: AppButtonVariant.destructive,
                    height: 44,
                    onPressed: () => Navigator.of(context).pop(true),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
