import 'package:flutter/material.dart';
import 'package:flutter_hris_app/core/shared/builder/responsive_builder.dart';
import 'package:flutter_hris_app/core/theme/app_theme.dart';
import 'package:flutter_hris_app/core/utils/debouncer.dart';
import 'package:flutter_hris_app/modules/employee/presentation/provider/employee_provider.dart';
import 'package:flutter_hris_app/modules/shift/domain/entity/attendance_record.dart';
import 'package:flutter_hris_app/modules/shift/domain/entity/shift_assignment.dart';
import 'package:flutter_hris_app/modules/shift/domain/entity/shift_enums.dart';
import 'package:flutter_hris_app/modules/shift/domain/entity/shift.dart';
import 'package:flutter_hris_app/modules/shift/presentation/provider/shift_provider.dart';
import 'package:flutter_hris_app/modules/shift/presentation/widget/attendance_tab.dart';
import 'package:flutter_hris_app/modules/shift/presentation/widget/master_shift_tab.dart';
import 'package:flutter_hris_app/modules/shift/presentation/widget/roster_tab.dart';
import 'package:provider/provider.dart';

/// Halaman standalone dengan [Scaffold] untuk menampilkan [ShiftManagementView].
class ShiftManagementScreen extends StatelessWidget {
  final ShiftSubTab initialTab;
  final bool initialIsShift;
  final bool canManage;

  const ShiftManagementScreen({
    super.key,
    this.initialTab = ShiftSubTab.attendance,
    this.initialIsShift = true,
    this.canManage = true,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surfaceContainerLow,
      body: SafeArea(
        child: ShiftManagementView(
          initialTab: initialTab,
          initialIsShift: initialIsShift,
          canManage: canManage,
        ),
      ),
    );
  }
}

/// Konten Shift & Presensi hasil konversi seluruh desain `stitch/shift/`
/// (`Data Presensi`, `Penugasan Shift`, `Master Shift`) yang responsif
/// serta mengelola state sepenuhnya dengan [ValueNotifier] tanpa `setState`.
class ShiftManagementView extends StatefulWidget {
  final ShiftSubTab initialTab;
  final bool initialIsShift;
  final bool canManage;
  final bool showShiftModeSwitcher;

  const ShiftManagementView({
    super.key,
    this.initialTab = ShiftSubTab.attendance,
    this.initialIsShift = true,
    this.canManage = true,
    this.showShiftModeSwitcher = true,
  });

  @override
  State<ShiftManagementView> createState() => _ShiftManagementViewState();
}

class _ShiftManagementViewState extends State<ShiftManagementView> {
  late final ShiftProvider _shiftProvider = context.read<ShiftProvider>();

  late final ValueNotifier<bool> _isShiftNotifier;
  late final ValueNotifier<ShiftSubTab> _activeTabNotifier;
  final Debouncer _attendanceDebouncer = Debouncer();
  final Debouncer _rosterDebouncer = Debouncer();
  final Debouncer _masterDebouncer = Debouncer();

  // Filter Data Presensi
  final TextEditingController _searchAttendanceController =
      TextEditingController();
  final ValueNotifier<DateTime> _attStartDateNotifier = ValueNotifier(
    DateTime(2026, 12, 3),
  );
  final ValueNotifier<DateTime> _attEndDateNotifier = ValueNotifier(
    DateTime(2026, 12, 3),
  );
  final ValueNotifier<String> _attEmployeeIdNotifier = ValueNotifier('');
  final ValueNotifier<AttendanceStatus?> _attStatusNotifier = ValueNotifier(
    null,
  );

  // Filter Penugasan Shift
  final TextEditingController _rosterSearchController = TextEditingController();
  final ValueNotifier<DateTime> _rosterStartDateNotifier = ValueNotifier(
    DateTime(2026, 12, 1),
  );
  final ValueNotifier<DateTime> _rosterEndDateNotifier = ValueNotifier(
    DateTime(2026, 12, 7),
  );
  final ValueNotifier<String> _rosterEmployeeIdNotifier = ValueNotifier('');
  final ValueNotifier<String> _rosterShiftIdNotifier = ValueNotifier('');

  // Filter Master Shift
  final TextEditingController _masterSearchController = TextEditingController();
  final ValueNotifier<String> _masterSearchQueryNotifier = ValueNotifier('');
  final ValueNotifier<ShiftStatusFilter> _masterStatusFilterNotifier =
      ValueNotifier(ShiftStatusFilter.all);

