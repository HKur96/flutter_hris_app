import 'package:flutter/material.dart';
import 'package:flutter_hris_app/core/components/app_primary_button.dart';
import 'package:flutter_hris_app/core/theme/app_colors.dart';
import 'package:flutter_hris_app/core/theme/app_spacing.dart';
import 'package:flutter_hris_app/core/theme/app_typography.dart';

/// Empty state ala stitch: ikon, judul, subjudul opsional, tombol primer.
class PieceRateEmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;

  const PieceRateEmptyState({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(40),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusDefault),
        border: Border.all(color: AppColors.outlineVariant),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 28, color: AppColors.onSurfaceVariant),
          const SizedBox(height: AppSpacing.gutterMd),
          Text(
            title,
            textAlign: TextAlign.center,
            style: AppTypography.titleMd,
          ),
          if (subtitle != null) ...[
            const SizedBox(height: AppSpacing.gutterXs),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 400),
              child: Text(
                subtitle!,
                textAlign: TextAlign.center,
                style: AppTypography.bodyMd.copyWith(
                  color: AppColors.onSurfaceVariant,
                ),
              ),
            ),
          ],
          if (actionLabel != null && onAction != null) ...[
            const SizedBox(height: AppSpacing.gutterMd),
            AppPrimaryButton(
              label: actionLabel!,
              icon: Icons.add,
              onPressed: onAction,
            ),
          ],
        ],
      ),
    );
  }
}
