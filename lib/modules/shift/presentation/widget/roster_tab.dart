import 'package:flutter/material.dart';
import 'package:flutter_hris_app/core/components/app_dropdown.dart';
import 'package:flutter_hris_app/core/shared/responsive_builder.dart';
import 'package:flutter_hris_app/core/theme/app_theme.dart';
import 'package:flutter_hris_app/modules/shift/domain/entity/shift_assignment.dart';
import 'package:flutter_hris_app/modules/shift/domain/entity/shift.dart';
import 'package:flutter_hris_app/modules/shift/presentation/provider/shift_provider.dart';
import 'package:flutter_hris_app/modules/shift/presentation/widget/shift_shared_widgets.dart';
import 'package:provider/provider.dart';

/// Tab "Penugasan Shift / Roster" hasil konversi `penugasan_shift_roster_mobile` dan `_web`.
/// Seluruh reaktivitas state dikelola dengan [ValueNotifier] tanpa `setState`.
class RosterTab extends StatelessWidget {
  final bool canManage;
  final ValueNotifier<List<ShiftAssignment>> assignmentsNotifier;
  final ValueNotifier<DateTime> mobileSelectedDateNotifier;
  final ValueNotifier<DateTime> startDateNotifier;
  final ValueNotifier<DateTime> endDateNotifier;
  final ValueNotifier<String> selectedEmployeeIdNotifier;
  final ValueNotifier<String> selectedShiftIdNotifier;
  final VoidCallback onOpenBulkShift;
  final ValueChanged<ShiftAssignment> onDeleteAssignment;

  const RosterTab({
    super.key,
    required this.canManage,
    required this.assignmentsNotifier,
    required this.mobileSelectedDateNotifier,
    required this.startDateNotifier,
    required this.endDateNotifier,
    required this.selectedEmployeeIdNotifier,
    required this.selectedShiftIdNotifier,
    required this.onOpenBulkShift,
    required this.onDeleteAssignment,
  });

