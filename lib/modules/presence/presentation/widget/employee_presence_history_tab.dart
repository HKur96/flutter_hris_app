import 'package:flutter/material.dart';
import 'package:flutter_hris_app/core/components/app_card.dart';
import 'package:flutter_hris_app/core/components/app_data_table.dart';
import 'package:flutter_hris_app/core/components/app_date_picker_field.dart';
import 'package:flutter_hris_app/core/components/app_empty_card.dart';
import 'package:flutter_hris_app/core/shared/pagination_footer.dart';
import 'package:flutter_hris_app/core/shared/builder/responsive_builder.dart';
import 'package:flutter_hris_app/core/theme/app_theme.dart';
import 'package:flutter_hris_app/core/utils/indonesia_time_helper.dart';
import 'package:flutter_hris_app/modules/auth/domain/entity/user.dart';
import 'package:flutter_hris_app/modules/presence/domain/entity/employee_presence_models.dart';
import 'package:flutter_hris_app/modules/presence/domain/entity/presence_history.dart';
import 'package:flutter_hris_app/modules/presence/presentation/provider/presence_provider.dart';
import 'package:flutter_hris_app/modules/shift/domain/entity/shift_enums.dart';
import 'package:flutter_hris_app/modules/shift/presentation/widget/shift_shared_widgets.dart';
import 'package:provider/provider.dart';

/// Sub-tab "Riwayat Presensi" milik karyawan hasil konversi `stitch/presence/`.
/// Seluruh reaktivitas dikelola dengan [ValueNotifier] tanpa `setState`.
class EmployeePresenceHistoryTab extends StatefulWidget {
  final User? user;
  final IndonesiaTimeZone timeZone;
  final ValueNotifier<PresenceHistoryPeriod> periodNotifier;
  final ValueNotifier<DateTime?> customDateNotifier;
  final ValueNotifier<AttendanceStatus?> statusFilterNotifier;
  final ValueNotifier<int> currentPageNotifier;
  final int pageSize;
  final ValueChanged<PresenceHistory> onTapDetail;

  const EmployeePresenceHistoryTab({
    super.key,
    required this.user,
    this.timeZone = IndonesiaTimeZone.wib,
    required this.periodNotifier,
    required this.customDateNotifier,
    required this.statusFilterNotifier,
    required this.currentPageNotifier,
    this.pageSize = 10,
    required this.onTapDetail,
  });

  @override
  State<EmployeePresenceHistoryTab> createState() =>
      _EmployeePresenceHistoryTabState();
}

