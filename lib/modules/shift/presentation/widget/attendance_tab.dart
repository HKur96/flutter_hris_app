import 'package:flutter/material.dart';
import 'package:flutter_hris_app/core/components/app_bottom_sheet.dart';
import 'package:flutter_hris_app/core/components/app_data_table.dart';
import 'package:flutter_hris_app/core/components/app_date_picker_field.dart';
import 'package:flutter_hris_app/core/components/app_dropdown.dart';
import 'package:flutter_hris_app/core/components/app_empty_card.dart';
import 'package:flutter_hris_app/core/components/app_search_field.dart';
import 'package:flutter_hris_app/core/components/app_text_field.dart';
import 'package:flutter_hris_app/core/shared/pagination_footer.dart';
import 'package:flutter_hris_app/core/shared/responsive_builder.dart';
import 'package:flutter_hris_app/core/theme/app_theme.dart';
import 'package:flutter_hris_app/core/utils/date_formatter.dart';
import 'package:flutter_hris_app/modules/employee/presentation/provider/employee_provider.dart';
import 'package:flutter_hris_app/modules/shift/domain/entity/attendance_record.dart';
import 'package:flutter_hris_app/modules/shift/domain/entity/shift_enums.dart';
import 'package:flutter_hris_app/modules/shift/presentation/provider/shift_provider.dart';
import 'package:flutter_hris_app/modules/shift/presentation/widget/shift_shared_widgets.dart';
import 'package:provider/provider.dart';

/// Tab "Data Presensi" hasil konversi `shift_presensi_data_presensi_mobile` dan `_web`.
/// Seluruh reaktivitas state dikelola dengan [ValueNotifier] tanpa `setState`.
class AttendanceTab extends StatefulWidget {
  final bool canManage;
  final ValueNotifier<bool> isShiftNotifier;
  final ValueNotifier<DateTime> startDateNotifier;
  final ValueNotifier<DateTime> endDateNotifier;
  final ValueNotifier<String> selectedEmployeeIdNotifier;
  final ValueNotifier<AttendanceStatus?> selectedStatusNotifier;
  final VoidCallback onAddManual;
  final ValueChanged<AttendanceRecord> onCorrectRecord;
  final ValueChanged<AttendanceRecord> onDetailRecord;
  final Function({
    required DateTime startDate,
    required DateTime endDate,
    required String employeeId,
    required AttendanceStatus? status,
  })
  onApply;
  final TextEditingController searchAttendanceController;
  final Function(String) onSearchChanged;

  const AttendanceTab({
    super.key,
    required this.canManage,
    required this.isShiftNotifier,
    required this.startDateNotifier,
    required this.endDateNotifier,
    required this.selectedEmployeeIdNotifier,
    required this.selectedStatusNotifier,
    required this.onAddManual,
    required this.onCorrectRecord,
    required this.onDetailRecord,
    required this.onApply,
    required this.searchAttendanceController,
    required this.onSearchChanged,
  });

  @override
  State<AttendanceTab> createState() => _AttendanceTabState();
}

