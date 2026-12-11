import 'package:flutter/material.dart';
import 'package:flutter_hris_app/core/components/app_bottom_sheet.dart';
import 'package:flutter_hris_app/core/components/app_data_table.dart';
import 'package:flutter_hris_app/core/components/app_date_picker_field.dart';
import 'package:flutter_hris_app/core/components/app_dropdown.dart';
import 'package:flutter_hris_app/core/components/app_empty_card.dart';
import 'package:flutter_hris_app/core/components/app_search_field.dart';
import 'package:flutter_hris_app/core/shared/pagination_footer.dart';
import 'package:flutter_hris_app/core/shared/responsive_builder.dart';
import 'package:flutter_hris_app/core/theme/app_theme.dart';
import 'package:flutter_hris_app/modules/employee/presentation/provider/employee_provider.dart';
import 'package:flutter_hris_app/modules/shift/domain/entity/shift_assignment.dart';
import 'package:flutter_hris_app/modules/shift/domain/entity/shift.dart';
import 'package:flutter_hris_app/modules/shift/presentation/provider/shift_provider.dart';
import 'package:flutter_hris_app/modules/shift/presentation/widget/shift_shared_widgets.dart';
import 'package:provider/provider.dart';

/// Tab "Penugasan Shift / Roster" hasil konversi `penugasan_shift_roster_mobile` dan `_web`.
/// Seluruh reaktivitas state dikelola dengan [ValueNotifier] tanpa `setState`.
class RosterTab extends StatefulWidget {
  final bool canManage;
  final ValueNotifier<DateTime> startDateNotifier;
  final ValueNotifier<DateTime> endDateNotifier;
  final ValueNotifier<String> selectedEmployeeIdNotifier;
  final ValueNotifier<String> selectedShiftIdNotifier;
  final VoidCallback onOpenBulkShift;
  final ValueChanged<ShiftAssignment> onDeleteAssignment;
  final TextEditingController searchController;
  final ValueChanged<String> onSearchChanged;
  final Function({
    required DateTime startDate,
    required DateTime endDate,
    required String employeeId,
    required Shift? shift,
  })
  onApply;

  const RosterTab({
    super.key,
    required this.canManage,
    required this.startDateNotifier,
    required this.endDateNotifier,
    required this.selectedEmployeeIdNotifier,
    required this.selectedShiftIdNotifier,
    required this.onOpenBulkShift,
    required this.onDeleteAssignment,
    required this.searchController,
    required this.onSearchChanged,
    required this.onApply,
  });

  @override
  State<RosterTab> createState() => _RosterTabState();
}

