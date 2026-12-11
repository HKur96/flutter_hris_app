import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_hris_app/core/components/app_bottom_sheet.dart';
import 'package:flutter_hris_app/core/components/app_data_table.dart';
import 'package:flutter_hris_app/core/components/app_dropdown.dart';
import 'package:flutter_hris_app/core/components/app_empty_card.dart';
import 'package:flutter_hris_app/core/components/app_search_field.dart';
import 'package:flutter_hris_app/core/components/app_text_field.dart';
import 'package:flutter_hris_app/core/shared/pagination_footer.dart';
import 'package:flutter_hris_app/core/shared/responsive_builder.dart';
import 'package:flutter_hris_app/core/theme/app_theme.dart';
import 'package:flutter_hris_app/modules/shift/domain/entity/shift_enums.dart';
import 'package:flutter_hris_app/modules/shift/domain/entity/shift.dart';
import 'package:flutter_hris_app/modules/shift/presentation/provider/shift_provider.dart';
import 'package:flutter_hris_app/modules/shift/presentation/widget/shift_shared_widgets.dart';
import 'package:provider/provider.dart';

/// Tab "Master Shift" hasil konversi `master_shift_mobile` dan `_web`.
/// Seluruh reaktivitas state dikelola dengan [ValueNotifier] tanpa `setState`.
class MasterShiftTab extends StatefulWidget {
  final bool canManage;
  final TextEditingController searchController;
  final ValueNotifier<String> searchQueryNotifier;
  final ValueNotifier<ShiftStatusFilter> statusFilterNotifier;
  final VoidCallback onCreateShift;
  final ValueChanged<Shift> onEditShift;
  final ValueChanged<Shift> onToggleShiftActive;
  final Function({required ShiftStatusFilter filter}) onApply;

  const MasterShiftTab({
    super.key,
    required this.canManage,
    required this.searchController,
    required this.searchQueryNotifier,
    required this.statusFilterNotifier,
    required this.onCreateShift,
    required this.onEditShift,
    required this.onToggleShiftActive,
    required this.onApply,
  });

  @override
  State<MasterShiftTab> createState() => _MasterShiftTabState();
}