  @override
  void initState() {
    super.initState();
    _isShiftNotifier = ValueNotifier(widget.initialIsShift);
    _activeTabNotifier = ValueNotifier(
      widget.initialIsShift ? widget.initialTab : ShiftSubTab.attendance,
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final employeeProvider = context.read<EmployeeProvider>();
      if (!employeeProvider.hasLoadedEmployeeOptions &&
          !employeeProvider.isLoadingEmployeeOptions) {
        employeeProvider.getActiveEmployeeOptions();
      }
      if (_isShiftNotifier.value) {
        if (!_shiftProvider.hasLoadedShifts &&
            !_shiftProvider.isLoadingShifts) {
          _shiftProvider.getShifts(page: 1);
        }
        if (!_shiftProvider.hasLoadedShiftOptions &&
            !_shiftProvider.isLoadingShiftOptions) {
          _shiftProvider.getShiftOptions();
        }
      }
    });
  }

  @override
  void didUpdateWidget(covariant ShiftManagementView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialIsShift != widget.initialIsShift) {
      _isShiftNotifier.value = widget.initialIsShift;
    }
    if (oldWidget.initialTab != widget.initialTab) {
      _activeTabNotifier.value = _isShiftNotifier.value
          ? widget.initialTab
          : ShiftSubTab.attendance;
    }
  }

  @override
  void dispose() {
    _attendanceDebouncer.dispose();
    _rosterDebouncer.dispose();
    _masterDebouncer.dispose();
    _searchAttendanceController.dispose();
    _rosterSearchController.dispose();
    _isShiftNotifier.dispose();
    _activeTabNotifier.dispose();
    _attStartDateNotifier.dispose();
    _attEndDateNotifier.dispose();
    _attEmployeeIdNotifier.dispose();
    _attStatusNotifier.dispose();
    _rosterStartDateNotifier.dispose();
    _rosterEndDateNotifier.dispose();
    _rosterEmployeeIdNotifier.dispose();
    _rosterShiftIdNotifier.dispose();
    _masterSearchController.dispose();
    _masterSearchQueryNotifier.dispose();
    _masterStatusFilterNotifier.dispose();
    super.dispose();
  }

  void _setShiftMode(bool isShift) {
    _isShiftNotifier.value = isShift;
    if (!isShift && _activeTabNotifier.value != ShiftSubTab.attendance) {
      _activeTabNotifier.value = ShiftSubTab.attendance;
    }
  }

  void _showSnack(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _handleOpenAttendanceModal([AttendanceRecord? existing]) async {
    final result = await showAttendanceFormModal(
      context,
      initialRecord: existing,
      isShift: _isShiftNotifier.value,
    );
    if (result == null || !mounted) return;

    if (existing != null) {
      final ok = await _shiftProvider.adjustAttendanceRecord(result);
      if (!mounted) return;
      _showSnack(
        ok
            ? 'Presensi ${result.employeeName} diperbarui'
            : _shiftProvider.attRecordsError ?? 'Gagal memperbarui presensi',
      );
    } else {
      _shiftProvider.upsertAttendanceRecord(result);
      _showSnack('Presensi manual ${result.employeeName} dicatat');
    }
  }

  Future<void> _handleOpenBulkShift() async {
    final created = await showBulkShiftModal(context);
    if (created == null || created.isEmpty || !mounted) return;

    final ok = await _shiftProvider.bulkShifts(created);
    _showSnack(
      ok
          ? '${created.length} penugasan shift ditambahkan'
          : _shiftProvider.shiftAssignmentError ?? 'Gagal bulk shift',
    );
  }

  void _handleDeleteAssignment(ShiftAssignment assignment) async {
    final ok = await _shiftProvider.deleteShiftById(assignment);

    _showSnack(
      ok
          ? 'Penugasan ${assignment.shiftName} untuk ${assignment.employeeName} dihapus'
          : _shiftProvider.shiftAssignmentError ?? 'Gagal hapus shift',
    );
  }

  Future<void> _handleOpenShiftModal([Shift? existing]) async {
    final result = await showShiftFormModal(context, initialShift: existing);
    if (result == null || !mounted) return;

    if (existing != null) {
      final ok = await _shiftProvider.editShift(result);
      _showSnack(
        ok
            ? 'Shift ${result.name} berhasil diperbarui'
            : (_shiftProvider.shiftsError ?? 'Gagal memperbarui shift'),
      );
    } else {
      final ok = await _shiftProvider.addShift(result);
      _showSnack(
        ok
            ? 'Shift ${result.name} berhasil ditambahkan'
            : (_shiftProvider.shiftsError ?? 'Gagal menambahkan shift'),
      );
    }
  }

  Future<void> _handleToggleShiftActive(Shift shift) async {
    final nextActive = !shift.isActive;
    final ok = await _shiftProvider.editShift(
      shift.copyWith(isActive: nextActive),
    );
    _showSnack(
      ok
          ? 'Berhasil mengubah status ${shift.name}'
          : (_shiftProvider.shiftsError ?? 'Gagal mengubah status shift'),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ResponsiveBuilder(
      mobile: _buildContent(isMobile: true),
      tablet: _buildContent(isMobile: false),
      desktop: _buildContent(isMobile: false),
    );
  }

  Widget _buildContent({required bool isMobile}) {
    final horizontalPadding = isMobile
        ? AppSpacing.gutterLg
        : AppSpacing.gutterXl;
    final sectionGap = isMobile ? AppSpacing.gutterLg : AppSpacing.gutterXl;

    return SingleChildScrollView(
      padding: EdgeInsets.all(horizontalPadding),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1200),
          child: ListenableBuilder(
            listenable: Listenable.merge([
              _activeTabNotifier,
              _isShiftNotifier,
            ]),
            builder: (context, _) {
              final activeTab = _activeTabNotifier.value;
              final isShift = _isShiftNotifier.value;

              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildHeader(
                    activeTab: activeTab,
                    isShift: isShift,
                    isMobile: isMobile,
                  ),
                  SizedBox(height: sectionGap),
                  _buildSubTabBar(
                    activeTab: activeTab,
                    isShift: isShift,
                    isMobile: isMobile,
                  ),
                  SizedBox(height: sectionGap),
                  switch (activeTab) {
                    ShiftSubTab.attendance => AttendanceTab(
                      searchAttendanceController: _searchAttendanceController,
                      onSearchChanged: (value) {
                        _attendanceDebouncer.run(() {
                          if (!mounted) return;
                          context.read<ShiftProvider>().getAttRecords(
                            keyword: value,
                            startDate: _attStartDateNotifier.value,
                            endDate: _attEndDateNotifier.value,
                            page: 1,
                          );
                        });
                      },
                      canManage: widget.canManage,
                      isShiftNotifier: _isShiftNotifier,
                      startDateNotifier: _attStartDateNotifier,
                      endDateNotifier: _attEndDateNotifier,
                      selectedEmployeeIdNotifier: _attEmployeeIdNotifier,
                      selectedStatusNotifier: _attStatusNotifier,
                      onAddManual: () => _handleOpenAttendanceModal(),
                      onCorrectRecord: (rec) => _handleOpenAttendanceModal(rec),
                      onDetailRecord: (rec) {
                        // TODO: show detail screen like detail employee
                      },
                      onApply:
                          ({
                            required DateTime startDate,
                            required DateTime endDate,
                            required String employeeId,
                            required AttendanceStatus? status,
                          }) {
                            // TODO: apply filter
                          },
                    ),
                    ShiftSubTab.roster => RosterTab(
                      canManage: widget.canManage,
                      startDateNotifier: _rosterStartDateNotifier,
                      endDateNotifier: _rosterEndDateNotifier,
                      selectedEmployeeIdNotifier: _rosterEmployeeIdNotifier,
                      selectedShiftIdNotifier: _rosterShiftIdNotifier,
                      onOpenBulkShift: _handleOpenBulkShift,
                      onDeleteAssignment: _handleDeleteAssignment,
                      onApply:
                          ({
                            required DateTime startDate,
                            required DateTime endDate,
                            required String employeeId,
                            required Shift? shift,
                          }) {
                            context.read<ShiftProvider>().getShiftAssignments(
                              keyword: _rosterSearchController.text,
                              startDate: _rosterStartDateNotifier.value,
                              endDate: _rosterEndDateNotifier.value,
                              employeeId: employeeId,
                              shiftId: shift?.id,
                              page: 1,
                            );
                          },
                      searchController: _rosterSearchController,
                      onSearchChanged: (value) {
                        _rosterDebouncer.run(() {
                          if (!mounted) return;
                          context.read<ShiftProvider>().getShiftAssignments(
                            keyword: value,
                            startDate: _rosterStartDateNotifier.value,
                            endDate: _rosterEndDateNotifier.value,
                            page: 1,
                          );
                        });
                      },
                    ),
                    ShiftSubTab.master => MasterShiftTab(
                      canManage: widget.canManage,
                      searchController: _masterSearchController,
                      searchQueryNotifier: _masterSearchQueryNotifier,
                      statusFilterNotifier: _masterStatusFilterNotifier,
                      onCreateShift: () => _handleOpenShiftModal(),
                      onEditShift: (shift) => _handleOpenShiftModal(shift),
                      onToggleShiftActive: _handleToggleShiftActive,
                      onApply: ({required ShiftStatusFilter filter}) {
                        context.read<ShiftProvider>().getShifts(
                          page: 1,
                          status: filter.name,
                        );
                      },
                    ),
                  },
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildHeader({
    required ShiftSubTab activeTab,
    required bool isShift,
    required bool isMobile,
  }) {
    final ctaLabel = switch (activeTab) {
      ShiftSubTab.attendance => isMobile ? 'Manual' : 'Catat Presensi Manual',
      ShiftSubTab.roster => 'Bulk Shift',
      ShiftSubTab.master => isMobile ? 'Buat Shift' : 'Buat Shift Baru',
    };

    final VoidCallback onPrimaryAction = switch (activeTab) {
      ShiftSubTab.attendance => () => _handleOpenAttendanceModal(),
      ShiftSubTab.roster => _handleOpenBulkShift,
      ShiftSubTab.master => () => _handleOpenShiftModal(),
    };

    final ctaButton = ElevatedButton.icon(
      onPressed: onPrimaryAction,
      icon: const Icon(Icons.add, size: 18),
      label: Text(ctaLabel),
      style: ElevatedButton.styleFrom(
        minimumSize: Size(0, isMobile ? 44 : 40),
        elevation: 0,
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.onPrimary,
        padding: EdgeInsets.symmetric(
          horizontal: isMobile ? AppSpacing.gutterMd : AppSpacing.gutterLg,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusDefault),
        ),
        textStyle: AppTypography.labelLg,
      ),
    );

    if (isMobile) {
      return Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              'Shift & Presensi',
              overflow: TextOverflow.ellipsis,
              style: AppTypography.headlineLg,
            ),
          ),
          if (widget.canManage) ...[
            const SizedBox(width: AppSpacing.gutterSm),
            ctaButton,
          ],
        ],
      );
    }

    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: AppSpacing.gutterMd,
      runSpacing: AppSpacing.gutterMd,
      children: [
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: AppSpacing.gutterLg,
          runSpacing: AppSpacing.gutterSm,
          children: [
            Text('Shift & Presensi', style: AppTypography.headlineLg),
            if (widget.showShiftModeSwitcher &&
                activeTab == ShiftSubTab.attendance)
              _buildShiftModeSwitcher(isShift),
          ],
        ),
        if (widget.canManage) ctaButton,
      ],
    );
  }

  Widget _buildShiftModeSwitcher(bool isShift) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.gutterSm,
        vertical: 4,
      ),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusDefault),
        border: Border.all(color: AppColors.outlineVariant),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'is_shift:',
            style: AppTypography.labelSm.copyWith(
              color: AppColors.onSurfaceVariant,
            ),
          ),
          const SizedBox(width: AppSpacing.gutterXs),
          _buildModeChip(
            label: 'Aktif',
            selected: isShift,
            activeBg: AppColors.primaryLight,
            activeFg: AppColors.primary,
            onTap: () => _setShiftMode(true),
          ),
          const SizedBox(width: AppSpacing.gutterXs),
          _buildModeChip(
            label: 'Nonaktif (Reguler)',
            selected: !isShift,
            activeBg: AppColors.statusInfoBg,
            activeFg: AppColors.statusInfo,
            onTap: () => _setShiftMode(false),
          ),
        ],
      ),
    );
  }

  Widget _buildModeChip({
    required String label,
    required bool selected,
    required Color activeBg,
    required Color activeFg,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.small),
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.gutterSm,
          vertical: 2,
        ),
        decoration: BoxDecoration(
          color: selected ? activeBg : Colors.transparent,
          borderRadius: BorderRadius.circular(AppRadius.small),
        ),
        child: Text(
          label,
          style: AppTypography.labelSm.copyWith(
            color: selected ? activeFg : AppColors.onSurfaceVariant,
          ),
        ),
      ),
    );
  }

  Widget _buildSubTabBar({
    required ShiftSubTab activeTab,
    required bool isShift,
    required bool isMobile,
  }) {
    final visibleTabs = isShift
        ? ShiftSubTab.values
        : const [ShiftSubTab.attendance];

    return Container(
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.outlineVariant)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: visibleTabs.map((tab) {
                  final selected = tab == activeTab;
                  return Padding(
                    padding: EdgeInsets.only(
                      right: isMobile
                          ? AppSpacing.gutterLg
                          : AppSpacing.gutterXl,
                    ),
                    child: InkWell(
                      onTap: () => _activeTabNotifier.value = tab,
                      child: Container(
                        constraints: BoxConstraints(
                          minHeight: isMobile ? 44 : 0,
                        ),
                        padding: EdgeInsets.only(
                          bottom: isMobile ? 0 : AppSpacing.gutterMd,
                        ),
                        alignment: isMobile ? Alignment.center : null,
                        decoration: BoxDecoration(
                          border: Border(
                            bottom: BorderSide(
                              color: selected
                                  ? AppColors.primary
                                  : Colors.transparent,
                              width: 2,
                            ),
                          ),
                        ),
                        child: Text(
                          tab.label,
                          style:
                              (selected
                                      ? AppTypography.labelLg
                                      : AppTypography.bodyMd)
                                  .copyWith(
                                    color: selected
                                        ? AppColors.primary
                                        : AppColors.onSurfaceVariant,
                                  ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