class _RosterTabState extends State<RosterTab> {
  late final ShiftProvider _shiftProvider = context.read<ShiftProvider>();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final shiftProvider = context.read<ShiftProvider>();
      if (!shiftProvider.hasLoadedShiftAssignments &&
          !shiftProvider.isLoadingShiftAssignments) {
        shiftProvider.getShiftAssignments(
          startDate: widget.startDateNotifier.value,
          endDate: widget.endDateNotifier.value,
          page: 1,
        );
      }
      if (!shiftProvider.hasLoadedShiftOptions &&
          !shiftProvider.isLoadingShiftOptions) {
        shiftProvider.getShiftOptions();
      }
      final employeeProvider = context.read<EmployeeProvider>();
      if (!employeeProvider.hasLoadedEmployeeOptions &&
          !employeeProvider.isLoadingEmployeeOptions) {
        employeeProvider.getActiveEmployeeOptions();
      }
    });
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
    return Consumer<ShiftProvider>(
      builder: (context, provider, _) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _RosterFilterBar(
              isMobile: true,
              startDateNotifier: widget.startDateNotifier,
              endDateNotifier: widget.endDateNotifier,
              selectedEmployeeIdNotifier: widget.selectedEmployeeIdNotifier,
              selectedShiftIdNotifier: widget.selectedShiftIdNotifier,
              onApply: widget.onApply,
              searchController: widget.searchController,
              onSearchChanged: widget.onSearchChanged,
            ),
            const SizedBox(height: AppSpacing.gutterLg),
            if (provider.isLoadingShiftAssignments &&
                provider.shiftAssignments.isEmpty)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(AppSpacing.gutterXl),
                  child: CircularProgressIndicator(),
                ),
              )
            else if (provider.shiftAssignmentError != null &&
                provider.shiftAssignments.isEmpty)
              AppEmptyCard(
                message: provider.shiftAssignmentError!,
                actionLabel: 'Coba Lagi',
                onAction: () =>
                    context.read<ShiftProvider>().getShiftAssignments(page: 1),
              )
            else if (provider.shiftAssignments.isEmpty)
              AppEmptyCard(
                message: 'Belum ada karyawan yang ditugaskan pada tanggal ini.',
                actionLabel: widget.canManage ? 'Bulk Shift' : null,
                onAction: widget.canManage ? widget.onOpenBulkShift : null,
              )
            else ...[
              for (var i = 0; i < provider.shiftAssignments.length; i++) ...[
                _RoasterMobileCard(
                  provider.shiftAssignments[i],
                  widget.canManage,
                  widget.onDeleteAssignment,
                ),
                if (i < provider.shiftAssignments.length - 1)
                  const SizedBox(height: AppSpacing.gutterMd),
              ],
              const SizedBox(height: AppSpacing.gutterMd),
              MobileInfinitePaginationFooter(
                isLoadingMore: provider.isLoadingMoreShiftAssignments,
                hasMore: provider.hasMoreShiftAssignments,
                visibleCount: provider.shiftAssignments.length,
                totalCount: provider.shiftAssignmentTotal,
                loadingText: 'Memuat shift berikutnya...',
                onLoadMore: provider.loadMoreShiftAssignments,
              ),
            ],
          ],
        );
      },
    );
  }

  Widget _buildWebView({required bool isDesktop}) {
    return ListenableBuilder(
      listenable: Listenable.merge([
        widget.startDateNotifier,
        widget.endDateNotifier,
        widget.selectedEmployeeIdNotifier,
        widget.selectedShiftIdNotifier,
      ]),
      builder: (context, _) {
        return Consumer<ShiftProvider>(
          builder: (context, provider, _) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _RosterFilterBar(
                  isDesktop: isDesktop,
                  startDateNotifier: widget.startDateNotifier,
                  endDateNotifier: widget.endDateNotifier,
                  selectedEmployeeIdNotifier: widget.selectedEmployeeIdNotifier,
                  selectedShiftIdNotifier: widget.selectedShiftIdNotifier,
                  onApply: widget.onApply,
                  searchController: widget.searchController,
                  onSearchChanged: widget.onSearchChanged,
                ),
                const SizedBox(height: AppSpacing.gutterLg),
                if (provider.isLoadingShiftAssignments &&
                    provider.shiftAssignments.isEmpty)
                  const Center(
                    child: Padding(
                      padding: EdgeInsets.all(AppSpacing.gutterXl),
                      child: CircularProgressIndicator(),
                    ),
                  )
                else if (provider.shiftAssignmentError != null &&
                    provider.shiftAssignments.isEmpty)
                  AppEmptyCard(
                    message: provider.shiftAssignmentError!,
                    actionLabel: 'Coba Lagi',
                    onAction: () => context
                        .read<ShiftProvider>()
                        .getShiftAssignments(page: 1),
                  )
                else if (provider.shiftAssignments.isEmpty)
                  AppEmptyCard(
                    message:
                        'Belum ada penugasan shift pada rentang/filter ini.',
                    actionLabel: widget.canManage ? 'Bulk Shift' : null,
                    onAction: widget.canManage ? widget.onOpenBulkShift : null,
                  )
                else
                  _buildWebTableCard(provider),
              ],
            );
          },
        );
      },
    );
  }

  DataRow _buildWebRow(ShiftAssignment item) {
    return DataRow(
      cells: [
        DataCell(
          Text(
            AppDatePickerHelper.formatDayDate(item.date),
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
                item.compactHours,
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
              Text(item.employeeNik, style: AppTypography.labelSm),
            ],
          ),
        ),
        if (widget.canManage)
          DataCell(
            TextButton(
              onPressed: () => widget.onDeleteAssignment(item),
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

  Widget _buildWebTableCard(ShiftProvider provider) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(color: AppColors.outlineVariant),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppDataTable(
            columns: [
              DataColumn(label: Text('Tanggal', style: AppTypography.labelSm)),
              DataColumn(
                label: Text('Shift (Jam)', style: AppTypography.labelSm),
              ),
              DataColumn(
                label: Text('Karyawan (NIK)', style: AppTypography.labelSm),
              ),
              if (widget.canManage)
                DataColumn(
                  numeric: true,
                  label: Text('Aksi', style: AppTypography.labelSm),
                ),
            ],
            rows: provider.shiftAssignments.map(_buildWebRow).toList(),
          ),
          WebPaginationFooter(
            currentPage: provider.shiftAssignmentCurrentPage,
            totalPages: provider.totalShiftAssignmentPages,
            visibleCount: provider.shiftAssignments.length,
            totalCount: provider.shiftAssignmentTotal,
            limit: provider.shiftAssignmentLimit,
            isLoading: provider.isLoadingShiftAssignments,
            hasPreviousPage: provider.hasShiftAssignmentPreviousPage,
            hasNextPage: provider.hasShiftAssignmentNextPage,
            onPreviousPage: provider.previousShiftAssignmentPage,
            onNextPage: provider.nextShiftAssignmentPage,
            onGoToPage: provider.goToPageShiftAssignment,
          ),
        ],
      ),
    );
  }
}