class _EmployeePresenceHistoryTabState
    extends State<EmployeePresenceHistoryTab> {
  late final PresenceProvider _presenceProvider = context
      .read<PresenceProvider>();

  @override
  void initState() {
    super.initState();
    widget.periodNotifier.addListener(_onFilterChanged);
    widget.customDateNotifier.addListener(_onFilterChanged);
    widget.statusFilterNotifier.addListener(_onFilterChanged);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (!_presenceProvider.hasLoadedPresHistory &&
          !_presenceProvider.isLoadingPresHistory) {
        _fetchHistories(page: 1);
      }
    });
  }

  @override
  void dispose() {
    widget.periodNotifier.removeListener(_onFilterChanged);
    widget.customDateNotifier.removeListener(_onFilterChanged);
    widget.statusFilterNotifier.removeListener(_onFilterChanged);
    super.dispose();
  }

  void _onFilterChanged() {
    _fetchHistories(page: 1);
  }

  ({DateTime start, DateTime end}) _resolveDateRange() {
    final today = IndonesiaTimeZoneHelper.todayInZone(widget.timeZone);
    switch (widget.periodNotifier.value) {
      case PresenceHistoryPeriod.thisMonth:
        return (
          start: DateTime(today.year, today.month, 1),
          end: DateTime(today.year, today.month + 1, 0),
        );
      case PresenceHistoryPeriod.last7Days:
        return (start: today.subtract(const Duration(days: 6)), end: today);
      case PresenceHistoryPeriod.customDate:
        final picked = widget.customDateNotifier.value ?? today;
        final d = DateTime(picked.year, picked.month, picked.day);
        return (start: d, end: d);
    }
  }

  void _fetchHistories({required int page}) {
    final range = _resolveDateRange();
    _presenceProvider.getPresenceHistories(
      currentUser: widget.user,
      startDate: range.start,
      endDate: range.end,
      shiftId: null,
      status: PresenceProvider.mapAttendanceStatus(
        widget.statusFilterNotifier.value,
      ),
      updateStatusFilter: true,
      page: page,
      limit: widget.pageSize,
    );
  }

  Future<void> _selectPeriod(
    PresenceHistoryPeriod period,
    BuildContext context,
  ) async {
    if (period == PresenceHistoryPeriod.customDate) {
      final today = IndonesiaTimeZoneHelper.todayInZone(widget.timeZone);
      final picked = await showDatePicker(
        context: context,
        initialDate: widget.customDateNotifier.value ?? today,
        firstDate: DateTime(2024),
        lastDate: DateTime(2030),
      );
      if (picked != null) {
        widget.currentPageNotifier.value = 1;
        widget.periodNotifier.value = PresenceHistoryPeriod.customDate;
        widget.customDateNotifier.value = picked;
      }
      return;
    }
    widget.currentPageNotifier.value = 1;
    widget.periodNotifier.value = period;
  }

  void _selectStatus(AttendanceStatus? status) {
    widget.currentPageNotifier.value = 1;
    widget.statusFilterNotifier.value = status;
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([
        widget.periodNotifier,
        widget.customDateNotifier,
        widget.statusFilterNotifier,
        widget.currentPageNotifier,
      ]),
      builder: (context, _) {
        return ResponsiveBuilder(
          mobile: _buildMobileView(context),
          tablet: _buildWebView(context),
          desktop: _buildWebView(context),
        );
      },
    );
  }

  Widget _buildMobileView(BuildContext context) {
    final range = _resolveDateRange();
    return Consumer<PresenceProvider>(
      builder: (context, provider, _) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildMobileFilter(context),
            const SizedBox(height: AppSpacing.gutterMd),
            if (provider.isLoadingPresHistory && provider.presHistories.isEmpty)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(AppSpacing.gutterXl),
                  child: CircularProgressIndicator(),
                ),
              )
            else if (provider.presHistoryError != null &&
                provider.presHistories.isEmpty)
              AppEmptyCard(message: provider.presHistoryError ?? '')
            else if (provider.presHistories.isEmpty)
              const AppEmptyCard(
                message:
                    'Belum ada riwayat presensi\nCatatan presensi Anda akan muncul di sini setelah melakukan check-in.',
              )
            else ...[
              for (var i = 0; i < provider.presHistories.length; i++) ...[
                _MobilePresenceHistoryCard(
                  record: provider.presHistories[i],
                  timeZone: widget.timeZone,
                  onTapDetail: () =>
                      widget.onTapDetail(provider.presHistories[i]),
                ),
                if (i < provider.presHistories.length - 1)
                  const SizedBox(height: AppSpacing.gutterMd),
              ],
              const SizedBox(height: AppSpacing.gutterMd),
              MobileInfinitePaginationFooter(
                isLoadingMore: provider.isLoadingMorePresHistory,
                hasMore: provider.hasMorePresHistories,
                visibleCount: provider.presHistories.length,
                totalCount: provider.presHistoryTotal,
                loadingText: 'Memuat presensi berikutnya...',
                onLoadMore: () => provider.loadMorePresenceHistories(
                  currentUser: widget.user,
                  startDate: range.start,
                  endDate: range.end,
                  shiftId: null,
                ),
              ),
            ],
          ],
        );
      },
    );
  }

  Widget _buildWebView(BuildContext context) {
    return Consumer<PresenceProvider>(
      builder: (context, provider, _) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildWebFilterBar(context),
            const SizedBox(height: AppSpacing.gutterMd),
            if (provider.isLoadingPresHistory && provider.presHistories.isEmpty)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(AppSpacing.gutterXl),
                  child: CircularProgressIndicator(),
                ),
              )
            else if (provider.presHistoryError != null &&
                provider.presHistories.isEmpty)
              AppEmptyCard(message: provider.presHistoryError ?? '')
            else if (provider.presHistories.isEmpty)
              const AppEmptyCard(
                message:
                    'Belum ada riwayat presensi\nCatatan presensi Anda akan muncul di sini setelah melakukan check-in.',
              )
            else
              _buildWebCard(provider),
          ],
        );
      },
    );
  }

  DataRow _buildWebRow(PresenceHistory record) {
    final tabular = AppTypography.bodyMd.copyWith(
      color: AppColors.onSurface,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    final muted = AppTypography.bodyMd.copyWith(
      color: AppColors.onSurfaceVariant,
    );

    final clockIn = record.clockInInZone(widget.timeZone);
    final clockOut = record.clockOutInZone(widget.timeZone);

    return DataRow(
      cells: [
        DataCell(
          Text(
            IndonesiaTimeZoneHelper.formatShortDate(
              record.date,
              widget.timeZone,
            ),
            style: AppTypography.labelLg.copyWith(
              color: AppColors.onSurface,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
        DataCell(Text(record.shiftName, style: AppTypography.bodyMd)),
        DataCell(
          clockIn == null
              ? Text('-', style: muted)
              : _TimeWithSourceBadge(
                  time: '$clockIn ${widget.timeZone.code}',
                  source: record.source,
                ),
        ),
        DataCell(
          clockOut != null
              ? _TimeWithSourceBadge(
                  time: '$clockOut ${widget.timeZone.code}',
                  source: record.source,
                )
              : record.isPendingCheckOut
              ? Text(
                  'Belum Check-Out',
                  style: AppTypography.labelSm.copyWith(
                    color: AppColors.statusWarning,
                  ),
                )
              : Text('-', style: muted),
        ),
        DataCell(
          Text(
            record.durationLabel ?? '-',
            style: record.durationLabel != null ? tabular : muted,
          ),
        ),
        DataCell(ShiftPillBadge.attendanceStatus(record.status)),
        DataCell(
          Text(
            record.note != null && record.note!.isNotEmpty ? record.note! : '-',
            style: muted,
          ),
        ),
        DataCell(
          TextButton(
            onPressed: () => widget.onTapDetail(record),
            style: TextButton.styleFrom(
              minimumSize: const Size(0, 32),
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.gutterSm,
              ),
            ),
            child: Text(
              'Detail',
              style: AppTypography.labelSm.copyWith(color: AppColors.primary),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildWebFilterBar(BuildContext context) {
    final activePeriod = widget.periodNotifier.value;
    final activeStatus = widget.statusFilterNotifier.value;

    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.gutterMd),
      borderColor: AppColors.outlineVariant,
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: AppSpacing.gutterMd,
        runSpacing: AppSpacing.gutterMd,
        children: [
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: AppSpacing.gutterSm,
            runSpacing: AppSpacing.gutterSm,
            children: [
              Text(
                'Periode:',
                style: AppTypography.labelSm.copyWith(
                  color: AppColors.onSurfaceVariant,
                ),
              ),
              for (final period in PresenceHistoryPeriod.values)
                _FilterChipButton(
                  label:
                      period == PresenceHistoryPeriod.customDate &&
                          activePeriod == PresenceHistoryPeriod.customDate &&
                          widget.customDateNotifier.value != null
                      ? AppDatePickerHelper.formatShortDate(
                          widget.customDateNotifier.value!,
                        )
                      : period.label,
                  selected: activePeriod == period,
                  isPrimaryTone: true,
                  onTap: () => _selectPeriod(period, context),
                ),
            ],
          ),
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: AppSpacing.gutterXs,
            runSpacing: AppSpacing.gutterXs,
            children: [
              _FilterChipButton(
                label: 'Semua',
                selected: activeStatus == null,
                darkSelected: true,
                onTap: () => _selectStatus(null),
              ),
              for (final status in AttendanceStatus.values)
                _FilterChipButton(
                  label: status.label,
                  selected: activeStatus == status,
                  darkSelected: true,
                  onTap: () => _selectStatus(status),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildWebCard(PresenceProvider provider) {
    final range = _resolveDateRange();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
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
                    label: Text('Tanggal', style: AppTypography.labelSm),
                  ),
                  DataColumn(
                    label: Text('Jadwal / Shift', style: AppTypography.labelSm),
                  ),
                  DataColumn(
                    label: Text('Masuk', style: AppTypography.labelSm),
                  ),
                  DataColumn(
                    label: Text('Pulang', style: AppTypography.labelSm),
                  ),
                  DataColumn(
                    label: Text('Durasi', style: AppTypography.labelSm),
                  ),
                  DataColumn(
                    label: Text('Status', style: AppTypography.labelSm),
                  ),
                  DataColumn(
                    label: Text('Catatan', style: AppTypography.labelSm),
                  ),
                  DataColumn(
                    numeric: true,
                    label: Text('Aksi', style: AppTypography.labelSm),
                  ),
                ],
                rows: provider.presHistories
                    .map<DataRow>(_buildWebRow)
                    .toList(),
              ),
              WebPaginationFooter(
                currentPage: provider.presHistoryCurrentPage,
                totalPages: provider.totalPresHistoryPage,
                visibleCount: provider.presHistories.length,
                totalCount: provider.presHistoryTotal,
                limit: provider.presHistoryLimit,
                isLoading: provider.isLoadingPresHistory,
                hasPreviousPage: provider.hasPresHistoryPreviousPage,
                hasNextPage: provider.hasPresHistoryNextPage,
                onPreviousPage: (page) =>
                    provider.previousPresenceHistoriesPage(
                      currentUser: widget.user,
                      startDate: range.start,
                      endDate: range.end,
                      page: page,
                      shiftId: null,
                    ),
                onNextPage: (page) => provider.nextPresenceHistoriesPage(
                  currentUser: widget.user,
                  startDate: range.start,
                  endDate: range.end,
                  page: page,
                  shiftId: null,
                ),
                onGoToPage: (page) => provider.goToPagePresenceHistories(
                  currentUser: widget.user,
                  startDate: range.start,
                  endDate: range.end,
                  page: page,
                  shiftId: null,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMobileFilter(BuildContext context) {
    final activeStatus = widget.statusFilterNotifier.value;
    final activePeriod = widget.periodNotifier.value;

    return Wrap(
      spacing: AppSpacing.gutterXs,
      runSpacing: AppSpacing.gutterXs,
      children: [
        _FilterChipButton(
          label: PresenceHistoryPeriod.thisMonth.label,
          selected: activePeriod == PresenceHistoryPeriod.thisMonth,
          isPrimaryTone: true,
          onTap: () => _selectPeriod(PresenceHistoryPeriod.thisMonth, context),
        ),
        _FilterChipButton(
          label: 'Semua',
          selected: activeStatus == null,
          onTap: () => _selectStatus(null),
        ),
        _FilterChipButton(
          label: AttendanceStatus.present.label,
          selected: activeStatus == AttendanceStatus.present,
          onTap: () => _selectStatus(AttendanceStatus.present),
        ),
        _FilterChipButton(
          label: AttendanceStatus.late.label,
          selected: activeStatus == AttendanceStatus.late,
          onTap: () => _selectStatus(AttendanceStatus.late),
        ),
      ],
    );
  }
}

class _MobilePresenceHistoryCard extends StatelessWidget {
  final PresenceHistory record;
  final IndonesiaTimeZone timeZone;
  final VoidCallback onTapDetail;

  const _MobilePresenceHistoryCard({
    required this.record,
    required this.timeZone,
    required this.onTapDetail,
  });

  @override
  Widget build(BuildContext context) {
    final clockIn = record.clockInInZone(timeZone);
    final clockOut = record.clockOutInZone(timeZone);
    final String leftMeta;

    if (clockIn != null && clockOut != null) {
      final dur = record.durationLabel != null
          ? ' · ${record.durationLabel}'
          : '';
      leftMeta = '$clockIn – $clockOut ${timeZone.code}$dur';
    } else if (clockIn != null) {
      final src = record.source ?? 'GPS';
      leftMeta = 'Masuk $clockIn ${timeZone.code} · $src tercatat';
    } else {
      leftMeta = 'Belum ada catatan masuk';
    }

    final rightWidget = record.isPendingCheckOut
        ? Text(
            'Belum Check-Out',
            style: AppTypography.labelSm.copyWith(
              color: AppColors.statusWarning,
            ),
          )
        : (record.source != null && record.source!.isNotEmpty
              ? Text(
                  '${record.source} tercatat',
                  style: AppTypography.labelSm.copyWith(
                    color: AppColors.onSurfaceVariant,
                  ),
                )
              : const SizedBox.shrink());

    final footerCaption = (record.note != null && record.note!.isNotEmpty)
        ? record.note!
        : record.shiftName;

    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.gutterMd),
      borderColor: AppColors.outlineVariant,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                IndonesiaTimeZoneHelper.formatShortDate(record.date, timeZone),
                style: AppTypography.labelLg.copyWith(
                  color: AppColors.onSurface,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              ShiftPillBadge.attendanceStatus(record.status),
            ],
          ),
          const SizedBox(height: AppSpacing.gutterSm),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  leftMeta,
                  style: AppTypography.bodyMd.copyWith(
                    color: AppColors.onSurfaceVariant,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.gutterSm),
              rightWidget,
            ],
          ),
          const SizedBox(height: AppSpacing.gutterSm),
          Container(
            padding: const EdgeInsets.only(top: AppSpacing.gutterXs),
            decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: AppColors.outlineVariant)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    footerCaption,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.labelSm.copyWith(
                      color: AppColors.onSurfaceVariant,
                    ),
                  ),
                ),
                InkWell(
                  onTap: onTapDetail,
                  borderRadius: BorderRadius.circular(AppRadius.small),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.gutterXs,
                      vertical: 4,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Detail',
                          style: AppTypography.labelSm.copyWith(
                            color: AppColors.primary,
                          ),
                        ),
                        const Icon(
                          Icons.chevron_right,
                          size: 16,
                          color: AppColors.primary,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TimeWithSourceBadge extends StatelessWidget {
  final String time;
  final String? source;

  const _TimeWithSourceBadge({required this.time, this.source});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          time,
          style: AppTypography.bodyMd.copyWith(
            color: AppColors.onSurface,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
        if (source != null && source!.isNotEmpty) ...[
          const SizedBox(width: AppSpacing.gutterXs),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: AppColors.surfaceSubtle,
              borderRadius: BorderRadius.circular(AppRadius.small),
              border: Border.all(color: AppColors.outlineVariant),
            ),
            child: Text(
              source!,
              style: AppTypography.monoSm.copyWith(
                color: AppColors.onSurface,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _FilterChipButton extends StatelessWidget {
  final String label;
  final bool selected;
  final bool isPrimaryTone;
  final bool darkSelected;
  final VoidCallback onTap;

  const _FilterChipButton({
    required this.label,
    required this.selected,
    required this.onTap,
    this.isPrimaryTone = false,
    this.darkSelected = false,
  });

  @override
  Widget build(BuildContext context) {
    final Color bg;
    final Color border;
    final Color fg;

    if (selected && darkSelected) {
      bg = AppColors.onSurface;
      border = AppColors.onSurface;
      fg = AppColors.surface;
    } else if (selected && isPrimaryTone) {
      bg = AppColors.primaryLight;
      border = AppColors.statusSuccessBorder;
      fg = AppColors.primary;
    } else if (selected) {
      bg = AppColors.primaryLight;
      border = AppColors.statusSuccessBorder;
      fg = AppColors.primary;
    } else {
      bg = AppColors.surface;
      border = AppColors.outlineVariant;
      fg = AppColors.onSurface;
    }

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.small),
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.gutterSm,
          vertical: 6,
        ),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(AppRadius.small),
          border: Border.all(color: border),
        ),
        child: Text(label, style: AppTypography.labelSm.copyWith(color: fg)),
      ),
    );
  }
}
