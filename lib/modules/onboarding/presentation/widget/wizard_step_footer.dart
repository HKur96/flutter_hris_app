import 'package:flutter/material.dart';
import 'package:flutter_hris_app/core/components/app_primary_button.dart';
import 'package:flutter_hris_app/core/components/app_secondary_button.dart';
import 'package:flutter_hris_app/core/config/extension.dart';
import 'package:flutter_hris_app/core/theme/app_colors.dart';
import 'package:flutter_hris_app/core/theme/app_spacing.dart';

class WizardStepFooter extends StatelessWidget {
  final String? secondaryLabel;
  final VoidCallback? onSecondaryPressed;
  final String primaryLabel;
  final VoidCallback onPrimaryPressed;
  final bool isLoading;

  const WizardStepFooter({
    super.key,
    this.secondaryLabel,
    this.onSecondaryPressed,
    required this.primaryLabel,
    required this.onPrimaryPressed,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    final hasSecondary = secondaryLabel != null && onSecondaryPressed != null;

    return Container(
      padding: const EdgeInsets.only(top: AppSpacing.gutterMd),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: AppColors.outlineVariant)),
      ),
      child: context.isMobile
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppPrimaryButton(
                  label: primaryLabel,
                  isFullWidth: true,
                  isLoading: isLoading,
                  onPressed: onPrimaryPressed,
                ),
                if (hasSecondary) ...[
                  const SizedBox(height: AppSpacing.gutterMd),
                  AppSecondaryButton(
                    label: secondaryLabel!,
                    isFullWidth: true,
                    onPressed: onSecondaryPressed!,
                  ),
                ],
              ],
            )
          : Row(
              mainAxisAlignment: hasSecondary
                  ? MainAxisAlignment.spaceBetween
                  : MainAxisAlignment.end,
              children: [
                if (hasSecondary)
                  AppSecondaryButton(
                    label: secondaryLabel!,
                    onPressed: onSecondaryPressed!,
                  ),
                AppPrimaryButton(
                  label: primaryLabel,
                  isLoading: isLoading,
                  onPressed: onPrimaryPressed,
                ),
              ],
            ),
    );
  }
}