/// Membuka modal dialog "Tugaskan Shift (Bulk)" berbasis [ValueNotifier] tanpa `setState`.
Future<List<ShiftAssignment>?> showBulkShiftModal(BuildContext context) {
  return showDialog<List<ShiftAssignment>?>(
    context: context,
    barrierDismissible: false,
    builder: (_) => const _BulkShiftDialog(),
  );
}

class _BulkShiftDialog extends StatefulWidget {
  const _BulkShiftDialog();

  @override
  State<_BulkShiftDialog> createState() => _BulkShiftDialogState();
}

class _BulkShiftDialogState extends State<_BulkShiftDialog> {
  late final ShiftProvider _shiftProvider = context.read<ShiftProvider>();
  late final EmployeeProvider _employeeProvider = context
      .read<EmployeeProvider>();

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
    final List<Shift> initialShifts = _shiftProvider.activeShiftOptions;
    final defaultShiftId = initialShifts.isNotEmpty
        ? initialShifts.first.id
        : '';
    _selectedShiftIdNotifier = ValueNotifier(defaultShiftId);
    _fromDateNotifier = ValueNotifier(DateTime(2026, 12, 4));
    _toDateNotifier = ValueNotifier(DateTime(2026, 12, 10));
    _selectedEmployeeIdsNotifier = ValueNotifier(<String>{});
    _searchQueryNotifier = ValueNotifier('');
    _collisionErrorNotifier = ValueNotifier(null);