class _AttendanceTabState extends State<AttendanceTab> {
  late final ShiftProvider _shiftProvider = context.read<ShiftProvider>();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final shiftProvider = context.read<ShiftProvider>();
      if (!shiftProvider.hasLoadedAttRecords &&
          !shiftProvider.isLoadingAttRecords) {
        shiftProvider.getAttRecords(
          startDate: widget.startDateNotifier.value,
          endDate: widget.endDateNotifier.value,
          page: 1,
        );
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
        return ListenableBuilder(
          listenable: Listenable.merge([
            widget.isShiftNotifier,
            widget.selectedStatusNotifier,
          ]),
          builder: (context, _) {
            final isShift = widget.isShiftNotifier.value;

            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (!isShift) ...[
                  _buildRegularModeBanner(),
                  const SizedBox(height: AppSpacing.gutterMd),
                ],
                _AttendanceFilterBar(
                  isMobile: true,
                  searchController: widget.searchAttendanceController,
                  onSearchChanged: widget.onSearchChanged,
                  onApply: widget.onApply,
                  startDateNotifier: widget.startDateNotifier,
                  endDateNotifier: widget.endDateNotifier,
                  selectedEmployeeIdNotifier: widget.selectedEmployeeIdNotifier,
                  selectedStatusNotifier: widget.selectedStatusNotifier,
                ),
                const SizedBox(height: AppSpacing.gutterLg),
                if (provider.isLoadingAttRecords && provider.attRecords.isEmpty)
                  const Center(
                    child: Padding(
                      padding: EdgeInsets.all(AppSpacing.gutterXl),
                      child: CircularProgressIndicator(),
                    ),
                  )
                else if (provider.attRecordsError != null &&
                    provider.attRecords.isEmpty)
                  AppEmptyCard(
                    message: provider.attRecordsError!,
                    actionLabel: widget.canManage
                        ? 'Catat Presensi Manual'
                        : null,
                    onAction: widget.canManage ? widget.onAddManual : null,
                  )
                else if (provider.attRecords.isEmpty)
                  AppEmptyCard(
                    message:
                        'Belum ada karyawan yang ditugaskan pada tanggal ini.',
                    actionLabel: widget.canManage
                        ? 'Catat Presensi Manual'
                        : null,
                    onAction: widget.canManage ? widget.onAddManual : null,
                  )
                else ...[
                  for (var i = 0; i < provider.attRecords.length; i++) ...[
                    _AttendanceMobileCard(
                      record: provider.attRecords[i],
                      isShift: isShift,
                      canManage: widget.canManage,
                      onCorrectRecord: widget.onCorrectRecord,
                    ),
                    if (i < provider.attRecords.length - 1)
                      const SizedBox(height: AppSpacing.gutterMd),
                  ],
                  const SizedBox(height: AppSpacing.gutterMd),
                  MobileInfinitePaginationFooter(
                    isLoadingMore: provider.isLoadingMoreAttRecords,
                    hasMore: provider.hasMoreAttRecords,
                    visibleCount: provider.attRecords.length,
                    totalCount: provider.attRecordTotal,
                    loadingText: 'Memuat catatan presensi berikutnya...',
                    onLoadMore: provider.loadMoreAttRecords,
                  ),
                ],
              ],
            );
          },
        );
      },
    );
  }

  Widget _buildWebView({required bool isDesktop}) {
    return ListenableBuilder(
      listenable: Listenable.merge([
        widget.isShiftNotifier,
        widget.startDateNotifier,
        widget.endDateNotifier,
        widget.selectedEmployeeIdNotifier,
        widget.selectedStatusNotifier,
      ]),
      builder: (context, _) {
        final isShift = widget.isShiftNotifier.value;

        return Consumer<ShiftProvider>(
          builder: (context, provider, _) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (!isShift) ...[
                  _buildRegularModeBanner(),
                  const SizedBox(height: AppSpacing.gutterLg),
                ],
                _AttendanceFilterBar(
                  searchController: widget.searchAttendanceController,
                  onSearchChanged: widget.onSearchChanged,
                  onApply: widget.onApply,
                  isDesktop: isDesktop,
                  startDateNotifier: widget.startDateNotifier,
                  endDateNotifier: widget.endDateNotifier,
                  selectedEmployeeIdNotifier: widget.selectedEmployeeIdNotifier,
                  selectedStatusNotifier: widget.selectedStatusNotifier,
                ),
                const SizedBox(height: AppSpacing.gutterLg),
                if (provider.isLoadingAttRecords && provider.attRecords.isEmpty)
                  const Center(
                    child: Padding(
                      padding: EdgeInsets.all(AppSpacing.gutterXl),
                      child: CircularProgressIndicator(),
                    ),
                  )
                else if (provider.attRecordsError != null &&
                    provider.attRecords.isEmpty)
                  AppEmptyCard(
                    message: provider.attRecordsError!,
                    actionLabel: widget.canManage
                        ? 'Catat Presensi Manual'
                        : null,
                    onAction: widget.canManage ? widget.onAddManual : null,
                  )
                else if (provider.attRecords.isEmpty)
                  AppEmptyCard(
                    message:
                        'Belum ada catatan presensi pada tanggal/filter ini.',
                    actionLabel: widget.canManage
                        ? 'Catat Presensi Manual'
                        : null,
                    onAction: widget.canManage ? widget.onAddManual : null,
                  )
                else
                  _buildWebTableCard(provider, isShift),
              ],
            );
          },
        );
      },
    );
  }

  Widget _buildRegularModeBanner() {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.gutterLg,
        vertical: AppSpacing.gutterMd,
      ),
      decoration: BoxDecoration(
        color: AppColors.statusInfoBg,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(color: AppColors.statusInfoBorder),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.info_outline, size: 18, color: AppColors.statusInfo),
          const SizedBox(width: AppSpacing.gutterSm),
          Expanded(
            child: Text(
              'Mode Jam Reguler: 08:30 – 17:30 · Istirahat 45 menit (Fitur shift dinonaktifkan)',
              style: AppTypography.bodyMd.copyWith(
                color: AppColors.statusInfo,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWebFilterBar(BuildContext context, {required bool isDesktop}) {
    final dateRangeRow = Row(
      children: [
        Expanded(
          child: AppDatePickerField(
            date: widget.startDateNotifier.value,
            semanticsLabel: 'Tanggal mulai',
            onDateSelected: (picked) => widget.startDateNotifier.value = picked,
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
            date: widget.endDateNotifier.value,
            semanticsLabel: 'Tanggal akhir',
            onDateSelected: (picked) => widget.endDateNotifier.value = picked,
          ),
        ),
      ],
    );

    final employees = context.watch<EmployeeProvider>().activeEmployeeOptions;
    final validEmployeeId =
        employees.any((e) => e.id == widget.selectedEmployeeIdNotifier.value)
        ? widget.selectedEmployeeIdNotifier.value
        : '';

    final employeeDropdown = AppFilterDropdown<String>(
      value: validEmployeeId,
      items: [
        DropdownMenuItem(
          value: '',
          child: Text('Karyawan: Semua (${employees.length})'),
        ),
        ...employees.map(
          (emp) =>
              DropdownMenuItem(value: emp.id, child: Text(emp.displayWithNIK)),
        ),
      ],
      onChanged: (val) => widget.selectedEmployeeIdNotifier.value = val ?? '',
    );

    final statusDropdown = AppFilterDropdown<AttendanceStatus?>(
      value: widget.selectedStatusNotifier.value,
      items: _statusMenuItems(),
      onChanged: (val) => widget.selectedStatusNotifier.value = val,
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
                Expanded(flex: 4, child: dateRangeRow),
                const SizedBox(width: AppSpacing.gutterMd),
                Expanded(flex: 5, child: employeeDropdown),
                const SizedBox(width: AppSpacing.gutterMd),
                Expanded(flex: 3, child: statusDropdown),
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
                    Expanded(flex: 3, child: statusDropdown),
                  ],
                ),
              ],
            ),
    );
  }

  DataRow _buildWebRow(AttendanceRecord record, {required bool isShift}) {
    final shiftLabel = isShift ? record.shiftName : 'Jam Reguler';
    // TODO: Handle compactHours
    final shiftHours = isShift ? record.compactHours : '08:30 – 17:30';
    final tabularStyle = AppTypography.bodyMd.copyWith(
      color: AppColors.onSurface,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    final dashStyle = AppTypography.bodyMd.copyWith(
      color: AppColors.onSurfaceVariant,
    );

    return DataRow(
      cells: [
        DataCell(
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(record.employeeName, style: AppTypography.labelLg),
              Text(record.employeeNik, style: AppTypography.monoSm),
            ],
          ),
        ),
        DataCell(
          Text(
            AppDatePickerHelper.formatShortDate(record.date),
            style: tabularStyle,
          ),
        ),
        DataCell(
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(shiftLabel, style: AppTypography.labelLg),
              Text(
                shiftHours,
                style: AppTypography.labelSm.copyWith(
                  color: AppColors.onSurfaceVariant,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
        ),
        DataCell(
          record.clockIn == null
              ? Text('—', style: dashStyle)
              : Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [Text(record.displayClockIn, style: tabularStyle)],
                ),
        ),
        DataCell(
          Text(
            record.displayClockOut,
            style: record.displayClockOut != '' ? tabularStyle : dashStyle,
          ),
        ),
        DataCell(
          Text(
            record.displayDurationLabel,
            style: record.displayDurationLabel != '' ? tabularStyle : dashStyle,
          ),
        ),
        DataCell(ShiftPillBadge.attendanceStatus(record.status)),
        if (widget.canManage)
          DataCell(
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextButton(
                  onPressed: () => widget.onDetailRecord(record),
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.onSurface,
                    minimumSize: const Size(0, 32),
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.gutterSm,
                    ),
                  ),
                  child: Text(
                    'Detail',
                    style: AppTypography.labelSm.copyWith(
                      color: AppColors.onSurface,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: () => widget.onCorrectRecord(record),
                  style: TextButton.styleFrom(
                    minimumSize: const Size(0, 32),
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.gutterSm,
                    ),
                  ),
                  child: Text(
                    'Koreksi',
                    style: AppTypography.labelSm.copyWith(
                      color: AppColors.primary,
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  List<DropdownMenuItem<AttendanceStatus?>> _statusMenuItems() {
    return [
      const DropdownMenuItem(value: null, child: Text('Status: Semua')),
      ...AttendanceStatus.values.map(
        (status) => DropdownMenuItem(value: status, child: Text(status.label)),
      ),
    ];
  }

  Widget _buildWebTableCard(ShiftProvider provider, bool isShift) {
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
              DataColumn(label: Text('Karyawan', style: AppTypography.labelSm)),
              DataColumn(label: Text('Tanggal', style: AppTypography.labelSm)),
              DataColumn(
                label: Text('Jadwal / Shift', style: AppTypography.labelSm),
              ),
              DataColumn(label: Text('Masuk', style: AppTypography.labelSm)),
              DataColumn(label: Text('Pulang', style: AppTypography.labelSm)),
              DataColumn(label: Text('Durasi', style: AppTypography.labelSm)),
              DataColumn(label: Text('Status', style: AppTypography.labelSm)),
              if (widget.canManage)
                DataColumn(
                  numeric: true,
                  label: Text('Aksi', style: AppTypography.labelSm),
                ),
            ],
            rows: provider.attRecords
                .map((record) => _buildWebRow(record, isShift: isShift))
                .toList(),
          ),
          WebPaginationFooter(
            currentPage: provider.attRecordCurrentPage,
            totalPages: provider.totalAttRecordPages,
            visibleCount: provider.attRecords.length,
            totalCount: provider.attRecordTotal,
            limit: provider.attRecordLimit,
            isLoading: provider.isLoadingAttRecords,
            hasPreviousPage: provider.hasAttRecordPreviousPage,
            hasNextPage: provider.hasAttRecordNextPage,
            onPreviousPage: provider.previousAttRecordPage,
            onNextPage: provider.nextAttRecordPage,
            onGoToPage: provider.goToPageAttRecord,
          ),
        ],
      ),
    );
  }
}