class _MasterShiftTabState extends State<MasterShiftTab> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final provider = context.read<ShiftProvider>();
      if (!provider.hasLoadedShifts && !provider.isLoadingShifts) {
        provider.getShifts(page: 1);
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
    return ListenableBuilder(
      listenable: Listenable.merge([
        widget.searchQueryNotifier,
        widget.statusFilterNotifier,
      ]),
      builder: (context, _) {
        return Consumer<ShiftProvider>(
          builder: (context, provider, _) {
            final isAllSelected =
                widget.statusFilterNotifier.value == ShiftStatusFilter.all;

            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _MasterShiftFilterBar(
                  isMobile: true,
                  searchController: widget.searchController,
                  searchQueryNotifier: widget.searchQueryNotifier,
                  statusFilterNotifier: widget.statusFilterNotifier,
                  onApply: widget.onApply,
                ),
                const SizedBox(height: AppSpacing.gutterMd),
                if (provider.isLoadingShifts && provider.shifts.isEmpty)
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.section),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                      border: Border.all(color: AppColors.outlineVariant),
                    ),
                    child: const Center(
                      child: CircularProgressIndicator(
                        color: AppColors.primary,
                      ),
                    ),
                  )
                else if (provider.shiftsError != null &&
                    provider.shifts.isEmpty)
                  AppEmptyCard(
                    message: provider.shiftsError!,
                    actionLabel: 'Coba Lagi',
                    onAction: () => provider.getShifts(page: 1),
                  )
                else if (provider.shifts.isEmpty)
                  AppEmptyCard(
                    message: 'Belum ada data master shift.',
                    actionLabel: widget.canManage ? 'Buat Shift' : null,
                    onAction: widget.canManage ? widget.onCreateShift : null,
                  )
                else ...[
                  for (var i = 0; i < provider.shifts.length; i++) ...[
                    _ShiftMobileCard(
                      shift: provider.shifts[i],
                      canManage: widget.canManage,
                      onToggleShiftActive: widget.onToggleShiftActive,
                      onEditShift: widget.onEditShift,
                    ),
                    if (i < provider.shifts.length - 1)
                      const SizedBox(height: AppSpacing.gutterMd),
                  ],
                  const SizedBox(height: AppSpacing.gutterMd),
                  MobileInfinitePaginationFooter(
                    isLoadingMore: provider.isLoadingMoreShifts,
                    hasMore: provider.hasMoreShifts,
                    visibleCount: provider.shifts.length,
                    totalCount: provider.shiftTotal,
                    loadingText: 'Memuat shift berikutnya...',
                    onLoadMore: provider.loadMoreShifts,
                  ),
                ],
              ],
            );
          },
        );
      },
    );
  }

  Widget _buildMobileFilterChip({
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.only(right: AppSpacing.gutterSm),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSpacing.radiusDefault),
        child: Container(
          constraints: const BoxConstraints(minHeight: 36),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.gutterMd,
            vertical: 8,
          ),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.primaryTint : AppColors.surface,
            borderRadius: BorderRadius.circular(AppSpacing.radiusDefault),
            border: Border.all(
              color: isSelected
                  ? AppColors.statusSuccessBorder
                  : AppColors.outlineVariant,
            ),
          ),
          child: Text(
            label,
            style: AppTypography.labelSm.copyWith(
              color: isSelected ? AppColors.primary : AppColors.onSurface,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildWebView({required bool isDesktop}) {
    return ListenableBuilder(
      listenable: Listenable.merge([
        widget.searchQueryNotifier,
        widget.statusFilterNotifier,
      ]),
      builder: (context, _) {
        return Consumer<ShiftProvider>(
          builder: (context, provider, _) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _MasterShiftFilterBar(
                  isDesktop: isDesktop,
                  searchController: widget.searchController,
                  searchQueryNotifier: widget.searchQueryNotifier,
                  statusFilterNotifier: widget.statusFilterNotifier,
                  onApply: widget.onApply,
                ),
                const SizedBox(height: AppSpacing.gutterLg),
                if (provider.isLoadingShifts && provider.shifts.isEmpty)
                  const Center(
                    child: Padding(
                      padding: EdgeInsets.all(AppSpacing.gutterXl),
                      child: CircularProgressIndicator(),
                    ),
                  )
                else if (provider.shiftsError != null &&
                    provider.shifts.isEmpty)
                  AppEmptyCard(
                    message: provider.shiftsError!,
                    actionLabel: 'Coba Lagi',
                    onAction: () =>
                        context.read<ShiftProvider>().getShifts(page: 1),
                  )
                else if (provider.shifts.isEmpty)
                  AppEmptyCard(
                    message:
                        'Tidak ada shift yang cocok dengan pencarian/filter.',
                    actionLabel: widget.canManage ? 'Buat Shift Baru' : null,
                    onAction: widget.canManage ? widget.onCreateShift : null,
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

  DataRow _buildWebRow(Shift shift) {
    final textColor = shift.isActive
        ? AppColors.onSurface
        : AppColors.onSurfaceVariant;
    final bodyTabular = AppTypography.bodyMd.copyWith(
      color: textColor,
      fontFeatures: const [FontFeature.tabularFigures()],
    );

    return DataRow(
      cells: [
        DataCell(
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: AppSpacing.gutterSm,
            runSpacing: AppSpacing.gutterXs,
            children: [
              Text(
                shift.name,
                style: AppTypography.labelLg.copyWith(color: textColor),
              ),
              if (shift.isOvernight) ShiftPillBadge.overnight(),
            ],
          ),
        ),
        DataCell(Text(shift.timeRangeLabel, style: bodyTabular)),
        DataCell(Text('${shift.breakMinutes} mnt', style: bodyTabular)),
        DataCell(Text('${shift.lateToleranceMinutes} mnt', style: bodyTabular)),
        DataCell(
          Text(
            shift.netHoursLabel,
            style: AppTypography.labelLg.copyWith(
              color: textColor,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
        DataCell(ShiftPillBadge.shiftActive(isActive: shift.isActive)),
        if (widget.canManage)
          DataCell(
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextButton(
                  onPressed: () => widget.onEditShift(shift),
                  style: TextButton.styleFrom(
                    minimumSize: const Size(0, 32),
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.gutterSm,
                    ),
                  ),
                  child: Text(
                    'Edit',
                    style: AppTypography.labelSm.copyWith(
                      color: AppColors.primary,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: () => widget.onToggleShiftActive(shift),
                  style: TextButton.styleFrom(
                    minimumSize: const Size(0, 32),
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.gutterSm,
                    ),
                  ),
                  child: Text(
                    shift.isActive ? 'Nonaktifkan' : 'Aktifkan',
                    style: AppTypography.labelSm.copyWith(
                      color: shift.isActive
                          ? AppColors.error
                          : AppColors.primary,
                    ),
                  ),
                ),
              ],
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
              DataColumn(
                label: Text('Nama Shift', style: AppTypography.labelSm),
              ),
              DataColumn(
                label: Text('Jam Kerja', style: AppTypography.labelSm),
              ),
              DataColumn(
                label: Text('Istirahat', style: AppTypography.labelSm),
              ),
              DataColumn(
                label: Text('Toleransi Telat', style: AppTypography.labelSm),
              ),
              DataColumn(
                label: Text('Jam Bersih', style: AppTypography.labelSm),
              ),
              DataColumn(label: Text('Status', style: AppTypography.labelSm)),
              if (widget.canManage)
                DataColumn(
                  numeric: true,
                  label: Text('Aksi', style: AppTypography.labelSm),
                ),
            ],
            rows: provider.shifts.map(_buildWebRow).toList(),
          ),
          WebPaginationFooter(
            currentPage: provider.shiftCurrentPage,
            totalPages: provider.totalShiftPages,
            visibleCount: provider.shifts.length,
            totalCount: provider.shiftTotal,
            limit: provider.shiftLimit,
            isLoading: provider.isLoadingShifts,
            hasPreviousPage: provider.hasShiftPreviousPage,
            hasNextPage: provider.hasShiftNextPage,
            onPreviousPage: provider.previousPage,
            onNextPage: provider.nextPage,
            onGoToPage: provider.goToPage,
          ),
        ],
      ),
    );
  }
}

/// Membuka modal dialog Buat / Edit Shift berbasis [ValueNotifier] tanpa `setState`.
Future<Shift?> showShiftFormModal(BuildContext context, {Shift? initialShift}) {
  return showDialog<Shift?>(
    context: context,
    barrierDismissible: false,
    builder: (_) => _ShiftFormDialog(initialShift: initialShift),
  );
}

class _ShiftFormDialog extends StatefulWidget {
  final Shift? initialShift;

  const _ShiftFormDialog({this.initialShift});

  @override
  State<_ShiftFormDialog> createState() => _ShiftFormDialogState();
}

class _ShiftFormDialogState extends State<_ShiftFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _breakController;
  late final TextEditingController _toleranceController;
  late final ValueNotifier<TimeOfDay?> _startTimeNotifier;
  late final ValueNotifier<TimeOfDay?> _endTimeNotifier;
  late final ValueNotifier<int?> _breakMinutesNotifier;
  late final ValueNotifier<bool> _isActiveNotifier;

  @override
  void initState() {
    super.initState();
    final initial = widget.initialShift;
    _nameController = TextEditingController(text: initial?.name);
    _breakController = TextEditingController(
      text: (initial != null) ? initial.breakMinutes.toString() : null,
    );
    _toleranceController = TextEditingController(
      text: (initial != null) ? initial.lateToleranceMinutes.toString() : null,
    );
    _startTimeNotifier = ValueNotifier(
      initial?.startTime ?? const TimeOfDay(hour: 0, minute: 0),
    );
    _endTimeNotifier = ValueNotifier(
      initial?.endTime ?? const TimeOfDay(hour: 0, minute: 0),
    );
    _breakMinutesNotifier = ValueNotifier(initial?.breakMinutes ?? 60);
    _isActiveNotifier = ValueNotifier(initial?.isActive ?? true);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _breakController.dispose();
    _toleranceController.dispose();
    _startTimeNotifier.dispose();
    _endTimeNotifier.dispose();
    _breakMinutesNotifier.dispose();
    _isActiveNotifier.dispose();
    super.dispose();
  }

  Future<void> _pickTime({required ValueNotifier<TimeOfDay?> target}) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: target.value ?? TimeOfDay(hour: 0, minute: 0),
      builder: (ctx, child) {
        return MediaQuery(
          data: MediaQuery.of(ctx).copyWith(alwaysUse24HourFormat: true),
          child: child ?? const SizedBox.shrink(),
        );
      },
    );
    if (picked != null) {
      target.value = picked;
    }
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false) ||
        _startTimeNotifier.value == null ||
        _endTimeNotifier.value == null) {
      return;
    }

    final breakMin = int.tryParse(_breakController.text.trim()) ?? 0;
    final tolMin = int.tryParse(_toleranceController.text.trim()) ?? 0;

    final result = Shift(
      id:
          widget.initialShift?.id ??
          'shift-${DateTime.now().microsecondsSinceEpoch}',
      name: _nameController.text.trim(),
      startTime: _startTimeNotifier.value!,
      endTime: _endTimeNotifier.value!,
      breakMinutes: breakMin,
      lateToleranceMinutes: tolMin,
      isActive: _isActiveNotifier.value,
    );

    Navigator.of(context).pop(result);
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.initialShift != null;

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
          maxWidth: 480,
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
                      isEdit ? 'Edit Shift' : 'Buat Shift Baru',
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
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      AppTextField(
                        label: 'Nama Shift',
                        isRequired: true,
                        controller: _nameController,
                        hintText: 'Contoh: Shift Pagi',
                        validator: (val) {
                          if (val == null || val.trim().isEmpty) {
                            return 'Nama shift wajib diisi';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: AppSpacing.gutterLg),
                      Row(
                        children: [
                          Expanded(
                            child: _buildTimeField(
                              label: 'Jam Masuk',
                              notifier: _startTimeNotifier,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.gutterMd),
                          Expanded(
                            child: _buildTimeField(
                              label: 'Jam Pulang',
                              notifier: _endTimeNotifier,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.gutterLg),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: AppTextField(
                              label: 'Durasi Istirahat (menit)',
                              hintText: 'Contoh: 60',
                              controller: _breakController,
                              keyboardType: TextInputType.number,
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                              ],
                              onChanged: (val) => _breakMinutesNotifier.value =
                                  int.tryParse(val.trim()) ?? 0,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.gutterMd),
                          Expanded(
                            child: AppTextField(
                              label: 'Toleransi Telat (menit)',
                              hintText: 'Contoh: 5',
                              controller: _toleranceController,
                              keyboardType: TextInputType.number,
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                              ],
                              textInputAction: TextInputAction.done,
                            ),
                          ),
                        ],
                      ),
                      if (isEdit) ...[
                        const SizedBox(height: AppSpacing.gutterLg),
                        ValueListenableBuilder<bool>(
                          valueListenable: _isActiveNotifier,
                          builder: (_, isActive, _) => InkWell(
                            onTap: () => _isActiveNotifier.value = !isActive,
                            borderRadius: BorderRadius.circular(
                              AppSpacing.radiusDefault,
                            ),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.gutterMd,
                                vertical: AppSpacing.gutterSm,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.surfaceContainerLow,
                                borderRadius: BorderRadius.circular(
                                  AppSpacing.radiusDefault,
                                ),
                                border: Border.all(
                                  color: AppColors.outlineVariant,
                                ),
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'Status Shift Aktif',
                                    style: AppTypography.labelLg,
                                  ),
                                  Checkbox(
                                    value: isActive,
                                    activeColor: AppColors.primary,
                                    onChanged: (val) =>
                                        _isActiveNotifier.value = val ?? false,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                      const SizedBox(height: AppSpacing.gutterLg),
                      ListenableBuilder(
                        listenable: Listenable.merge([
                          _startTimeNotifier,
                          _endTimeNotifier,
                          _breakMinutesNotifier,
                        ]),
                        builder: (context, _) {
                          if (_startTimeNotifier.value == null ||
                              _endTimeNotifier.value == null ||
                              _breakMinutesNotifier.value == 0) {
                            return const SizedBox.shrink();
                          }

                          final preview = Shift(
                            id: 'preview',
                            name: _nameController.text,
                            startTime:
                                _startTimeNotifier.value ??
                                TimeOfDay(hour: 0, minute: 0),
                            endTime:
                                _endTimeNotifier.value ??
                                TimeOfDay(hour: 0, minute: 0),
                            breakMinutes: _breakMinutesNotifier.value ?? 0,
                            lateToleranceMinutes: 0,
                          );
                          return Container(
                            padding: const EdgeInsets.all(AppSpacing.gutterMd),
                            decoration: BoxDecoration(
                              color: AppColors.surfaceContainerLow,
                              borderRadius: BorderRadius.circular(
                                AppSpacing.radiusLg,
                              ),
                              border: Border.all(
                                color: AppColors.outlineVariant,
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  preview.liveSummaryText,
                                  style: AppTypography.labelLg.copyWith(
                                    fontFeatures: const [
                                      FontFeature.tabularFigures(),
                                    ],
                                  ),
                                ),
                                if (preview.isOvernight) ...[
                                  const SizedBox(height: AppSpacing.gutterXs),
                                  const ShiftPillBadge(
                                    label: 'Shift Lintas Hari (Overnight)',
                                    tone: ShiftPillTone.warning,
                                  ),
                                ],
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
                      'Simpan Shift',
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

  Widget _buildTimeField({
    required String label,
    required ValueNotifier<TimeOfDay?> notifier,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text.rich(
          TextSpan(
            text: label,
            style: AppTypography.labelLg,
            children: [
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
        ValueListenableBuilder<TimeOfDay?>(
          valueListenable: notifier,
          builder: (_, time, _) => InkWell(
            onTap: () => _pickTime(target: notifier),
            borderRadius: BorderRadius.circular(AppSpacing.radiusDefault),
            child: Container(
              height: 40,
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.gutterMd,
              ),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(AppSpacing.radiusDefault),
                border: Border.all(color: AppColors.outlineVariant),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      Shift.formatTimeOfDay(time),
                      style: AppTypography.bodyMd.copyWith(
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                  const Icon(
                    Icons.access_time,
                    size: 16,
                    color: AppColors.onSurfaceVariant,
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _ShiftMobileCard extends StatelessWidget {
  final Shift shift;
  final bool canManage;
  final Function(Shift) onEditShift;
  final Function(Shift) onToggleShiftActive;

  const _ShiftMobileCard({
    required this.shift,
    required this.canManage,
    required this.onToggleShiftActive,
    required this.onEditShift,
  });

  @override
  Widget build(BuildContext context) {
    final titleColor = shift.isActive
        ? AppColors.onSurface
        : AppColors.onSurfaceVariant;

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
                    Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: AppSpacing.gutterXs,
                      runSpacing: AppSpacing.gutterXs,
                      children: [
                        Text(
                          shift.name,
                          style: AppTypography.titleMd.copyWith(
                            color: titleColor,
                          ),
                        ),
                        if (shift.isOvernight) ShiftPillBadge.overnight(),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${shift.timeRangeLabel} · Jam Bersih ${shift.netHoursLabel}',
                      style: AppTypography.labelSm.copyWith(
                        color: AppColors.onSurfaceVariant,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.gutterSm),
              ShiftPillBadge.shiftActive(isActive: shift.isActive),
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
                    'Istirahat ${shift.breakMinutes} mnt · Telat ${shift.lateToleranceMinutes} mnt',
                    style: AppTypography.labelSm.copyWith(
                      color: AppColors.onSurfaceVariant,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
                if (canManage)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextButton(
                        onPressed: () => onEditShift(shift),
                        style: TextButton.styleFrom(
                          minimumSize: const Size(0, 36),
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.gutterSm,
                          ),
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        child: Text(
                          'Edit',
                          style: AppTypography.labelSm.copyWith(
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: () => onToggleShiftActive(shift),
                        style: TextButton.styleFrom(
                          minimumSize: const Size(0, 36),
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.gutterSm,
                          ),
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        child: Text(
                          shift.isActive ? 'Nonaktifkan' : 'Aktifkan',
                          style: AppTypography.labelSm.copyWith(
                            color: shift.isActive
                                ? AppColors.error
                                : AppColors.primary,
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
    );
  }
}

class _MasterShiftFilterBar extends StatelessWidget {
  final bool isDesktop;
  final bool isMobile;

  final TextEditingController searchController;
  final ValueNotifier<String> searchQueryNotifier;
  final ValueNotifier<ShiftStatusFilter> statusFilterNotifier;

  final Function({required ShiftStatusFilter filter}) onApply;

  const _MasterShiftFilterBar({
    this.isDesktop = false,
    this.isMobile = false,
    required this.searchController,
    required this.searchQueryNotifier,
    required this.statusFilterNotifier,
    required this.onApply,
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
          ? Row(
              children: [
                Expanded(flex: 8, child: _buildSearchBar()),
                const SizedBox(width: AppSpacing.gutterMd),
                Expanded(
                  flex: 4,
                  child: _buildStatusDropdown(
                    onChanged: (filter) {
                      statusFilterNotifier.value = filter;
                      onApply(filter: filter);
                    },
                  ),
                ),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildSearchBar(),
                const SizedBox(height: AppSpacing.gutterMd),
                _buildStatusDropdown(
                  onChanged: (filter) {
                    statusFilterNotifier.value = filter;
                    onApply(filter: filter);
                  },
                ),
              ],
            ),
    );
  }

  Widget _buildSearchBar() {
    return ShiftSearchField(
      controller: searchController,
      hintText: 'Cari nama shift...',
      onChanged: (val) {
        searchQueryNotifier.value = val;
      },
    );
  }

  Widget _buildStatusDropdown({
    required ValueChanged<ShiftStatusFilter> onChanged,
  }) {
    return AppFilterDropdown<ShiftStatusFilter>(
      value: statusFilterNotifier.value,
      items: ShiftStatusFilter.values
          .map(
            (filter) =>
                DropdownMenuItem(value: filter, child: Text(filter.label)),
          )
          .toList(),
      onChanged: (val) {
        if (val != null) {
          onChanged(val);
        }
      },
    );
  }

  void _showFilterBottomSheet(BuildContext context) {
    // Temporary filter value.
    ShiftStatusFilter tempStatus = statusFilterNotifier.value;

    AppBottomSheet.show(
      context: context,
      title: 'Filter Master Shift',
      content: StatefulBuilder(
        builder: (context, setModalState) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              AppFilterDropdown<ShiftStatusFilter>(
                value: tempStatus,
                items: ShiftStatusFilter.values
                    .map(
                      (filter) => DropdownMenuItem(
                        value: filter,
                        child: Text(filter.label),
                      ),
                    )
                    .toList(),
                onChanged: (val) {
                  if (val != null) {
                    setModalState(() {
                      tempStatus = val;
                    });
                  }
                },
              ),

              const SizedBox(height: AppSpacing.gutterLg),

              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        setModalState(() {
                          tempStatus = ShiftStatusFilter.values.first;
                        });
                      },
                      child: const Text('Reset'),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.gutterMd),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        // Update main filter only after Apply.
                        statusFilterNotifier.value = tempStatus;

                        onApply(filter: tempStatus);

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
