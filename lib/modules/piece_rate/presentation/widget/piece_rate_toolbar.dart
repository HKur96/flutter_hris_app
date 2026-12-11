import 'package:flutter/material.dart';
import 'package:flutter_hris_app/core/components/app_dropdown.dart';
import 'package:flutter_hris_app/core/components/app_search_field.dart';
import 'package:flutter_hris_app/core/theme/app_theme.dart';
import 'package:flutter_hris_app/core/utils/date_formatter.dart';
import 'package:flutter_hris_app/modules/employee/domain/entity/employee.dart';
import 'package:flutter_hris_app/modules/employee/presentation/widget/employee_status_badges.dart';
import 'package:flutter_hris_app/modules/piece_rate/domain/entity/piece_rate_enums.dart';
import 'package:flutter_hris_app/modules/piece_rate/domain/entity/piece_rate_item.dart';

/// Field tanggal bergaya input modular dengan pemilih tanggal bawaan.
class PieceRateDateField extends StatelessWidget {
  final String label;
  final DateTime? value;
  final ValueChanged<DateTime?> onChanged;
  final DateTime? firstDate;
  final DateTime? lastDate;

  /// Sembunyikan label di atas field (dipakai toolbar web & baris massal).
  final bool showLabel;

  const PieceRateDateField({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.firstDate,
    this.lastDate,
    this.showLabel = true,
  });

