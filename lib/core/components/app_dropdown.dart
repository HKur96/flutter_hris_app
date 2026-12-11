import 'package:flutter/material.dart';
import 'package:flutter_hris_app/core/theme/app_theme.dart';

/// Dropdown berlabel dengan gaya visual, textStyle, hintStyle, dan contentPadding
/// yang selaras dengan [AppTextField].
class AppLabeledDropdown<T> extends StatelessWidget {
  final String label;
  final bool isRequired;
  final T? value;
  final String? hintText;
  final List<DropdownMenuItem<T>> items;
  final ValueChanged<T?>? onChanged;
  final bool enabled;
  final EdgeInsetsGeometry? contentPadding;

  const AppLabeledDropdown({
    super.key,
    required this.label,
    required this.value,
    required this.items,
    required this.onChanged,
    this.isRequired = false,
    this.hintText,
    this.enabled = true,
    this.contentPadding = const EdgeInsets.symmetric(
      vertical: 10,
      horizontal: 12,
    ),
  });

  @override
  Widget build(BuildContext context) {
    final textStyle = AppTypography.bodyMd.copyWith(color: AppColors.onSurface);
    final hintStyle = AppTypography.bodyMd.copyWith(color: AppColors.textMuted);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text.rich(
          TextSpan(
            text: label,
            style: AppTypography.labelLg.copyWith(color: AppColors.onSurface),
            children: [
              if (isRequired)
                TextSpan(
                  text: ' *',
                  style: AppTypography.labelLg.copyWith(
                    color: AppColors.statusDanger,
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        InputDecorator(
          decoration: InputDecoration(
            hintText: hintText,
            hintStyle: hintStyle,
            filled: true,
            fillColor: enabled ? AppColors.surface : const Color(0xFFF1F5F9),
            isDense: true,
            contentPadding: contentPadding ?? AppSpacing.inputPadding,
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppRadius.medium),
              borderSide: const BorderSide(
                color: AppColors.outlineVariant,
                width: 1,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppRadius.medium),
              borderSide: const BorderSide(
                color: AppColors.primary,
                width: 1.5,
              ),
            ),
            disabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppRadius.medium),
              borderSide: const BorderSide(
                color: AppColors.outlineVariant,
                width: 1,
              ),
            ),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<T>(
              value: value,
              isExpanded: true,
              isDense: true,
              hint: hintText != null ? Text(hintText!, style: hintStyle) : null,
              dropdownColor: AppColors.surface,
              icon: const Icon(
                Icons.keyboard_arrow_down,
                size: 18,
                color: AppColors.onSurfaceVariant,
              ),
              style: textStyle,
              items: items,
              onChanged: enabled ? onChanged : null,
            ),
          ),
        ),
      ],
    );
  }
}

/// Dropdown filter tanpa label untuk bar filter.
class AppFilterDropdown<T> extends StatelessWidget {
  final T value;
  final List<DropdownMenuItem<T>> items;
  final ValueChanged<T?> onChanged;
  final double height;

  const AppFilterDropdown({
    super.key,
    required this.value,
    required this.items,
    required this.onChanged,
    this.height = 40,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.gutterMd),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusDefault),
        border: Border.all(color: AppColors.outlineVariant),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<T>(
          value: value,
          isExpanded: true,
          dropdownColor: AppColors.surface,
          icon: const Icon(
            Icons.keyboard_arrow_down,
            size: 18,
            color: AppColors.onSurfaceVariant,
          ),
          style: AppTypography.bodyMd.copyWith(color: AppColors.onSurface),
          items: items,
          onChanged: onChanged,
        ),
      ),
    );
  }
}
