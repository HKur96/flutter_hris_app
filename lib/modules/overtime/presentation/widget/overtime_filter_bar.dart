import 'package:flutter/material.dart';
import 'package:flutter_hris_app/core/theme/app_theme.dart';
import 'package:flutter_hris_app/modules/overtime/domain/entity/overtime_enums.dart';

class OvertimeFilterBar extends StatelessWidget {
  final String? employeeId;
  final String employeeLabel;
  final ValueChanged<String?> onEmployeeChanged;
  final OvertimeStatus? status;
  final ValueChanged<OvertimeStatus?> onStatusChanged;
  final DateTime? startDate;
  final DateTime? endDate;
  final ValueChanged<DateTime?> onStartDateChanged;
  final ValueChanged<DateTime?> onEndDateChanged;
  final String? searchQuery;
  final ValueChanged<String> onSearchChanged;
  final VoidCallback onClearFilters;
  final bool showSearch;

  const OvertimeFilterBar({
    super.key,
    this.employeeId,
    required this.employeeLabel,
    required this.onEmployeeChanged,
    this.status,
    required this.onStatusChanged,
    this.startDate,
    this.endDate,
    required this.onStartDateChanged,
    required this.onEndDateChanged,
    this.searchQuery = '',
    required this.onSearchChanged,
    required this.onClearFilters,
    this.showSearch = true,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusDefault),
        border: Border.all(color: AppColors.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.gutterMd),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (showSearch) ...[
              TextField(
                decoration: InputDecoration(
                  hintText: 'Cari nama atau NIK...',
                  hintStyle: AppTypography.bodyMd.copyWith(
                    color: AppColors.textMuted,
                  ),
                  prefixIcon: const Icon(
                    Icons.search,
                    size: 18,
                    color: AppColors.onSurfaceVariant,
                  ),
                  filled: true,
                  fillColor: AppColors.surface,
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.gutterMd,
                    vertical: 10,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(
                      AppSpacing.radiusDefault,
                    ),
                    borderSide: const BorderSide(
                      color: AppColors.outlineVariant,
                    ),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(
                      AppSpacing.radiusDefault,
                    ),
                    borderSide: const BorderSide(
                      color: AppColors.outlineVariant,
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(
                      AppSpacing.radiusDefault,
                    ),
                    borderSide: const BorderSide(color: AppColors.onSurface),
                  ),
                ),
                style: AppTypography.bodyMd.copyWith(
                  color: AppColors.onSurface,
                ),
                onChanged: onSearchChanged,
              ),
              const SizedBox(height: AppSpacing.gutterSm),
            ],
            ResponsiveLayout(
              mobile: Column(
                children: [
                  Row(children: [Expanded(child: _buildEmployeeDropdown())]),
                  const SizedBox(height: AppSpacing.gutterSm),
                  Row(children: [Expanded(child: _buildStatusDropdown())]),
                  const SizedBox(height: AppSpacing.gutterSm),
                  Row(
                    children: [
                      Expanded(
                        child: _buildDateField(
                          context,
                          label: 'Tanggal Mulai',
                          value: startDate,
                          onChanged: onStartDateChanged,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.gutterSm),
                      Expanded(
                        child: _buildDateField(
                          context,
                          label: 'Tanggal Selesai',
                          value: endDate,
                          onChanged: onEndDateChanged,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              tablet: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (showSearch) ...[
                    Expanded(
                      flex: 3,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _buildSearchField(),
                          const SizedBox(height: AppSpacing.gutterSm),
                          _buildEmployeeDropdown(),
                        ],
                      ),
                    ),
                    const SizedBox(width: AppSpacing.gutterSm),
                  ],
                  Expanded(flex: 2, child: _buildStatusDropdown()),
                  const SizedBox(width: AppSpacing.gutterSm),
                  Expanded(
                    flex: 1,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _buildDateField(
                          context,
                          label: 'Tanggal Mulai',
                          value: startDate,
                          onChanged: onStartDateChanged,
                        ),
                        const SizedBox(height: AppSpacing.gutterSm),
                        _buildDateField(
                          context,
                          label: 'Tanggal Selesai',
                          value: endDate,
                          onChanged: onEndDateChanged,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.gutterSm),
            Row(
              children: [
                TextButton(
                  onPressed: onClearFilters,
                  child: Text(
                    'Reset Filter',
                    style: AppTypography.labelSm.copyWith(
                      color: AppColors.primary,
                    ),
                  ),
                ),
                const Spacer(),
                if (employeeId != null ||
                    status != null ||
                    startDate != null ||
                    endDate != null ||
                    (searchQuery ?? '').trim().isNotEmpty)
                  FilledButton(
                    onPressed: onClearFilters,
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.statusDanger,
                      foregroundColor: AppColors.onError,
                    ),
                    child: const Text('Hapus Semua Filter'),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchField() {
    return TextField(
      decoration: InputDecoration(
        hintText: 'Cari nama atau NIK...',
        hintStyle: AppTypography.bodyMd.copyWith(color: AppColors.textMuted),
        prefixIcon: const Icon(
          Icons.search,
          size: 18,
          color: AppColors.onSurfaceVariant,
        ),
        filled: true,
        fillColor: AppColors.surface,
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.gutterMd,
          vertical: 10,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusDefault),
          borderSide: const BorderSide(color: AppColors.outlineVariant),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusDefault),
          borderSide: const BorderSide(color: AppColors.outlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusDefault),
          borderSide: const BorderSide(color: AppColors.onSurface),
        ),
      ),
      style: AppTypography.bodyMd.copyWith(color: AppColors.onSurface),
      onChanged: onSearchChanged,
    );
  }

  Widget _buildEmployeeDropdown() {
    return DropdownButtonFormField<String>(
      initialValue: employeeId?.isEmpty == true ? null : employeeId,
      decoration: InputDecoration(
        labelText: employeeLabel,
        labelStyle: AppTypography.labelSm.copyWith(
          color: AppColors.onSurfaceVariant,
        ),
        filled: true,
        fillColor: AppColors.surface,
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.gutterMd,
          vertical: 10,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusDefault),
          borderSide: const BorderSide(color: AppColors.outlineVariant),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusDefault),
          borderSide: const BorderSide(color: AppColors.outlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusDefault),
          borderSide: const BorderSide(color: AppColors.onSurface),
        ),
      ),
      items: const [
        DropdownMenuItem<String>(value: '', child: Text('Semua Karyawan')),
      ],
      onChanged: onEmployeeChanged,
    );
  }

  Widget _buildStatusDropdown() {
    return DropdownButtonFormField<OvertimeStatus>(
      initialValue: status,
      decoration: InputDecoration(
        labelText: 'Status Pengajuan',
        labelStyle: AppTypography.labelSm.copyWith(
          color: AppColors.onSurfaceVariant,
        ),
        filled: true,
        fillColor: AppColors.surface,
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.gutterMd,
          vertical: 10,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusDefault),
          borderSide: const BorderSide(color: AppColors.outlineVariant),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusDefault),
          borderSide: const BorderSide(color: AppColors.outlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusDefault),
          borderSide: const BorderSide(color: AppColors.onSurface),
        ),
      ),
      items: [
        const DropdownMenuItem<OvertimeStatus>(
          value: null,
          child: Text('Semua Status'),
        ),
        DropdownMenuItem<OvertimeStatus>(
          value: OvertimeStatus.pending,
          child: Text(OvertimeStatus.pending.label),
        ),
        DropdownMenuItem<OvertimeStatus>(
          value: OvertimeStatus.approved,
          child: Text(OvertimeStatus.approved.label),
        ),
        DropdownMenuItem<OvertimeStatus>(
          value: OvertimeStatus.rejected,
          child: Text(OvertimeStatus.rejected.label),
        ),
        DropdownMenuItem<OvertimeStatus>(
          value: OvertimeStatus.cancelled,
          child: Text(OvertimeStatus.cancelled.label),
        ),
      ],
      onChanged: onStatusChanged,
    );
  }

  Widget _buildDateField(
    BuildContext context, {
    required String label,
    required DateTime? value,
    required ValueChanged<DateTime?> onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTypography.labelSm.copyWith(
            color: AppColors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: AppSpacing.gutterXs),
        InkWell(
          onTap: () async {
            final picked = await showDatePicker(
              context: context,
              firstDate: DateTime(2020, 1, 1),
              lastDate: DateTime(2030, 12, 31),
              initialDate: value ?? DateTime.now(),
              locale: const Locale('in', 'ID'),
            );
            if (picked != null) onChanged(picked);
          },
          borderRadius: BorderRadius.circular(AppSpacing.radiusDefault),
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.gutterMd,
              vertical: 12,
            ),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(AppSpacing.radiusDefault),
              border: Border.all(color: AppColors.outlineVariant),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.calendar_today,
                  size: 16,
                  color: AppColors.onSurfaceVariant,
                ),
                const SizedBox(width: AppSpacing.gutterSm),
                Expanded(
                  child: Text(
                    value != null
                        ? '${value.day}/${value.month}/${value.year}'
                        : label,
                    style: AppTypography.bodyMd.copyWith(
                      color: value != null
                          ? AppColors.onSurface
                          : AppColors.textMuted,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class ResponsiveLayout extends StatelessWidget {
  final Widget mobile;
  final Widget tablet;

  const ResponsiveLayout({
    super.key,
    required this.mobile,
    required this.tablet,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraint) {
        if (constraint.maxWidth >= 600) {
          return tablet;
        }
        return mobile;
      },
    );
  }
}