    _shiftProvider.addListener(_syncDefaultShiftSelection);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _shiftProvider.getShiftOptions();
      _employeeProvider.getActiveEmployeeOptions();
    });
  }

  void _syncDefaultShiftSelection() {
    final options = _shiftProvider.activeShiftOptions;
    if (options.isNotEmpty &&
        !options.any((s) => s.id == _selectedShiftIdNotifier.value)) {
      _selectedShiftIdNotifier.value = options.first.id;
    }
  }

  @override
  void dispose() {
    _shiftProvider.removeListener(_syncDefaultShiftSelection);
    _selectedShiftIdNotifier.dispose();
    _fromDateNotifier.dispose();
    _toDateNotifier.dispose();
    _selectedEmployeeIdsNotifier.dispose();
    _searchQueryNotifier.dispose();
    _collisionErrorNotifier.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _toggleSelectAll(bool selectAll) {
    if (selectAll) {
      _selectedEmployeeIdsNotifier.value = _employeeProvider
          .activeEmployeeOptions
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
    final availableShifts = _shiftProvider.activeShiftOptions;
    if (availableShifts.isEmpty || _selectedShiftIdNotifier.value.isEmpty) {
      _collisionErrorNotifier.value =
          'Belum ada master shift yang tersedia untuk ditugaskan.';
      return;
    }

    final employees = _employeeProvider.activeEmployeeOptions;
    final selectedIds = _selectedEmployeeIdsNotifier.value
        .where((id) => employees.any((e) => e.id == id))
        .toSet();
    if (selectedIds.isEmpty) {
      _collisionErrorNotifier.value =
          'Pilih minimal satu karyawan sebelum menyimpan penugasan.';
      return;
    }

    final fromDate = AppDatePickerHelper.dateOnly(_fromDateNotifier.value);
    final toDate = AppDatePickerHelper.dateOnly(_toDateNotifier.value);
    if (toDate.isBefore(fromDate)) {
      _collisionErrorNotifier.value =
          'Tanggal akhir tidak boleh lebih awal dari tanggal mulai.';
      return;
    }

    final shift = availableShifts.firstWhere(
      (s) => s.id == _selectedShiftIdNotifier.value,
      orElse: () => availableShifts.first,
    );

    final created = <ShiftAssignment>[];
    var cursor = fromDate;
    while (!cursor.isAfter(toDate)) {
      for (final empId in selectedIds) {
        final emp = employees.firstWhere((e) => e.id == empId);

        created.add(
          ShiftAssignment(
            id: 'ros-${cursor.toIso8601String()}-$empId-${shift.id}',
            date: cursor,
            employeeNik: emp.nik,
            shiftId: shift.id,
            shiftName: shift.name,
            startTime: Shift.formatTimeOfDay(shift.startTime),
            endTime: Shift.formatTimeOfDay(shift.endTime),
            isOvernight: shift.isOvernight,
            employeeId: emp.id,
            employeeName: emp.name,
          ),
        );
      }
      cursor = cursor.add(const Duration(days: 1));
    }

    Navigator.of(context).pop(created);
  }

  @override
  Widget build(BuildContext context) {
    final shiftProvider = context.watch<ShiftProvider>();
    final availableShifts = shiftProvider.activeShiftOptions;
    final shifts = availableShifts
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

    final employeeProvider = context.watch<EmployeeProvider>();
    final employees = employeeProvider.activeEmployeeOptions;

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
                    if (shiftProvider.isLoadingShiftOptions &&
                        availableShifts.isEmpty)
                      Container(
                        padding: const EdgeInsets.all(AppSpacing.gutterMd),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceContainerLow,
                          borderRadius: BorderRadius.circular(
                            AppSpacing.radiusDefault,
                          ),
                          border: Border.all(color: AppColors.outlineVariant),
                        ),
                        child: Row(
                          children: [
                            const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                            const SizedBox(width: AppSpacing.gutterSm),
                            Text(
                              'Memuat daftar master shift...',
                              style: AppTypography.bodyMd.copyWith(
                                color: AppColors.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      )
                    else if (shiftProvider.shiftOptionsError != null &&
                        availableShifts.isEmpty)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.gutterMd,
                          vertical: AppSpacing.gutterSm,
                        ),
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
                          children: [
                            Expanded(
                              child: Text(
                                shiftProvider.shiftOptionsError!,
                                style: AppTypography.labelSm.copyWith(
                                  color: AppColors.error,
                                ),
                              ),
                            ),
                            TextButton(
                              onPressed: () => _shiftProvider.getShiftOptions(
                                forceRefresh: true,
                              ),
                              child: const Text('Muat Ulang'),
                            ),
                          ],
                        ),
                      )
                    else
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
                          final validValue =
                              shifts.isNotEmpty &&
                                  availableShifts.any((s) => s.id == selectedId)
                              ? selectedId
                              : (shifts.isNotEmpty
                                    ? availableShifts.first.id
                                    : '');
                          return AppLabeledDropdown<String>(
                            label: '1. Pilih Shift',
                            value: validValue,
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
                            builder: (_, date, _) => AppDatePickerField(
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
                            builder: (_, date, _) => AppDatePickerField(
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
                            employees.isNotEmpty &&
                            employees.every((e) => selectedIds.contains(e.id));
                        final query = _searchQueryNotifier.value
                            .trim()
                            .toLowerCase();
                        final filteredEmps = employees.where((emp) {
                          if (query.isEmpty) return true;
                          return emp.name.toLowerCase().contains(query) ||
                              emp.nik.toLowerCase().contains(query);
                        }).toList();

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
                                  onTap: employees.isNotEmpty
                                      ? () => _toggleSelectAll(!allSelected)
                                      : null,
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
                                        onChanged: employees.isNotEmpty
                                            ? (val) =>
                                                  _toggleSelectAll(val ?? false)
                                            : null,
                                      ),
                                      Text(
                                        'Pilih Semua',
                                        style: AppTypography.labelSm.copyWith(
                                          color: employees.isNotEmpty
                                              ? AppColors.primary
                                              : AppColors.onSurfaceVariant,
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
                              child:
                                  employeeProvider.isLoadingEmployeeOptions &&
                                      employees.isEmpty
                                  ? const Padding(
                                      padding: EdgeInsets.all(
                                        AppSpacing.gutterLg,
                                      ),
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          SizedBox(
                                            width: 16,
                                            height: 16,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                            ),
                                          ),
                                          SizedBox(width: AppSpacing.gutterSm),
                                          Text('Memuat daftar karyawan...'),
                                        ],
                                      ),
                                    )
                                  : employeeProvider.employeeOptionsError !=
                                            null &&
                                        employees.isEmpty
                                  ? Padding(
                                      padding: const EdgeInsets.all(
                                        AppSpacing.gutterMd,
                                      ),
                                      child: Column(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Text(
                                            employeeProvider
                                                .employeeOptionsError!,
                                            textAlign: TextAlign.center,
                                            style: AppTypography.labelSm
                                                .copyWith(
                                                  color: AppColors.error,
                                                ),
                                          ),
                                          TextButton(
                                            onPressed: () => _employeeProvider
                                                .getActiveEmployeeOptions(
                                                  forceRefresh: true,
                                                ),
                                            child: const Text('Coba Lagi'),
                                          ),
                                        ],
                                      ),
                                    )
                                  : filteredEmps.isEmpty
                                  ? Padding(
                                      padding: const EdgeInsets.all(
                                        AppSpacing.gutterLg,
                                      ),
                                      child: Text(
                                        employees.isEmpty
                                            ? 'Belum ada data karyawan aktif.'
                                            : 'Karyawan tidak ditemukan.',
                                        textAlign: TextAlign.center,
                                        style: AppTypography.bodyMd.copyWith(
                                          color: AppColors.onSurfaceVariant,
                                        ),
                                      ),
                                    )
                                  : ListView.separated(
                                      shrinkWrap: true,
                                      itemCount: filteredEmps.length,
                                      separatorBuilder: (_, _) => const Divider(
                                        height: 1,
                                        color: AppColors.outlineVariant,
                                      ),
                                      itemBuilder: (_, index) {
                                        final emp = filteredEmps[index];
                                        final checked = selectedIds.contains(
                                          emp.id,
                                        );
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
                                                  activeColor:
                                                      AppColors.primary,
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
                                                  style: AppTypography.monoSm
                                                      .copyWith(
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
              child: Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  OutlinedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(0, 40),
                      backgroundColor: AppColors.surface,
                      side: const BorderSide(color: AppColors.outlineVariant),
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
            ),
          ],
        ),
      ),
    );
  }
}

