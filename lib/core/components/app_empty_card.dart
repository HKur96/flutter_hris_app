import 'package:flutter/material.dart';
import 'package:flutter_hris_app/core/theme/app_colors.dart';
import 'package:flutter_hris_app/core/theme/app_spacing.dart';
import 'package:flutter_hris_app/core/theme/app_typography.dart';

/// Kartu Empty State generik untuk sub-tab modul Shift & Presensi.
class AppEmptyCard extends StatelessWidget {
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  const AppEmptyCard({
    super.key,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(40),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(color: AppColors.outlineVariant),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            message,
            textAlign: TextAlign.center,
            style: AppTypography.titleMd.copyWith(color: AppColors.onSurface),
          ),
          if (actionLabel != null && onAction != null) ...[
            const SizedBox(height: AppSpacing.gutterMd),
            ElevatedButton.icon(
              onPressed: onAction,
              icon: const Icon(Icons.add, size: 18),
              label: Text(actionLabel!),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(0, 40),
                elevation: 0,
                backgroundColor: AppColors.primary,
                foregroundColor: AppColors.onPrimary,
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.gutterLg,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppSpacing.radiusDefault),
                ),
                textStyle: AppTypography.labelLg,
              ),
            ),
          ],
        ],
      ),
    );
  }
}