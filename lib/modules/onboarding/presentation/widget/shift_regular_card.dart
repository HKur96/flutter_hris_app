import 'package:flutter/material.dart';
import 'package:flutter_hris_app/core/theme/app_colors.dart';
import 'package:flutter_hris_app/core/theme/app_spacing.dart';
import 'package:flutter_hris_app/core/theme/app_typography.dart';
import 'package:flutter_hris_app/modules/onboarding/presentation/widget/radio_check_indicator.dart';

class ShiftRegularCard extends StatelessWidget {
  final bool isSelected;
  final ValueNotifier<bool> isShiftNotifier;
  final ValueNotifier<int> breakTimeDuration;
  final ValueNotifier<TimeOfDay> startTimeNotifier;
  final ValueNotifier<TimeOfDay> endTimeNotifier;

  const ShiftRegularCard({
    super.key,
    required this.isSelected,
    required this.isShiftNotifier,
    required this.breakTimeDuration,
    required this.startTimeNotifier,
    required this.endTimeNotifier,
  });

  String _formatTime(TimeOfDay time) {
    final h = time.hour.toString().padLeft(2, '0');
    final m = time.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  Future<void> _pickTime(
    BuildContext context,
    ValueNotifier<TimeOfDay> targetNotifier,
  ) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: targetNotifier.value,
      builder: (context, child) {
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
          child: child!,
        );
      },
    );
    if (picked != null) {
      targetNotifier.value = picked;
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => isShiftNotifier.value = false,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.all(AppSpacing.gutterLg),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.surfaceContainerLow : AppColors.surface,
          borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
          border: Border.all(
            color: isSelected ? AppColors.accent : AppColors.outlineVariant,
            width: isSelected ? 1.5 : 1.0,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Jam Kerja Reguler (Tetap)',
                        style: AppTypography.titleMd,
                      ),
                      const SizedBox(height: AppSpacing.gutterXs),
                      Text(
                        'Semua staf masuk dan pulang di jam yang sama setiap hari. Tanpa perlu menyusun jadwal roster.',
                        style: AppTypography.bodyMd.copyWith(
                          color: AppColors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.gutterSm),
                RadioCheckIndicator(isSelected: isSelected),
              ],
            ),
            if (isSelected) ...[
              const SizedBox(height: AppSpacing.gutterMd),
              Container(
                padding: const EdgeInsets.only(top: AppSpacing.gutterMd),
                decoration: const BoxDecoration(
                  border: Border(
                    top: BorderSide(color: AppColors.outlineVariant),
                  ),
                ),
                child: Row(
                  children: [
                    // Jam Masuk
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Jam Masuk', style: AppTypography.labelSm),
                          const SizedBox(height: AppSpacing.gutterXs),
                          ValueListenableBuilder<TimeOfDay>(
                            valueListenable: startTimeNotifier,
                            builder: (context, time, _) {
                              return _TimeFieldBox(
                                value: _formatTime(time),
                                onTap: () =>
                                    _pickTime(context, startTimeNotifier),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: AppSpacing.gutterSm),

                    // Jam Pulang
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Jam Pulang', style: AppTypography.labelSm),
                          const SizedBox(height: AppSpacing.gutterXs),
                          ValueListenableBuilder<TimeOfDay>(
                            valueListenable: endTimeNotifier,
                            builder: (context, time, _) {
                              return _TimeFieldBox(
                                value: _formatTime(time),
                                onTap: () =>
                                    _pickTime(context, endTimeNotifier),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: AppSpacing.gutterSm),

                    // Toleransi
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Durasi Istirahat',
                            style: AppTypography.labelSm,
                          ),
                          const SizedBox(height: AppSpacing.gutterXs),
                          ValueListenableBuilder<int>(
                            valueListenable: breakTimeDuration,
                            builder: (context, breakTime, _) {
                              return Container(
                                height: 40,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: AppSpacing.gutterSm,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.surface,
                                  borderRadius: BorderRadius.circular(
                                    AppSpacing.radiusDefault,
                                  ),
                                  border: Border.all(
                                    color: AppColors.outlineVariant,
                                  ),
                                ),
                                child: DropdownButtonHideUnderline(
                                  child: DropdownButton<int>(
                                    value: breakTime,
                                    isExpanded: true,
                                    iconSize: 18,
                                    style: AppTypography.labelSm.copyWith(
                                      color: AppColors.onSurface,
                                    ),
                                    items: const [
                                      DropdownMenuItem(
                                        value: 30,
                                        child: Text('30 menit'),
                                      ),
                                      DropdownMenuItem(
                                        value: 60,
                                        child: Text('60 menit'),
                                      ),
                                      DropdownMenuItem(
                                        value: 120,
                                        child: Text('120 menit'),
                                      ),
                                    ],
                                    onChanged: (val) {
                                      if (val != null) {
                                        breakTimeDuration.value = val;
                                      }
                                    },
                                  ),
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _TimeFieldBox extends StatelessWidget {
  final String value;
  final VoidCallback onTap;

  const _TimeFieldBox({required this.value, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppSpacing.radiusDefault),
      child: Container(
        height: 40,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.gutterSm),
        alignment: Alignment.centerLeft,
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppSpacing.radiusDefault),
          border: Border.all(color: AppColors.outlineVariant),
        ),
        child: Text(value, style: AppTypography.monoSm),
      ),
    );
  }
}