  Future<void> _pick(BuildContext context) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: value ?? now,
      firstDate: firstDate ?? DateTime(2020, 1, 1),
      lastDate: lastDate ?? DateTime(now.year + 2, 12, 31),
      locale: const Locale('id', 'ID'),
    );
    if (picked != null) onChanged(picked);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (showLabel) ...[
          Text(
            label,
            style: AppTypography.labelLg.copyWith(color: AppColors.onSurface),
          ),
          const SizedBox(height: 6),
        ],
        InkWell(
          onTap: () => _pick(context),
          borderRadius: BorderRadius.circular(AppRadius.medium),
          child: Container(
            height: 40,
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.gutterMd,
            ),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(AppRadius.medium),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.calendar_today_outlined,
                  size: 16,
                  color: AppColors.onSurfaceVariant,
                ),
                const SizedBox(width: AppSpacing.gutterSm),
                Expanded(
                  child: Text(
                    value == null
                        ? 'Pilih Tanggal'
                        : DateFormatter.dateTimeToString(value!, 'dd MMM yyyy'),
                    style: AppTypography.bodyMd.copyWith(
                      color: value == null
                          ? AppColors.textMuted
                          : AppColors.onSurface,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (value != null)
                  InkWell(
                    onTap: () => onChanged(null),
                    child: const Icon(
                      Icons.close,
                      size: 16,
                      color: AppColors.textMuted,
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

BoxDecoration _toolbarDecoration() {
  return BoxDecoration(
    color: AppColors.surface,
    borderRadius: BorderRadius.circular(AppSpacing.radiusDefault),
    border: Border.all(color: AppColors.outlineVariant),
  );
}

/// Toolbar web tab Catatan Hasil: cari, rentang tanggal tanpa label,
/// filter karyawan/barang, chip rentang cepat, dan Reset Filter.
class PieceRateEntriesToolbar extends StatelessWidget {
  final TextEditingController searchController;
  final ValueChanged<String> onSearchChanged;
  final List<Employee> employeeOptions;
  final String? employeeId;
  final ValueChanged<String?> onEmployeeChanged;
  final List<PieceRateItem> itemOptions;
  final String? itemId;
  final ValueChanged<String?> onItemChanged;
  final DateTime? startDate;
  final DateTime? endDate;
  final ValueChanged<DateTime?> onStartDateChanged;
  final ValueChanged<DateTime?> onEndDateChanged;
  final ValueNotifier<PieceRateQuickRange?> quickRangeNotifier;
  final ValueChanged<PieceRateQuickRange> onQuickRangeSelected;
  final VoidCallback onReset;

  const PieceRateEntriesToolbar({
    super.key,
    required this.searchController,
    required this.onSearchChanged,
    required this.employeeOptions,
    required this.employeeId,
    required this.onEmployeeChanged,
    required this.itemOptions,
    required this.itemId,
    required this.onItemChanged,
    required this.startDate,
    required this.endDate,
    required this.onStartDateChanged,
    required this.onEndDateChanged,
    required this.quickRangeNotifier,
    required this.onQuickRangeSelected,
    required this.onReset,
  });

  static const _chipRanges = [
    PieceRateQuickRange.today,
    PieceRateQuickRange.last7Days,
    PieceRateQuickRange.thisMonth,
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.gutterMd),
      decoration: _toolbarDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                flex: 4,
                child: AppSearchField(
                  controller: searchController,
                  hintText: 'Cari nama, NIK, kode item, atau catatan...',
                  onChanged: onSearchChanged,
                ),
              ),
              const SizedBox(width: AppSpacing.gutterSm),
              Expanded(
                flex: 4,
                child: Row(
                  children: [
                    Expanded(
                      child: PieceRateDateField(
                        label: 'Dari Tanggal',
                        showLabel: false,
                        value: startDate,
                        onChanged: onStartDateChanged,
                      ),
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: AppSpacing.gutterXs,
                      ),
                      child: Text(
                        '–',
                        style: TextStyle(color: AppColors.onSurfaceVariant),
                      ),
                    ),
                    Expanded(
                      child: PieceRateDateField(
                        label: 'Sampai Tanggal',
                        showLabel: false,
                        value: endDate,
                        onChanged: onEndDateChanged,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.gutterSm),
              Expanded(
                flex: 2,
                child: AppFilterDropdown<String>(
                  value: employeeId ?? '',
                  onChanged: (v) =>
                      onEmployeeChanged(v == null || v.isEmpty ? null : v),
                  items: [
                    const DropdownMenuItem(
                      value: '',
                      child: Text('Karyawan: Semua'),
                    ),
                    ...employeeOptions.map(
                      (e) => DropdownMenuItem(
                        value: e.id,
                        child: Text(e.name, overflow: TextOverflow.ellipsis),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.gutterSm),
              Expanded(
                flex: 2,
                child: AppFilterDropdown<String>(
                  value: itemId ?? '',
                  onChanged: (v) =>
                      onItemChanged(v == null || v.isEmpty ? null : v),
                  items: [
                    const DropdownMenuItem(
                      value: '',
                      child: Text('Item: Semua'),
                    ),
                    ...itemOptions.map(
                      (e) => DropdownMenuItem(
                        value: e.id,
                        child: Text(
                          e.code.isEmpty ? e.name : '${e.code} · ${e.name}',
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.gutterSm),
          Row(
            children: [
              ValueListenableBuilder<PieceRateQuickRange?>(
                valueListenable: quickRangeNotifier,
                builder: (_, selected, _) {
                  return Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      for (var i = 0; i < _chipRanges.length; i++) ...[
                        if (i > 0) const SizedBox(width: AppSpacing.gutterXs),
                        _chip(_chipRanges[i], selected == _chipRanges[i]),
                      ],
                    ],
                  );
                },
              ),
              const Spacer(),
              TextButton(
                onPressed: onReset,
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.onSurfaceVariant,
                  textStyle: AppTypography.labelSm,
                  padding: EdgeInsets.zero,
                  minimumSize: const Size(0, 28),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: const Text('Reset Filter'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _chip(PieceRateQuickRange range, bool isSelected) {
    return InkWell(
      onTap: () => onQuickRangeSelected(range),
      borderRadius: BorderRadius.circular(AppRadius.small),
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.gutterSm,
          vertical: AppSpacing.gutterXs,
        ),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.primaryTint
              : AppColors.surfaceContainerLow,
          borderRadius: BorderRadius.circular(AppRadius.small),
          border: Border.all(
            color: isSelected
                ? AppColors.statusSuccessBorder
                : AppColors.outlineVariant,
          ),
        ),
        child: Text(
          range.label,
          style: AppTypography.labelSm.copyWith(
            color: isSelected ? AppColors.primary : AppColors.onSurface,
          ),
        ),
      ),
    );
  }
}

/// Toolbar web tab Katalog Item: cari + segmented Semua/Aktif/Nonaktif.
class PieceRateItemsToolbar extends StatelessWidget {
  final TextEditingController searchController;
  final ValueChanged<String> onSearchChanged;
  final PieceRateItemStatusFilter status;
  final ValueChanged<PieceRateItemStatusFilter?> onStatusChanged;

  const PieceRateItemsToolbar({
    super.key,
    required this.searchController,
    required this.onSearchChanged,
    required this.status,
    required this.onStatusChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.gutterMd),
      decoration: _toolbarDecoration(),
      child: Row(
        children: [
          Expanded(
            child: AppSearchField(
              controller: searchController,
              hintText: 'Cari kode, nama, atau deskripsi item...',
              onChanged: onSearchChanged,
            ),
          ),
          const SizedBox(width: AppSpacing.gutterMd),
          Container(
            padding: const EdgeInsets.all(AppSpacing.gutterXs),
            decoration: BoxDecoration(
              color: AppColors.surfaceContainerLow,
              borderRadius: BorderRadius.circular(AppSpacing.radiusDefault),
              border: Border.all(color: AppColors.outlineVariant),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: PieceRateItemStatusFilter.values.map((s) {
                final selected = status == s;
                return InkWell(
                  onTap: () => onStatusChanged(s),
                  borderRadius: BorderRadius.circular(AppRadius.small),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.gutterMd,
                      vertical: AppSpacing.gutterXs,
                    ),
                    decoration: BoxDecoration(
                      color: selected ? AppColors.surface : Colors.transparent,
                      borderRadius: BorderRadius.circular(AppRadius.small),
                      border: selected
                          ? Border.all(color: AppColors.outlineVariant)
                          : null,
                    ),
                    child: Text(
                      s.label,
                      style: AppTypography.labelSm.copyWith(
                        color: selected
                            ? AppColors.onSurface
                            : AppColors.onSurfaceVariant,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}
