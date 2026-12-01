import 'package:flutter/material.dart';
import 'package:flutter_hris_app/core/config/enum.dart';
import 'package:flutter_hris_app/core/theme/app_colors.dart';
import 'package:flutter_hris_app/core/theme/app_spacing.dart';
import 'package:flutter_hris_app/core/theme/app_typography.dart';
import 'package:flutter_hris_app/modules/onboarding/presentation/widget/selectable_option_card.dart';
import 'package:flutter_hris_app/modules/onboarding/presentation/widget/wizard_step_footer.dart';

class ThirdStepWidget extends StatelessWidget {
  final ValueNotifier<CompensationType> compTypeNotifier;
  final VoidCallback onPreviousStep;
  final VoidCallback onNextStep;

  const ThirdStepWidget({
    super.key,
    required this.compTypeNotifier,
    required this.onPreviousStep,
    required this.onNextStep,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Model Kompensasi & Sistem Upah', style: AppTypography.displayLg),
        const SizedBox(height: AppSpacing.gutterXs),
        Text(
          'Pilih skema upah utama di usaha Anda (dapat disesuaikan berbeda per karyawan nanti).',
          style: AppTypography.bodyMd.copyWith(
            color: AppColors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: AppSpacing.gutterXl),

        ValueListenableBuilder<CompensationType>(
          valueListenable: compTypeNotifier,
          builder: (context, selectedComp, _) {
            return Column(
              children: CompensationType.values.map((comp) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.gutterMd),
                  child: SelectableOptionCard(
                    title: comp.title,
                    subtitle: comp.subtitle,
                    isSelected: selectedComp == comp,
                    onTap: () => compTypeNotifier.value = comp,
                  ),
                );
              }).toList(),
            );
          },
        ),
        const SizedBox(height: AppSpacing.gutterMd),

        // Footer Step 3
        ValueListenableBuilder<CompensationType>(
          valueListenable: compTypeNotifier,
          builder: (context, comp, _) {
            final ctaLabel = comp == CompensationType.fixed
                ? 'Selesaikan & Masuk ke Dashboard'
                : 'Lanjut: Tambah Barang Pertama';

            return WizardStepFooter(
              secondaryLabel: 'Kembali',
              onSecondaryPressed: onPreviousStep,
              primaryLabel: ctaLabel,
              onPrimaryPressed: onNextStep,
            );
          },
        ),
      ],
    );
  }
}