  List<ShiftAssignment> _filterAssignments({required bool isMobile}) {
    final selectedMobileDate = ShiftDateHelper.dateOnly(
      mobileSelectedDateNotifier.value,
    );
    final rangeStart = ShiftDateHelper.dateOnly(startDateNotifier.value);
    final rangeEnd = ShiftDateHelper.dateOnly(endDateNotifier.value);
    final empFilter = selectedEmployeeIdNotifier.value;
    final shiftFilter = selectedShiftIdNotifier.value;

    return assignmentsNotifier.value.where((item) {
      final d = ShiftDateHelper.dateOnly(item.date);
      if (isMobile) {
        return ShiftDateHelper.isSameDay(d, selectedMobileDate);
      }
      if (d.isBefore(rangeStart) || d.isAfter(rangeEnd)) return false;
      if (empFilter.isNotEmpty && item.employeeId != empFilter) return false;
      if (shiftFilter.isNotEmpty && item.shiftId != shiftFilter) return false;
      return true;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return ResponsiveBuilder(
      mobile: _buildMobileView(),
      tablet: _buildWebView(isDesktop: false),
      desktop: _buildWebView(isDesktop: true),
    );
  }

  Widget _buildMobileView() {
    return ListenableBuilder(
      listenable: Listenable.merge([
        assignmentsNotifier,
        mobileSelectedDateNotifier,
      ]),
      builder: (context, _) {
        final selectedDate = mobileSelectedDateNotifier.value;
        final visible = _filterAssignments(isMobile: true);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildSevenDayStrip(selectedDate),
            const SizedBox(height: AppSpacing.gutterLg),
            if (visible.isEmpty)
              ShiftEmptyStateCard(
                message: 'Belum ada karyawan yang ditugaskan pada tanggal ini.',
                actionLabel: canManage ? 'Bulk Shift' : null,
                onAction: canManage ? onOpenBulkShift : null,
              )
            else
              ...visible.map(
                (item) => Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.gutterMd),
                  child: _buildMobileRosterCard(item),
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _buildSevenDayStrip(DateTime selectedDate) {
    return Semantics(
      label: 'Pilih tanggal',
      child: Row(
        children: List.generate(ShiftAssignmentSampleData.weekDates.length, (
          index,
        ) {
          final day = ShiftAssignmentSampleData.weekDates[index];
          final isSelected = ShiftDateHelper.isSameDay(day, selectedDate);
          return Expanded(
            child: Padding(
              padding: EdgeInsets.only(
                right: index == ShiftAssignmentSampleData.weekDates.length - 1
                    ? 0
                    : AppSpacing.gutterXs,
              ),
              child: InkWell(
                onTap: () => mobileSelectedDateNotifier.value = day,
                borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                child: Container(
                  constraints: const BoxConstraints(minHeight: 56),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppColors.primaryTint
                        : AppColors.surface,
                    borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                    border: Border.all(
                      color: isSelected
                          ? AppColors.primary
                          : AppColors.outlineVariant,
                      width: isSelected ? 1.5 : 1,
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        ShiftDateHelper.shortWeekday(day),
                        style: AppTypography.labelSm.copyWith(
                          color: isSelected
                              ? AppColors.primary
                              : AppColors.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        ShiftDateHelper.dayTwoDigits(day),
                        style: AppTypography.labelLg.copyWith(
                          color: isSelected
                              ? AppColors.primary
                              : AppColors.onSurface,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildMobileRosterCard(ShiftAssignment item) {
    final pillText = item.isOvernight
        ? '${item.shiftName} · ${item.compactHours} · Lintas Hari'
        : '${item.shiftName} · ${item.compactHours}';

    return Container(
      padding: const EdgeInsets.all(AppSpacing.gutterLg),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(color: AppColors.outlineVariant),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: AppSpacing.gutterSm,
                  runSpacing: AppSpacing.gutterXs,
                  children: [
                    Text(item.employeeName, style: AppTypography.titleMd),
                    Text(
                      item.employeeNik,
                      style: AppTypography.monoSm.copyWith(
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.gutterXs),
                ShiftPillBadge(
                  label: pillText,
                  tone: item.isOvernight
                      ? ShiftPillTone.warning
                      : ShiftPillTone.success,
                ),
              ],
            ),
          ),
          if (canManage) ...[
            const SizedBox(width: AppSpacing.gutterSm),
            TextButton(
              onPressed: () => onDeleteAssignment(item),
              style: TextButton.styleFrom(
                minimumSize: const Size(0, 44),
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.gutterSm,
                ),
              ),
              child: Text(
                'Hapus',
                style: AppTypography.labelSm.copyWith(color: AppColors.error),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildWebView({required bool isDesktop}) {
    return ListenableBuilder(
      listenable: Listenable.merge([
        assignmentsNotifier,
        startDateNotifier,
        endDateNotifier,
        selectedEmployeeIdNotifier,
        selectedShiftIdNotifier,
      ]),
      builder: (context, _) {
        final visible = _filterAssignments(isMobile: false);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildWebFilterBar(context, isDesktop: isDesktop),
            const SizedBox(height: AppSpacing.gutterLg),
            if (visible.isEmpty)
              ShiftEmptyStateCard(
                message: 'Belum ada penugasan shift pada rentang/filter ini.',
                actionLabel: canManage ? 'Bulk Shift' : null,
                onAction: canManage ? onOpenBulkShift : null,
              )
            else
              ShiftDataTableCard(
                columns: [
                  DataColumn(
                    label: Text('Tanggal', style: AppTypography.labelSm),
                  ),
                  DataColumn(
                    label: Text('Shift (Jam)', style: AppTypography.labelSm),
                  ),
                  DataColumn(
                    label: Text('Karyawan (NIK)', style: AppTypography.labelSm),
                  ),
                  if (canManage)
                    DataColumn(
                      numeric: true,
                      label: Text('Aksi', style: AppTypography.labelSm),
                    ),
                ],
                rows: visible.map(_buildWebRow).toList(),
              ),
          ],
        );
      },
    );
  }

  Widget _buildWebFilterBar(BuildContext context, {required bool isDesktop}) {
    final dateRangeRow = Row(
      children: [
        Expanded(
          child: ShiftDatePickerField(
            date: startDateNotifier.value,
            semanticsLabel: 'Minggu mulai',
            onDateSelected: (picked) => startDateNotifier.value = picked,
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.gutterSm),
          child: Text(
            '–',
            style: AppTypography.bodyMd.copyWith(
              color: AppColors.onSurfaceVariant,
            ),
          ),
        ),
        Expanded(
          child: ShiftDatePickerField(
            date: endDateNotifier.value,
            semanticsLabel: 'Minggu akhir',
            onDateSelected: (picked) => endDateNotifier.value = picked,
          ),
        ),
      ],
    );

    final employeeDropdown = ShiftFilterDropdown<String>(
      value: selectedEmployeeIdNotifier.value,
      items: [
        const DropdownMenuItem(value: '', child: Text('Karyawan: Semua')),
        ...ShiftAssignmentSampleData.employees.map(
          (emp) =>
              DropdownMenuItem(value: emp.id, child: Text(emp.displayWithNik)),
        ),
      ],
      onChanged: (val) => selectedEmployeeIdNotifier.value = val ?? '',
    );

    final shifts = context.watch<ShiftProvider>().shifts;
    final selectedShiftId = shifts.any((s) => s.id == selectedShiftIdNotifier.value)
        ? selectedShiftIdNotifier.value
        : '';

    final shiftDropdown = ShiftFilterDropdown<String>(
      value: selectedShiftId,
      items: [
        const DropdownMenuItem(value: '', child: Text('Shift: Semua')),
        ...shifts.map(
          (shift) => DropdownMenuItem(value: shift.id, child: Text(shift.name)),
        ),
      ],
      onChanged: (val) => selectedShiftIdNotifier.value = val ?? '',
    );

    return Container(
      padding: const EdgeInsets.all(AppSpacing.gutterMd),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(color: AppColors.outlineVariant),
      ),
      child: isDesktop
          ? Row(
              children: [
                Expanded(flex: 5, child: dateRangeRow),
                const SizedBox(width: AppSpacing.gutterMd),
                Expanded(flex: 4, child: employeeDropdown),
                const SizedBox(width: AppSpacing.gutterMd),
                Expanded(flex: 3, child: shiftDropdown),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                dateRangeRow,
                const SizedBox(height: AppSpacing.gutterMd),
                Row(
                  children: [
                    Expanded(flex: 5, child: employeeDropdown),
                    const SizedBox(width: AppSpacing.gutterMd),
                    Expanded(flex: 4, child: shiftDropdown),
                  ],
                ),
              ],
            ),
    );
  }

  DataRow _buildWebRow(ShiftAssignment item) {
    return DataRow(
      cells: [
        DataCell(
          Text(
            ShiftDateHelper.formatDayDate(item.date),
            style: AppTypography.bodyMd.copyWith(
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
        DataCell(
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: AppSpacing.gutterSm,
            runSpacing: AppSpacing.gutterXs,
            children: [
              Text(item.shiftName, style: AppTypography.labelLg),
              Text(
                item.shiftHours,
                style: AppTypography.labelSm.copyWith(
                  color: AppColors.onSurfaceVariant,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              if (item.isOvernight) ShiftPillBadge.overnight(),
            ],
          ),
        ),
        DataCell(
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: AppSpacing.gutterSm,
            runSpacing: AppSpacing.gutterXs,
            children: [
              Text(item.employeeName, style: AppTypography.labelLg),
              Text(
                item.employeeNik,
                style: AppTypography.monoSm.copyWith(
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
        ),
        if (canManage)
          DataCell(
            TextButton(
              onPressed: () => onDeleteAssignment(item),
              style: TextButton.styleFrom(
                minimumSize: const Size(0, 32),
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.gutterSm,
                ),
              ),
              child: Text(
                'Hapus',
                style: AppTypography.labelSm.copyWith(color: AppColors.error),
              ),
            ),
          ),
      ],
    );
  }
}

/// Membuka modal dialog "Tugaskan Shift (Bulk)" berbasis [ValueNotifier] tanpa `setState`.
Future<List<ShiftAssignment>?> showBulkShiftModal(
  BuildContext context, {
  required List<ShiftAssignment> existingAssignments,
}) {
  final availableShifts = context.read<ShiftProvider>().shifts;
  return showDialog<List<ShiftAssignment>?>(
    context: context,
    barrierDismissible: false,
    builder: (_) => _BulkShiftDialog(
      availableShifts: availableShifts,
      existingAssignments: existingAssignments,
    ),
  );
}

class _BulkShiftDialog extends StatefulWidget {
  final List<Shift> availableShifts;
  final List<ShiftAssignment> existingAssignments;

  const _BulkShiftDialog({
    required this.availableShifts,
    required this.existingAssignments,
  });

  @override
  State<_BulkShiftDialog> createState() => _BulkShiftDialogState();
}

class _BulkShiftDialogState extends State<_BulkShiftDialog> {
  late final ValueNotifier<String> _selectedShiftIdNotifier;
  late final ValueNotifier<DateTime> _fromDateNotifier;
  late final ValueNotifier<DateTime> _toDateNotifier;
  late final ValueNotifier<Set<String>> _selectedEmployeeIdsNotifier;
  late final ValueNotifier<String> _searchQueryNotifier;
  late final ValueNotifier<String?> _collisionErrorNotifier;
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    final activeShifts = widget.availableShifts.where((s) => s.isActive);
    final defaultShiftId = activeShifts.isNotEmpty
        ? activeShifts.first.id
        : (widget.availableShifts.isNotEmpty
              ? widget.availableShifts.first.id
              : '');
    _selectedShiftIdNotifier = ValueNotifier(defaultShiftId);
    _fromDateNotifier = ValueNotifier(DateTime(2026, 12, 4));
    _toDateNotifier = ValueNotifier(DateTime(2026, 12, 10));
    _selectedEmployeeIdsNotifier = ValueNotifier({'budi', 'siti'});
    _searchQueryNotifier = ValueNotifier('');
    _collisionErrorNotifier = ValueNotifier(null);
  }

  @override
  void dispose() {
    _selectedShiftIdNotifier.dispose();
    _fromDateNotifier.dispose();
    _toDateNotifier.dispose();
    _selectedEmployeeIdsNotifier.dispose();
    _searchQueryNotifier.dispose();
    _collisionErrorNotifier.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _toggleCollisionSimulation() {
    if (_collisionErrorNotifier.value != null) {
      _collisionErrorNotifier.value = null;
    } else {
      _collisionErrorNotifier.value = 'Bentrok jadwal: Agus Salim sudah memiliki Shift Malam (22:00–06:00) yang melewati tengah malam pada tanggal tersebut.';
    }
  }

  void _toggleSelectAll(bool selectAll) {
    if (selectAll) {
      _selectedEmployeeIdsNotifier.value = ShiftAssignmentSampleData.employees
          .map((e) => e.id)
          .toSet();
    } else {
      _selectedEmployeeIdsNotifier.value = <String>{};
    }
  }

  void _toggleEmployee(String id) {
    final next = Set<String>.from(_selectedEmployeeIdsNotifier.value);
    if (!next.add(id)) {
      next.remove(id);
    }
    _selectedEmployeeIdsNotifier.value = next;
  }

  void _submit() {
    if (widget.availableShifts.isEmpty ||
        _selectedShiftIdNotifier.value.isEmpty) {
      _collisionErrorNotifier.value =
          'Belum ada master shift yang tersedia untuk ditugaskan.';
      return;
    }

    final selectedIds = _selectedEmployeeIdsNotifier.value;
    if (selectedIds.isEmpty) {
      _collisionErrorNotifier.value =
          'Pilih minimal satu karyawan sebelum menyimpan penugasan.';
      return;
    }

    final fromDate = ShiftDateHelper.dateOnly(_fromDateNotifier.value);
    final toDate = ShiftDateHelper.dateOnly(_toDateNotifier.value);
    if (toDate.isBefore(fromDate)) {
      _collisionErrorNotifier.value =
          'Tanggal akhir tidak boleh lebih awal dari tanggal mulai.';
      return;
    }

    final shift = widget.availableShifts.firstWhere(
      (s) => s.id == _selectedShiftIdNotifier.value,
      orElse: () => widget.availableShifts.first,
    );

    final created = <ShiftAssignment>[];
    var cursor = fromDate;
    while (!cursor.isAfter(toDate)) {
      for (final empId in selectedIds) {
        final emp = ShiftAssignmentSampleData.employees.firstWhere(
          (e) => e.id == empId,
        );
        final conflict = widget.existingAssignments.where((a) {
          return a.employeeId == empId &&
              ShiftDateHelper.isSameDay(a.date, cursor) &&
              (a.isOvernight || shift.isOvernight);
        }).firstOrNull;
        if (conflict != null) {
          _collisionErrorNotifier.value =
              'Bentrok jadwal: ${emp.name} sudah memiliki ${conflict.shiftName} (${conflict.compactHours}) yang melewati tengah malam pada tanggal tersebut.';
          return;
        }

        created.add(
          ShiftAssignment(
            id: 'ros-${cursor.toIso8601String()}-$empId-${shift.id}',
            date: cursor,
            shiftId: shift.id,
            shiftName: shift.name,
            shiftHours: shift.timeRangeLabel,
            compactHours: shift.compactRangeLabel,
            isOvernight: shift.isOvernight,
            employeeId: emp.id,
            employeeName: emp.name,
            employeeNik: emp.nik,
          ),
        );
      }
      cursor = cursor.add(const Duration(days: 1));
    }

    Navigator.of(context).pop(created);
  }

  @override
  Widget build(BuildContext context) {
    final shifts = widget.availableShifts
        .where((s) => s.isActive || s.id == _selectedShiftIdNotifier.value)
        .map(
          (s) => DropdownMenuItem(
            value: s.id,
            child: Text(
              s.isOvernight
                  ? '${s.name} (${s.compactRangeLabel} · Lintas Hari)'
                  : '${s.name} (${s.compactRangeLabel})',
              overflow: TextOverflow.ellipsis,
            ),
          ),
        )
        .toList();

    return Dialog(
      backgroundColor: AppColors.surface,
      insetPadding: const EdgeInsets.all(AppSpacing.gutterLg),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        side: const BorderSide(color: AppColors.outlineVariant),
      ),
      clipBehavior: Clip.antiAlias,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: 540,
          maxHeight: MediaQuery.sizeOf(context).height * 0.9,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.gutterXl,
                vertical: AppSpacing.gutterLg,
              ),
              decoration: const BoxDecoration(
                border: Border(
                  bottom: BorderSide(color: AppColors.outlineVariant),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'Tugaskan Shift (Bulk)',
                      style: AppTypography.titleMd.copyWith(
                        fontSize: 20,
                        height: 28 / 20,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, size: 20),
                    tooltip: 'Tutup modal',
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppSpacing.gutterXl),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ValueListenableBuilder<String?>(
                      valueListenable: _collisionErrorNotifier,
                      builder: (_, errorMsg, _) {
                        if (errorMsg == null) return const SizedBox.shrink();
                        return Container(
                          margin: const EdgeInsets.only(
                            bottom: AppSpacing.gutterLg,
                          ),
                          padding: const EdgeInsets.all(AppSpacing.gutterMd),
                          decoration: BoxDecoration(
                            color: AppColors.statusDangerBg,
                            borderRadius: BorderRadius.circular(
                              AppSpacing.radiusDefault,
                            ),
                            border: Border.all(
                              color: AppColors.statusDangerBorder,
                            ),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Icon(
                                Icons.error_outline,
                                size: 18,
                                color: AppColors.error,
                              ),
                              const SizedBox(width: AppSpacing.gutterSm),
                              Expanded(
                                child: Text(
                                  errorMsg,
                                  style: AppTypography.labelSm.copyWith(
                                    color: AppColors.error,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                    ValueListenableBuilder<String>(
                      valueListenable: _selectedShiftIdNotifier,
                      builder: (_, selectedId, _) {
                        final dropdownItems = shifts.isNotEmpty
                            ? shifts
                            : const [
                                DropdownMenuItem(
                                  value: '',
                                  child: Text('Belum ada data shift'),
                                ),
                              ];
                        return AppDropdown<String>(
                          label: '1. Pilih Shift',
                          value: shifts.isNotEmpty ? selectedId : '',
                          items: dropdownItems,
                          onChanged: shifts.isNotEmpty
                              ? (val) {
                                  if (val != null) {
                                    _selectedShiftIdNotifier.value = val;
                                  }
                                }
                              : null,
                        );
                      },
                    ),
                    const SizedBox(height: AppSpacing.gutterLg),
                    Text('2. Rentang Tanggal', style: AppTypography.labelLg),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Expanded(
                          child: ValueListenableBuilder<DateTime>(
                            valueListenable: _fromDateNotifier,
                            builder: (_, date, _) => ShiftDatePickerField(
                              date: date,
                              semanticsLabel: 'Dari tanggal',
                              onDateSelected: (picked) =>
                                  _fromDateNotifier.value = picked,
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.gutterSm),
                        Expanded(
                          child: ValueListenableBuilder<DateTime>(
                            valueListenable: _toDateNotifier,
                            builder: (_, date, _) => ShiftDatePickerField(
                              date: date,
                              semanticsLabel: 'Sampai tanggal',
                              onDateSelected: (picked) =>
                                  _toDateNotifier.value = picked,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.gutterLg),
                    ListenableBuilder(
                      listenable: Listenable.merge([
                        _selectedEmployeeIdsNotifier,
                        _searchQueryNotifier,
                      ]),
                      builder: (context, _) {
                        final selectedIds = _selectedEmployeeIdsNotifier.value;
                        final allSelected =
                            selectedIds.length ==
                            ShiftAssignmentSampleData.employees.length;
                        final query = _searchQueryNotifier.value
                            .trim()
                            .toLowerCase();
                        final filteredEmps = ShiftAssignmentSampleData.employees
                            .where((emp) {
                              if (query.isEmpty) return true;
                              return emp.name.toLowerCase().contains(query) ||
                                  emp.nik.toLowerCase().contains(query);
                            })
                            .toList();

                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  '3. Pilih Karyawan',
                                  style: AppTypography.labelLg,
                                ),
                                InkWell(
                                  onTap: () => _toggleSelectAll(!allSelected),
                                  borderRadius: BorderRadius.circular(
                                    AppRadius.small,
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Checkbox(
                                        value: allSelected,
                                        activeColor: AppColors.primary,
                                        materialTapTargetSize:
                                            MaterialTapTargetSize.shrinkWrap,
                                        onChanged: (val) =>
                                            _toggleSelectAll(val ?? false),
                                      ),
                                      Text(
                                        'Pilih Semua',
                                        style: AppTypography.labelSm.copyWith(
                                          color: AppColors.primary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.gutterSm),
                            ShiftSearchField(
                              controller: _searchController,
                              hintText: 'Cari nama atau NIK...',
                              onChanged: (val) =>
                                  _searchQueryNotifier.value = val,
                            ),
                            const SizedBox(height: AppSpacing.gutterSm),
                            Container(
                              constraints: const BoxConstraints(maxHeight: 168),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(
                                  AppSpacing.radiusLg,
                                ),
                                border: Border.all(
                                  color: AppColors.outlineVariant,
                                ),
                              ),
                              child: ListView.separated(
                                shrinkWrap: true,
                                itemCount: filteredEmps.length,
                                separatorBuilder: (_, _) => const Divider(
                                  height: 1,
                                  color: AppColors.outlineVariant,
                                ),
                                itemBuilder: (_, index) {
                                  final emp = filteredEmps[index];
                                  final checked = selectedIds.contains(emp.id);
                                  return InkWell(
                                    onTap: () => _toggleEmployee(emp.id),
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: AppSpacing.gutterMd,
                                        vertical: AppSpacing.gutterSm,
                                      ),
                                      child: Row(
                                        children: [
                                          Checkbox(
                                            value: checked,
                                            activeColor: AppColors.primary,
                                            materialTapTargetSize:
                                                MaterialTapTargetSize
                                                    .shrinkWrap,
                                            onChanged: (_) =>
                                                _toggleEmployee(emp.id),
                                          ),
                                          const SizedBox(
                                            width: AppSpacing.gutterXs,
                                          ),
                                          Expanded(
                                            child: Text(
                                              emp.name,
                                              style: AppTypography.bodyMd,
                                            ),
                                          ),
                                          Text(
                                            emp.nik,
                                            style: AppTypography.monoSm.copyWith(
                                              fontFeatures: const [
                                                FontFeature.tabularFigures(),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.gutterXl,
                vertical: AppSpacing.gutterMd,
              ),
              decoration: const BoxDecoration(
                color: AppColors.surfaceContainerLow,
                border: Border(
                  top: BorderSide(color: AppColors.outlineVariant),
                ),
              ),
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: AppSpacing.gutterSm,
                runSpacing: AppSpacing.gutterSm,
                children: [
                  TextButton(
                    onPressed: _toggleCollisionSimulation,
                    child: Text(
                      'Simulasi Bentrok',
                      style: AppTypography.labelSm.copyWith(
                        color: AppColors.error,
                      ),
                    ),
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      OutlinedButton(
                        onPressed: () => Navigator.of(context).pop(),
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(0, 40),
                          backgroundColor: AppColors.surface,
                          side: const BorderSide(
                            color: AppColors.outlineVariant,
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.gutterLg,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(
                              AppSpacing.radiusDefault,
                            ),
                          ),
                        ),
                        child: Text(
                          'Batal',
                          style: AppTypography.labelLg.copyWith(
                            color: AppColors.onSurface,
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.gutterSm),
                      ElevatedButton(
                        onPressed: _submit,
                        style: ElevatedButton.styleFrom(
                          minimumSize: const Size(0, 40),
                          elevation: 0,
                          backgroundColor: AppColors.primary,
                          foregroundColor: AppColors.onPrimary,
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.gutterLg,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(
                              AppSpacing.radiusDefault,
                            ),
                          ),
                        ),
                        child: Text(
                          'Simpan Penugasan',
                          style: AppTypography.labelLg.copyWith(
                            color: AppColors.onPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
