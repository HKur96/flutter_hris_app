import 'package:flutter/material.dart';
import 'package:flutter_hris_app/core/config/enum.dart';
import 'package:flutter_hris_app/core/config/extension.dart';
import 'package:flutter_hris_app/core/theme/app_colors.dart';
import 'package:flutter_hris_app/core/theme/app_spacing.dart';
import 'package:flutter_hris_app/core/theme/app_typography.dart';
import 'package:flutter_hris_app/modules/onboarding/presentation/widget/wizard_step_footer.dart';

class FourthStepWidget extends StatelessWidget {
  final TextEditingController storeNameController;
  final ValueNotifier<bool> isShiftNotifier;
  final ValueNotifier<CompensationType> compTypeNotifier;
  final ValueNotifier<IndustryType>? industryNotifier;
  final TextEditingController? customController;
  final VoidCallback onPreviousStep;
  final VoidCallback onComplete;
  final ValueNotifier<bool>? isCompletingNotifier;
  final ValueNotifier<String?>? errorNotifier;

  const FourthStepWidget({
    super.key,
    required this.storeNameController,
    required this.isShiftNotifier,
    required this.compTypeNotifier,
    this.industryNotifier,
    this.customController,
    required this.onPreviousStep,
    required this.onComplete,
    this.isCompletingNotifier,
    this.errorNotifier,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Terima Kasih Telah Mengisi Formulir',
          style: AppTypography.displayLg,
        ),
        const SizedBox(height: AppSpacing.gutterXs),
        Text(
          'Pengaturan awal toko Anda di Sixbox HRIS telah selesai. Profil usaha, pola jam kerja, dan skema penggajian sudah tersimpan dan siap digunakan.',
          style: AppTypography.bodyMd.copyWith(
            color: AppColors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: AppSpacing.gutterXl),

        // Summary Card (Dinamis mengikuti input Step 1 - Step 3)
        Container(
          padding: const EdgeInsets.all(AppSpacing.gutterLg),
          decoration: BoxDecoration(
            color: AppColors.surfaceContainerLow,
            borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
            border: Border.all(color: AppColors.outlineVariant),
          ),
          child: ListenableBuilder(
            listenable: Listenable.merge([
              storeNameController,
              isShiftNotifier,
              compTypeNotifier,
              ?industryNotifier,
              ?customController,
            ]),
            builder: (context, _) {
              final storeName = storeNameController.text.trim().isEmpty
                  ? 'CV Enam Kotak Mandiri'
                  : storeNameController.text.trim();
              final workPattern = isShiftNotifier.value
                  ? 'Sistem Shift Bergantian'
                  : 'Jam Kerja Reguler';
              final compSummary = switch (compTypeNotifier.value) {
                CompensationType.fixed => 'Gaji Pokok Tetap',
                CompensationType.performance => 'Upah Borongan Murni',
                CompensationType.hybrid => 'Sistem Hybrid',
              };

              final industry = industryNotifier?.value;
              final customName = customController?.text.trim() ?? '';
              final industryDisplay = industry != null
                  ? (industry == IndustryType.lainnya
                      ? (customName.isNotEmpty ? customName : 'Lainnya')
                      : industry.title)
                  : null;

              final items = [
                _SummaryItem(label: 'Profil Usaha', value: storeName),
                if (industryDisplay != null)
                  _SummaryItem(
                    label: 'Sektor Industri',
                    value: industryDisplay,
                  ),
                _SummaryItem(
                  label: 'Pola Jam Kerja',
                  value: workPattern,
                ),
                _SummaryItem(
                  label: 'Skema Kompensasi',
                  value: compSummary,
                ),
              ];

              if (context.isMobile) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (int i = 0; i < items.length; i++) ...[
                      if (i > 0) const SizedBox(height: AppSpacing.gutterLg),
                      items[i],
                    ],
                  ],
                );
              }

              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (int i = 0; i < items.length; i++) ...[
                    if (i > 0) const SizedBox(width: AppSpacing.gutterLg),
                    Expanded(child: items[i]),
                  ],
                ],
              );
            },
          ),
        ),
        const SizedBox(height: AppSpacing.gutterXl),

        // Error Banner jika ada kegagalan saat menyimpan
        if (errorNotifier != null)
          ValueListenableBuilder<String?>(
            valueListenable: errorNotifier!,
            builder: (context, errorText, _) {
              if (errorText == null) return const SizedBox.shrink();
              return Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.gutterMd),
                child: Container(
                  padding: const EdgeInsets.all(AppSpacing.gutterMd),
                  decoration: BoxDecoration(
                    color: AppColors.error,
                    borderRadius:
                        BorderRadius.circular(AppSpacing.radiusDefault),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.error_outline,
                        color: AppColors.onError,
                        size: 18,
                      ),
                      const SizedBox(width: AppSpacing.gutterSm),
                      Expanded(
                        child: Text(
                          errorText,
                          style: AppTypography.bodyMd.copyWith(
                            color: AppColors.onError,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),

        // Footer Step 4
        ValueListenableBuilder<bool>(
          valueListenable: isCompletingNotifier ?? ValueNotifier(false),
          builder: (context, isCompleting, _) {
            return WizardStepFooter(
              secondaryLabel: 'Kembali',
              onSecondaryPressed: isCompleting ? () {} : onPreviousStep,
              primaryLabel:
                  isCompleting ? 'Menyimpan Pengaturan...' : 'Lanjut ke Dashboard',
              isLoading: isCompleting,
              onPrimaryPressed: onComplete,
            );
          },
        ),
      ],
    );
  }
}

class _SummaryItem extends StatelessWidget {
  final String label;
  final String value;

  const _SummaryItem({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTypography.labelSm),
        const SizedBox(height: AppSpacing.gutterXs),
        Text(value, style: AppTypography.titleMd),
      ],
    );
  }
}
