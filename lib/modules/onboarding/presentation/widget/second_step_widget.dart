import 'package:flutter/material.dart';
import 'package:flutter_hris_app/core/config/extension.dart';
import 'package:flutter_hris_app/core/theme/app_colors.dart';
import 'package:flutter_hris_app/core/theme/app_spacing.dart';
import 'package:flutter_hris_app/core/theme/app_typography.dart';
import 'package:flutter_hris_app/modules/onboarding/presentation/widget/selectable_option_card.dart';
import 'package:flutter_hris_app/modules/onboarding/presentation/widget/shift_regular_card.dart';
import 'package:flutter_hris_app/modules/onboarding/presentation/widget/wizard_step_footer.dart';

class SecondStepWidget extends StatelessWidget {
  final ValueNotifier<bool> isShiftNotifier;
  final ValueNotifier<TimeOfDay> startTimeNotifier;
  final ValueNotifier<TimeOfDay> endTimeNotifier;
  final ValueNotifier<int> breakTimeDuration;
  final VoidCallback onPreviousStep;
  final VoidCallback onNextStep;

  const SecondStepWidget({
    super.key,
    required this.isShiftNotifier,
    required this.startTimeNotifier,
    required this.endTimeNotifier,
    required this.breakTimeDuration,
    required this.onPreviousStep,
    required this.onNextStep,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Column(
          children: [
            Text(
              'Bagaimana Karyawan Anda Bekerja?',
              style: AppTypography.displayLg,
            ),
            const SizedBox(height: AppSpacing.gutterXs),
            Text(
              'Tentukan pola kehadiran kerja staf Anda.',
              style: AppTypography.bodyMd.copyWith(
                color: AppColors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: AppSpacing.gutterXl),

            ValueListenableBuilder<bool>(
              valueListenable: isShiftNotifier,
              builder: (context, isShift, _) {
                final regularCard = ShiftRegularCard(
                  isSelected: !isShift,
                  isShiftNotifier: isShiftNotifier,
                  breakTimeDuration: breakTimeDuration,
                  startTimeNotifier: startTimeNotifier,
                  endTimeNotifier: endTimeNotifier,
                );
                final shiftCard = SelectableOptionCard(
                  title: 'Sistem Shift Bergantian',
                  subtitle: 'Staf bekerja dalam pembagian shift bergantian (pagi, siang, malam) yang dijadwalkan mingguan.',
                  isSelected: isShift,
                  onTap: () => isShiftNotifier.value = true,
                );

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (context.isMobile) ...[
                      regularCard,
                      const SizedBox(height: AppSpacing.gutterMd),
                      shiftCard,
                    ] else
                      IntrinsicHeight(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Expanded(child: regularCard),
                            const SizedBox(width: AppSpacing.gutterMd),
                            Expanded(child: shiftCard),
                          ],
                        ),
                      ),

                    // Banner Informatif saat is_shift: true
                    if (isShift) ...[
                      const SizedBox(height: AppSpacing.gutterXl),
                      Container(
                        padding: const EdgeInsets.all(AppSpacing.gutterLg),
                        decoration: BoxDecoration(
                          color: AppColors.accentContainer,
                          borderRadius: BorderRadius.circular(
                            AppSpacing.radiusDefault,
                          ),
                          border: Border.all(
                            color: AppColors.accent.withValues(alpha: 0.2),
                          ),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(
                              Icons.info_outline,
                              color: AppColors.accent,
                              size: 20,
                            ),
                            const SizedBox(width: AppSpacing.gutterMd),
                            Expanded(
                              child: Text(
                                'Jadwal shift spesifik (Pagi/Siang/Malam) dapat diatur di menu Master Shift setelah ini.',
                                style: AppTypography.bodyMd.copyWith(
                                  color: AppColors.onAccentContainer,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                );
              },
            ),
            const SizedBox(height: AppSpacing.gutterXl),
          ],
        ),
        // const Spacer(),

        // Footer Step 2
        WizardStepFooter(
          secondaryLabel: 'Kembali',
          onSecondaryPressed: onPreviousStep,
          primaryLabel: 'Lanjutkan ke Sistem Upah',
          onPrimaryPressed: onNextStep,
        ),
      ],
    );
  }
}