class _RoasterMobileCard extends StatelessWidget {
  final ShiftAssignment item;
  final bool canManage;
  final ValueChanged<ShiftAssignment> onDeleteAssignment;

  const _RoasterMobileCard(this.item, this.canManage, this.onDeleteAssignment);

  @override
  Widget build(BuildContext context) {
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
}

class _RosterFilterBar extends StatelessWidget {
  final ValueNotifier<DateTime> startDateNotifier;
  final ValueNotifier<DateTime> endDateNotifier;
  final ValueNotifier<String> selectedEmployeeIdNotifier;
  final ValueNotifier<String> selectedShiftIdNotifier;

  final bool isDesktop;
  final bool isMobile;

  final TextEditingController searchController;
  final ValueChanged<String> onSearchChanged;

  final Function({
    required DateTime startDate,
    required DateTime endDate,
    required String employeeId,
    required Shift? shift,
  })
  onApply;

  const _RosterFilterBar({
    required this.onApply,
    required this.startDateNotifier,
    required this.endDateNotifier,
    required this.selectedEmployeeIdNotifier,
    required this.selectedShiftIdNotifier,
    this.isDesktop = false,
    this.isMobile = false,
    required this.searchController,
    required this.onSearchChanged,
  });

  @override
  Widget build(BuildContext context) {
    if (isMobile) {
      return IntrinsicHeight(
        child: Row(
          children: [
            Expanded(child: _buildSearchBar()),
            const SizedBox(width: AppSpacing.gutterMd),
            Material(
              borderRadius: BorderRadius.circular(AppSpacing.radiusDefault),
              child: InkWell(
                onTap: () => _showFilterBottomSheet(context),
                borderRadius: BorderRadius.circular(AppSpacing.radiusDefault),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.gutterMd,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(
                      AppSpacing.radiusDefault,
                    ),
                    border: Border.all(
                      color: AppColors.outlineVariant,
                      width: 1.1,
                    ),
                  ),
                  child: const Center(
                    child: Icon(Icons.filter_alt_outlined, size: 18),
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(AppSpacing.gutterMd),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(color: AppColors.outlineVariant),
      ),
      child: isDesktop
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildSearchBar(),
                const SizedBox(height: AppSpacing.gutterMd),
                Row(
                  children: [
                    Expanded(flex: 5, child: _buildDateRangePicker()),
                    const SizedBox(width: AppSpacing.gutterMd),
                    Expanded(flex: 4, child: _buildEmployeePicker(context)),
                    const SizedBox(width: AppSpacing.gutterMd),
                    Expanded(flex: 3, child: _buildShiftPicker(context)),
                  ],
                ),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildSearchBar(),
                const SizedBox(height: AppSpacing.gutterMd),
                _buildDateRangePicker(),
                const SizedBox(height: AppSpacing.gutterMd),
                Row(
                  children: [
                    Expanded(flex: 5, child: _buildEmployeePicker(context)),
                    const SizedBox(width: AppSpacing.gutterMd),
                    Expanded(flex: 4, child: _buildShiftPicker(context)),
                  ],
                ),
              ],
            ),
    );
  }

  Widget _buildSearchBar() {
    return AppSearchField(
      controller: searchController,
      hintText: 'Cari nama karyawan...',
      onChanged: onSearchChanged,
    );
  }

  // Desktop/tablet: perubahan tanggal langsung diterapkan.
  Widget _buildDateRangePicker() {
    return Row(
      children: [
        Expanded(
          child: AppDatePickerField(
            date: startDateNotifier.value,
            semanticsLabel: 'Minggu mulai',
            onDateSelected: (picked) {
              startDateNotifier.value = picked;
              _applyCurrentFilters();
            },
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
          child: AppDatePickerField(
            date: endDateNotifier.value,
            semanticsLabel: 'Minggu akhir',
            onDateSelected: (picked) {
              endDateNotifier.value = picked;
              _applyCurrentFilters();
            },
          ),
        ),
      ],
    );
  }

  Widget _buildEmployeePicker(BuildContext context) {
    final employees = context.watch<EmployeeProvider>().activeEmployeeOptions;

    final selectedEmployeeId =
        employees.any((e) => e.id == selectedEmployeeIdNotifier.value)
        ? selectedEmployeeIdNotifier.value
        : '';

    return AppFilterDropdown<String>(
      value: selectedEmployeeId,
      items: [
        const DropdownMenuItem(value: '', child: Text('Karyawan: Semua')),
        ...employees.map(
          (emp) =>
              DropdownMenuItem(value: emp.id, child: Text(emp.displayWithNIK)),
        ),
      ],
      onChanged: (val) {
        selectedEmployeeIdNotifier.value = val ?? '';
        _applyCurrentFilters();
      },
    );
  }

  Widget _buildShiftPicker(BuildContext context) {
    final shifts = context.watch<ShiftProvider>().activeShiftOptions;

    final selectedShiftId =
        shifts.any((s) => s.id == selectedShiftIdNotifier.value)
        ? selectedShiftIdNotifier.value
        : '';

    return AppFilterDropdown<String>(
      value: selectedShiftId,
      items: [
        const DropdownMenuItem(value: '', child: Text('Shift: Semua')),
        ...shifts.map(
          (shift) => DropdownMenuItem(value: shift.id, child: Text(shift.name)),
        ),
      ],
      onChanged: (val) {
        selectedShiftIdNotifier.value = val ?? '';
        _applyCurrentFilters();
      },
    );
  }

  void _applyCurrentFilters() {
    final shifts = _getCurrentShifts();

    final selectedShift = shifts
        .where((shift) => shift.id == selectedShiftIdNotifier.value)
        .firstOrNull;

    onApply(
      startDate: startDateNotifier.value,
      endDate: endDateNotifier.value,
      employeeId: selectedEmployeeIdNotifier.value,
      shift: selectedShift,
    );
  }

  List<Shift> _getCurrentShifts() {
    // Tidak digunakan untuk mengambil data provider.
    // Method ini sengaja tidak dipakai karena provider membutuhkan context.
    return [];
  }

  void _showFilterBottomSheet(BuildContext context) {
    final employees = context.read<EmployeeProvider>().activeEmployeeOptions;

    final shifts = context.read<ShiftProvider>().activeShiftOptions;

    // Temporary filter values.
    DateTime tempStartDate = startDateNotifier.value;
    DateTime tempEndDate = endDateNotifier.value;
    String tempEmployeeId = selectedEmployeeIdNotifier.value;
    String tempShiftId = selectedShiftIdNotifier.value;

    AppBottomSheet.show(
      context: context,
      title: 'Filter Penugasan Shift',
      content: StatefulBuilder(
        builder: (context, setModalState) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Expanded(
                    child: AppDatePickerField(
                      date: tempStartDate,
                      semanticsLabel: 'Tanggal mulai',
                      onDateSelected: (picked) {
                        setModalState(() {
                          tempStartDate = picked;
                        });
                      },
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.gutterSm,
                    ),
                    child: Text(
                      '–',
                      style: AppTypography.bodyMd.copyWith(
                        color: AppColors.onSurfaceVariant,
                      ),
                    ),
                  ),
                  Expanded(
                    child: AppDatePickerField(
                      date: tempEndDate,
                      semanticsLabel: 'Tanggal akhir',
                      onDateSelected: (picked) {
                        setModalState(() {
                          tempEndDate = picked;
                        });
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.gutterMd),
              AppFilterDropdown<String>(
                value: employees.any((e) => e.id == tempEmployeeId)
                    ? tempEmployeeId
                    : '',
                items: [
                  DropdownMenuItem(
                    value: '',
                    child: Text('Semua Karyawan (${employees.length})'),
                  ),
                  ...employees.map(
                    (emp) => DropdownMenuItem(
                      value: emp.id,
                      child: Text(emp.displayWithNIK),
                    ),
                  ),
                ],
                onChanged: (val) {
                  setModalState(() {
                    tempEmployeeId = val ?? '';
                  });
                },
              ),
              const SizedBox(height: AppSpacing.gutterMd),
              AppFilterDropdown<String>(
                value: shifts.any((s) => s.id == tempShiftId)
                    ? tempShiftId
                    : '',
                items: [
                  DropdownMenuItem(
                    value: '',
                    child: Text('Semua Shift (${shifts.length})'),
                  ),
                  ...shifts.map(
                    (shift) => DropdownMenuItem(
                      value: shift.id,
                      child: Text(shift.name),
                    ),
                  ),
                ],
                onChanged: (val) {
                  setModalState(() {
                    tempShiftId = val ?? '';
                  });
                },
              ),
              const SizedBox(height: AppSpacing.gutterLg),

              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        final now = DateTime.now();

                        // Awal minggu: Senin.
                        final firstDay = DateTime(
                          now.year,
                          now.month,
                          now.day,
                        ).subtract(Duration(days: now.weekday - 1));

                        final lastDay = firstDay.add(const Duration(days: 6));

                        setModalState(() {
                          tempStartDate = firstDay;
                          tempEndDate = lastDay;
                          tempEmployeeId = '';
                          tempShiftId = '';
                        });
                      },
                      child: const Text('Reset'),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.gutterMd),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        // Update filter utama hanya setelah Terapkan.
                        startDateNotifier.value = tempStartDate;
                        endDateNotifier.value = tempEndDate;
                        selectedEmployeeIdNotifier.value = tempEmployeeId;
                        selectedShiftIdNotifier.value = tempShiftId;

                        final selectedShift = shifts
                            .where((shift) => shift.id == tempShiftId)
                            .firstOrNull;

                        onApply(
                          startDate: tempStartDate,
                          endDate: tempEndDate,
                          employeeId: tempEmployeeId,
                          shift: selectedShift,
                        );

                        Navigator.pop(context);
                      },
                      child: const Text('Terapkan'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.space20),
            ],
          );
        },
      ),
    );
  }
}
