import 'package:flutter/material.dart';
import 'package:flutter_hris_app/core/components/app_primary_button.dart';
import 'package:flutter_hris_app/core/components/app_text_field.dart';
import 'package:flutter_hris_app/core/config/enum.dart';
import 'package:flutter_hris_app/core/config/extension.dart';
import 'package:flutter_hris_app/core/helper/validator.dart';
import 'package:flutter_hris_app/core/theme/app_colors.dart';
import 'package:flutter_hris_app/core/theme/app_spacing.dart';
import 'package:flutter_hris_app/core/theme/app_typography.dart';
import 'package:flutter_hris_app/modules/onboarding/presentation/widget/selectable_option_card.dart';

class FirstStepWidget extends StatefulWidget {
  final TextEditingController storeNameController;
  final TextEditingController customController;

  final ValueNotifier<IndustryType> industryNotifier;

  final Function() onNextStep;

  const FirstStepWidget({
    super.key,
    required this.storeNameController,
    required this.customController,
    required this.industryNotifier,
    required this.onNextStep,
  });

  @override
  State<FirstStepWidget> createState() => _FirstOnboardingScreenState();
}

class _FirstOnboardingScreenState extends State<FirstStepWidget> {
  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Profil & Karakteristik Usaha Anda',
          style: AppTypography.displayLg,
        ),
        const SizedBox(height: AppSpacing.gutterXs),
        Text(
          'Kami menyesuaikan modul sistem agar sesuai dengan operasional harian Anda.',
          style: AppTypography.bodyMd.copyWith(
            color: AppColors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: AppSpacing.gutterXl),
        AppTextField(
          controller: widget.storeNameController,
          label: 'Nama Usaha / Toko',
          isRequired: true,
          hintText: 'Contoh: CV Enam Kotak Mandiri',
          validator: (val) =>
              Validators.regularValidator('Nama usaha / toko', val),
        ),
        const SizedBox(height: AppSpacing.gutterLg),

        // Sektor Industri Utama
        Text('Sektor Industri Utama', style: AppTypography.labelLg),
        const SizedBox(height: AppSpacing.gutterSm),
        ValueListenableBuilder<IndustryType>(
          valueListenable: widget.industryNotifier,
          builder: (context, selectedIndustry, _) {
            const items = IndustryType.values;
            if (context.isMobile) {
              return Column(
                children: items
                    .map(
                      (item) => Padding(
                        padding: const EdgeInsets.only(
                          bottom: AppSpacing.gutterMd,
                        ),
                        child: SelectableOptionCard(
                          title: item.title,
                          subtitle: item.subtitle,
                          isSelected: selectedIndustry == item,
                          onTap: () => widget.industryNotifier.value = item,
                          isCustom: item == IndustryType.lainnya,
                          customController: widget.customController,
                        ),
                      ),
                    )
                    .toList(),
              );
            }

            return Column(
              children: [
                IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        child: SelectableOptionCard(
                          title: items[0].title,
                          subtitle: items[0].subtitle,
                          isSelected: selectedIndustry == items[0],
                          onTap: () => widget.industryNotifier.value = items[0],
                        ),
                      ),
                      const SizedBox(width: AppSpacing.gutterMd),
                      Expanded(
                        child: SelectableOptionCard(
                          title: items[1].title,
                          subtitle: items[1].subtitle,
                          isSelected: selectedIndustry == items[1],
                          onTap: () => widget.industryNotifier.value = items[1],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.gutterMd),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: SelectableOptionCard(
                        title: items[2].title,
                        subtitle: items[2].subtitle,
                        isSelected: selectedIndustry == items[2],
                        onTap: () => widget.industryNotifier.value = items[2],
                      ),
                    ),
                    const SizedBox(width: AppSpacing.gutterMd),
                    Expanded(
                      child: SelectableOptionCard(
                        title: items[3].title,
                        subtitle: items[3].subtitle,
                        isSelected: selectedIndustry == items[3],
                        onTap: () => widget.industryNotifier.value = items[3],
                        isCustom: true,
                        customController: widget.customController,
                      ),
                    ),
                  ],
                ),
              ],
            );
          },
        ),
        const SizedBox(height: AppSpacing.gutterXl),

        // Footer Step 1
        Container(
          padding: const EdgeInsets.only(top: AppSpacing.gutterMd),
          decoration: const BoxDecoration(
            border: Border(top: BorderSide(color: AppColors.outlineVariant)),
          ),
          child: Align(
            alignment: Alignment.centerRight,
            child: AppPrimaryButton(
              label: 'Lanjutkan ke Jam Kerja',
              isFullWidth: context.isMobile,
              onPressed: widget.onNextStep,
            ),
          ),
        ),
      ],
    );
  }
}