/// Membuka dialog Catat Presensi Manual / Koreksi Presensi berbasis [ValueNotifier] tanpa `setState`.
Future<AttendanceRecord?> showAttendanceFormModal(
  BuildContext context, {
  AttendanceRecord? initialRecord,
  required bool isShift,
}) {
  return showDialog<AttendanceRecord?>(
    context: context,
    barrierDismissible: false,
    builder: (_) =>
        _AttendanceFormDialog(initialRecord: initialRecord, isShift: isShift),
  );
}

class _AttendanceFormDialog extends StatefulWidget {
  final AttendanceRecord? initialRecord;
  final bool isShift;

  const _AttendanceFormDialog({this.initialRecord, required this.isShift});

  @override
  State<_AttendanceFormDialog> createState() => _AttendanceFormDialogState();
}

class _AttendanceFormDialogState extends State<_AttendanceFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final EmployeeProvider _employeeProvider = context
      .read<EmployeeProvider>();
  late final ShiftProvider _shiftProvider = context.read<ShiftProvider>();

  late final ValueNotifier<String> _employeeIdNotifier;
  late final ValueNotifier<DateTime> _dateNotifier;
  late final ValueNotifier<AttendanceStatus> _statusNotifier;
  late final TextEditingController _clockInController;
  late final TextEditingController _clockOutController;

  @override
  void initState() {
    super.initState();
    final initial = widget.initialRecord;
    final initialEmployees = _employeeProvider.activeEmployeeOptions;
    final defaultEmpId =
        initial?.employeeId ??
        (initialEmployees.isNotEmpty ? initialEmployees.first.id : '');
    _employeeIdNotifier = ValueNotifier(defaultEmpId);
    _dateNotifier = ValueNotifier(initial?.date ?? DateTime(2026, 12, 3));
    _statusNotifier = ValueNotifier(
      initial?.status ?? AttendanceStatus.present,
    );
    _clockInController = TextEditingController(
      text: initial != null && initial.clockIn != null
          ? DateFormatter.dateTimeToString(initial.clockIn!, 'HH:mm')
          : null,
    );
    _clockOutController = TextEditingController(
      text: initial != null && initial.clockOut != null
          ? DateFormatter.dateTimeToString(initial.clockOut!, 'HH:mm')
          : null,
    );

    _employeeProvider.addListener(_syncDefaultEmployeeSelection);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _employeeProvider.getActiveEmployeeOptions();
      if (widget.isShift) {
        _shiftProvider.getShiftOptions();
      }
    });
  }

  void _syncDefaultEmployeeSelection() {
    final options = _employeeProvider.activeEmployeeOptions;
    if (options.isNotEmpty &&
        !options.any((e) => e.id == _employeeIdNotifier.value)) {
      _employeeIdNotifier.value = options.first.id;
    }
  }

  @override
  void dispose() {
    _employeeProvider.removeListener(_syncDefaultEmployeeSelection);
    _employeeIdNotifier.dispose();
    _dateNotifier.dispose();
    _statusNotifier.dispose();
    _clockInController.dispose();
    _clockOutController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    try {
      final existing = widget.initialRecord;
      final emp = _employeeProvider.activeEmployeeOptions
          .where((e) => e.id == _employeeIdNotifier.value)
          .firstOrNull;
      if (emp == null && existing == null) return;

      final resolvedEmpId = emp?.id ?? existing!.employeeId;
      final resolvedEmpName = emp?.name ?? existing!.employeeName;
      final resolvedEmpNik = emp?.nik ?? existing!.employeeNik;

      final status = _statusNotifier.value;
      final needsClock =
          status == AttendanceStatus.present || status == AttendanceStatus.late;

      final clockIn = needsClock ? _clockInController.text.trim() : null;
      final clockOut = needsClock ? _clockOutController.text.trim() : null;

      final matchedAssignment = widget.isShift
          ? _shiftProvider.findAssignmentForEmployeeOnDate(
              employeeId: resolvedEmpId,
              date: _dateNotifier.value,
            )
          : null;
      final fallbackShift = widget.isShift
          ? _shiftProvider.activeShiftOptions.firstOrNull
          : null;

      final resolvedShiftName =
          existing?.shiftName ??
          (widget.isShift
              ? (matchedAssignment?.shiftName ??
                    fallbackShift?.name ??
                    'Shift Pagi')
              : 'Jam Reguler');

      String? nonEmpty(String? value) =>
          (value == null || value.isEmpty) ? null : value;
      final resolvedStartTime =
          nonEmpty(existing?.startTime) ??
          (widget.isShift
              ? (nonEmpty(matchedAssignment?.startTime) ??
                    fallbackShift?.startLabel ??
                    '08:00')
              : '08:30');
      final resolvedEndTime =
          nonEmpty(existing?.endTime) ??
          (widget.isShift
              ? (nonEmpty(matchedAssignment?.endTime) ??
                    fallbackShift?.endLabel ??
                    '16:00')
              : '17:30');

      // Controller hanya berisi "HH:mm"; gabungkan dengan tanggal terpilih.
      DateTime? parseClock(String? value) {
        if (value == null || value.isEmpty) return null;
        final parts = value.split(':');
        if (parts.length < 2) return null;
        final hour = int.tryParse(parts[0]);
        final minute = int.tryParse(parts[1]);
        if (hour == null || minute == null) return null;
        final date = _dateNotifier.value;
        return DateTime(date.year, date.month, date.day, hour, minute);
      }

      final parsedClockIn = parseClock(clockIn);
      var parsedClockOut = parseClock(clockOut);
      int? durationMinutes;
      if (parsedClockIn != null && parsedClockOut != null) {
        if (!parsedClockOut.isAfter(parsedClockIn)) {
          parsedClockOut = parsedClockOut.add(const Duration(days: 1));
        }
        durationMinutes = parsedClockOut.difference(parsedClockIn).inMinutes;
      }

      final record = AttendanceRecord(
        id: existing?.id ?? 'att-${DateTime.now().microsecondsSinceEpoch}',
        employeeId: resolvedEmpId,
        employeeName: resolvedEmpName,
        employeeNik: resolvedEmpNik,
        date: _dateNotifier.value,
        shiftName: resolvedShiftName,
        startTime: resolvedStartTime,
        endTime: resolvedEndTime,
        clockIn: parsedClockIn,
        clockOut: parsedClockOut,
        durationMinutes: durationMinutes,
        status: status,
      );

      Navigator.of(context).pop(record);
    } catch (e, s) {
      debugPrint('AttendanceTab submit error $e $s');
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.initialRecord != null;

    return Dialog(
      backgroundColor: AppColors.surface,
      insetPadding: const EdgeInsets.all(AppSpacing.gutterLg),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        side: const BorderSide(color: AppColors.outlineVariant),
      ),
      clipBehavior: Clip.antiAlias,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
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
                      isEdit ? 'Koreksi Presensi' : 'Catat Presensi Manual',
                      style: AppTypography.titleMd.copyWith(
                        fontSize: 20,
                        height: 28 / 20,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, size: 20),
                    tooltip: 'Tutup',
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppSpacing.gutterXl),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      ValueListenableBuilder<String>(
                        valueListenable: _employeeIdNotifier,
                        builder: (_, empId, _) {
                          final employeeProvider = context
                              .watch<EmployeeProvider>();
                          final employees =
                              employeeProvider.activeEmployeeOptions;

                          if (employeeProvider.isLoadingEmployeeOptions &&
                              employees.isEmpty) {
                            return const Padding(
                              padding: EdgeInsets.symmetric(vertical: 8),
                              child: Row(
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
                            );
                          }

                          final validEmpId = employees.any((e) => e.id == empId)
                              ? empId
                              : (employees.isNotEmpty
                                    ? employees.first.id
                                    : '');

                          final items = employees.isNotEmpty
                              ? employees
                                    .map(
                                      (emp) => DropdownMenuItem(
                                        value: emp.id,
                                        child: Text(emp.displayWithNIK),
                                      ),
                                    )
                                    .toList()
                              : [
                                  if (isEdit && widget.initialRecord != null)
                                    DropdownMenuItem(
                                      value: widget.initialRecord!.employeeId,
                                      child: Text(
                                        '${widget.initialRecord!.employeeName} (${widget.initialRecord!.employeeNik})',
                                      ),
                                    )
                                  else
                                    const DropdownMenuItem(
                                      value: '',
                                      child: Text('Belum ada data karyawan'),
                                    ),
                                ];

                          return AppLabeledDropdown<String>(
                            label: 'Karyawan',
                            value: items.any((item) => item.value == validEmpId)
                                ? validEmpId
                                : items.first.value,
                            enabled: !isEdit && employees.isNotEmpty,
                            items: items,
                            onChanged: (val) {
                              if (val != null) _employeeIdNotifier.value = val;
                            },
                          );
                        },
                      ),
                      const SizedBox(height: AppSpacing.gutterMd),
                      Text('Tanggal', style: AppTypography.labelLg),
                      const SizedBox(height: 6),
                      ValueListenableBuilder<DateTime>(
                        valueListenable: _dateNotifier,
                        builder: (_, date, _) => AppDatePickerField(
                          date: date,
                          onDateSelected: (picked) =>
                              _dateNotifier.value = picked,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.gutterMd),
                      ValueListenableBuilder<AttendanceStatus>(
                        valueListenable: _statusNotifier,
                        builder: (_, status, _) =>
                            AppLabeledDropdown<AttendanceStatus>(
                              label: 'Status Presensi',
                              value: status,
                              items: AttendanceStatus.values
                                  .map(
                                    (s) => DropdownMenuItem(
                                      value: s,
                                      child: Text(s.label),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (val) {
                                if (val != null) _statusNotifier.value = val;
                              },
                            ),
                      ),
                      ValueListenableBuilder<AttendanceStatus>(
                        valueListenable: _statusNotifier,
                        builder: (_, status, _) {
                          final showTimes =
                              status == AttendanceStatus.present ||
                              status == AttendanceStatus.late;
                          if (!showTimes) return const SizedBox.shrink();
                          return Padding(
                            padding: const EdgeInsets.only(
                              top: AppSpacing.gutterMd,
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: AppTextField(
                                    label: 'Jam Masuk',
                                    hintText: '08:00',
                                    controller: _clockInController,
                                    isRequired: true,
                                    validator: _validateTime,
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.gutterMd),
                                Expanded(
                                  child: AppTextField(
                                    label: 'Jam Pulang',
                                    hintText: '16:00',
                                    controller: _clockOutController,
                                    isRequired: true,
                                    validator: _validateTime,
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ],
                  ),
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
                      'Simpan Presensi',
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

  String? _validateTime(String? val) {
    final trimmed = (val ?? '').trim();
    if (!RegExp(r'^([01]\d|2[0-3]):[0-5]\d$').hasMatch(trimmed)) {
      return 'Format HH:mm';
    }
    return null;
  }
}

class _AttendanceMobileCard extends StatelessWidget {
  final AttendanceRecord record;
  final bool isShift;
  final bool canManage;
  final Function(AttendanceRecord) onCorrectRecord;

  const _AttendanceMobileCard({
    required this.record,
    required this.isShift,
    required this.canManage,
    required this.onCorrectRecord,
  });

  @override
  Widget build(BuildContext context) {
    final scheduleLabel = isShift ? record.shiftName : 'Jam Reguler';
    final metaParts = [
      AppDatePickerHelper.formatShortDate(record.date),
      scheduleLabel,
      if (record.displayClockIn != '') record.displayClockIn,
      if (record.displayClockOut != '') record.displayClockOut,
    ];

    final hasTimes = record.clockIn != null && record.clockOut != null;
    final bottomSummary = hasTimes
        ? 'Masuk ${record.displayClockIn} · Pulang ${record.displayClockOut}'
              '${record.displayDurationLabel != '-' ? ' · ${record.displayDurationLabel}' : ''}'
        : 'Belum ada catatan masuk';

    return Container(
      padding: const EdgeInsets.all(AppSpacing.gutterLg),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(color: AppColors.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(record.employeeName, style: AppTypography.titleMd),
                    const SizedBox(height: 2),
                    Text(
                      metaParts.join(' · '),
                      style: AppTypography.labelSm.copyWith(
                        color: AppColors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.gutterSm),
              ShiftPillBadge.attendanceStatus(record.status),
            ],
          ),
          const SizedBox(height: AppSpacing.gutterSm),
          Container(
            padding: const EdgeInsets.only(top: AppSpacing.gutterSm),
            decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: AppColors.outlineVariant)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    bottomSummary,
                    style: AppTypography.labelSm.copyWith(
                      color: hasTimes
                          ? AppColors.onSurface
                          : AppColors.onSurfaceVariant,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
                if (canManage) ...[
                  const SizedBox(width: AppSpacing.gutterSm),
                  TextButton(
                    onPressed: () => onCorrectRecord(record),
                    style: TextButton.styleFrom(
                      minimumSize: const Size(0, 36),
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.gutterXs,
                      ),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: Text(
                      'Koreksi',
                      style: AppTypography.labelSm.copyWith(
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AttendanceFilterBar extends StatelessWidget {
  final TextEditingController searchController;
  final Function(String) onSearchChanged;
  final ValueNotifier<DateTime> startDateNotifier;
  final ValueNotifier<DateTime> endDateNotifier;
  final ValueNotifier<String> selectedEmployeeIdNotifier;
  final ValueNotifier<AttendanceStatus?> selectedStatusNotifier;

  final Function({
    required DateTime startDate,
    required DateTime endDate,
    required String employeeId,
    required AttendanceStatus? status,
  })
  onApply;

  final bool isDesktop;
  final bool isMobile;

  const _AttendanceFilterBar({
    required this.searchController,
    required this.onSearchChanged,
    this.isDesktop = false,
    this.isMobile = false,
    required this.onApply,
    required this.startDateNotifier,
    required this.endDateNotifier,
    required this.selectedEmployeeIdNotifier,
    required this.selectedStatusNotifier,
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
                    Expanded(flex: 4, child: _buildDateRangePicker()),
                    const SizedBox(width: AppSpacing.gutterMd),
                    Expanded(flex: 5, child: _buildEmployeePicker(context)),
                    const SizedBox(width: AppSpacing.gutterMd),
                    Expanded(flex: 3, child: _buildStatusPicker()),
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
                    Expanded(flex: 3, child: _buildStatusPicker()),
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

  Widget _buildDateRangePicker() {
    return Row(
      children: [
        Expanded(
          child: AppDatePickerField(
            date: startDateNotifier.value,
            semanticsLabel: 'Tanggal mulai',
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
            semanticsLabel: 'Tanggal akhir',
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

    final validEmployeeId =
        employees.any((e) => e.id == selectedEmployeeIdNotifier.value)
        ? selectedEmployeeIdNotifier.value
        : '';

    return AppFilterDropdown<String>(
      value: validEmployeeId,
      items: [
        DropdownMenuItem(
          value: '',
          child: Text('Karyawan: Semua (${employees.length})'),
        ),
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

  Widget _buildStatusPicker() {
    return AppFilterDropdown<AttendanceStatus?>(
      value: selectedStatusNotifier.value,
      items: _statusMenuItems(),
      onChanged: (val) {
        selectedStatusNotifier.value = val;
        _applyCurrentFilters();
      },
    );
  }

  List<DropdownMenuItem<AttendanceStatus?>> _statusMenuItems() {
    return [
      const DropdownMenuItem(value: null, child: Text('Status: Semua')),
      ...AttendanceStatus.values.map(
        (status) => DropdownMenuItem(value: status, child: Text(status.label)),
      ),
    ];
  }

  void _applyCurrentFilters() {
    onApply(
      startDate: startDateNotifier.value,
      endDate: endDateNotifier.value,
      employeeId: selectedEmployeeIdNotifier.value,
      status: selectedStatusNotifier.value,
    );
  }

  void _showFilterBottomSheet(BuildContext context) {
    final employees = context.read<EmployeeProvider>().activeEmployeeOptions;

    // Temporary filter values.
    DateTime tempStartDate = startDateNotifier.value;
    DateTime tempEndDate = endDateNotifier.value;
    String tempEmployeeId = selectedEmployeeIdNotifier.value;
    AttendanceStatus? tempStatus = selectedStatusNotifier.value;

    AppBottomSheet.show(
      context: context,
      title: 'Filter Kehadiran',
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
              AppFilterDropdown<AttendanceStatus?>(
                value: tempStatus,
                items: _statusMenuItems(),
                onChanged: (val) {
                  setModalState(() {
                    tempStatus = val;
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
                        final firstDay = DateTime(now.year, now.month, 1);

                        setModalState(() {
                          tempStartDate = firstDay;
                          tempEndDate = now;
                          tempEmployeeId = '';
                          tempStatus = null;
                        });
                      },
                      child: const Text('Reset'),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.gutterMd),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        // Update the main filter values only after apply.
                        startDateNotifier.value = tempStartDate;
                        endDateNotifier.value = tempEndDate;
                        selectedEmployeeIdNotifier.value = tempEmployeeId;
                        selectedStatusNotifier.value = tempStatus;

                        onApply(
                          startDate: tempStartDate,
                          endDate: tempEndDate,
                          employeeId: tempEmployeeId,
                          status: tempStatus,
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
