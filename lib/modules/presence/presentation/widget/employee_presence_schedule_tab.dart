import 'package:flutter/material.dart';
import 'package:flutter_hris_app/core/components/app_card.dart';
import 'package:flutter_hris_app/core/components/app_date_picker_field.dart';
import 'package:flutter_hris_app/core/components/app_empty_card.dart';
import 'package:flutter_hris_app/core/shared/pagination_footer.dart';
import 'package:flutter_hris_app/core/shared/builder/responsive_builder.dart';
import 'package:flutter_hris_app/core/theme/app_theme.dart';
import 'package:flutter_hris_app/core/utils/indonesia_time_helper.dart';
import 'package:flutter_hris_app/modules/auth/domain/entity/user.dart';
import 'package:flutter_hris_app/modules/presence/domain/entity/employee_presence_models.dart';
import 'package:flutter_hris_app/modules/presence/presentation/provider/presence_provider.dart';
import 'package:flutter_hris_app/modules/shift/domain/entity/shift_assignment.dart';
import 'package:flutter_hris_app/modules/shift/presentation/widget/shift_shared_widgets.dart';
import 'package:provider/provider.dart';

/// Sub-tab "Jadwal Shift Saya" milik karyawan hasil konversi `stitch/presence/`.
/// Seluruh state dikelola dengan [ValueNotifier] tanpa `setState`.
class EmployeePresenceScheduleTab extends StatefulWidget {
  final User? currentUser;
  final IndonesiaTimeZone timeZone;
  final ValueNotifier<PresenceShiftRange> rangeNotifier;
  final ValueNotifier<DateTime> startDateNotifier;
  final ValueNotifier<DateTime> endDateNotifier;

  const EmployeePresenceScheduleTab({
    super.key,
    required this.currentUser,
    this.timeZone = IndonesiaTimeZone.wib,
    required this.rangeNotifier,
    required this.startDateNotifier,
    required this.endDateNotifier,
  });

  @override
  State<EmployeePresenceScheduleTab> createState() =>
      _EmployeePresenceScheduleTabState();
}

class _EmployeePresenceScheduleTabState
    extends State<EmployeePresenceScheduleTab> {
  late final PresenceProvider _presenceProvider = context
      .read<PresenceProvider>();

  @override
  void initState() {
    super.initState();
    widget.startDateNotifier.addListener(_fetchSchedules);
    widget.endDateNotifier.addListener(_fetchSchedules);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (!_presenceProvider.hasLoadedShiftAssignment &&
          !_presenceProvider.isLoadingShiftAssignment) {
        _fetchSchedules();
      }
    });
  }

  void _fetchSchedules() {
    _presenceProvider.getShiftAssignments(
      currentUser: widget.currentUser,
      startDate: widget.startDateNotifier.value,
      endDate: widget.endDateNotifier.value,
      page: 1,
    );
  }

  @override
  void dispose() {
    widget.startDateNotifier.removeListener(_fetchSchedules);
    widget.endDateNotifier.removeListener(_fetchSchedules);
    super.dispose();
  }

  void _applyRangePreset(PresenceShiftRange preset) {
    widget.rangeNotifier.value = preset;
    final today = IndonesiaTimeZoneHelper.todayInZone(widget.timeZone);
    if (preset == PresenceShiftRange.next7Days) {
      widget.startDateNotifier.value = today;
      widget.endDateNotifier.value = today.add(const Duration(days: 6));
    } else if (preset == PresenceShiftRange.thisMonth) {
      widget.startDateNotifier.value = DateTime(today.year, today.month, 1);
      widget.endDateNotifier.value = DateTime(today.year, today.month + 1, 0);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([
        widget.rangeNotifier,
        widget.startDateNotifier,
        widget.endDateNotifier,
      ]),
      builder: (context, _) {
        return ResponsiveBuilder(
          mobile: _buildMobileList(),
          tablet: _buildWebView(),
          desktop: _buildWebView(),
        );
      },
    );
  }

  Widget _buildMobileList() {
    return Consumer<PresenceProvider>(
      builder: (context, provider, _) {
        if (provider.isLoadingShiftAssignment &&
            provider.shiftAssignments.isEmpty) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(AppSpacing.gutterXl),
              child: CircularProgressIndicator(),
            ),
          );
        }

        if (provider.shiftAssignmentError != null &&
            provider.shiftAssignments.isEmpty) {
          return AppEmptyCard(message: provider.shiftAssignmentError!);
        }

        if (provider.shiftAssignments.isEmpty) {
          return const AppEmptyCard(
            message: 'Tidak ada jadwal shift yang ditugaskan untuk rentang tanggal ini.',
          );
        }

        return Column(
          children: [
            for (var i = 0; i < provider.shiftAssignments.length; i++) ...[
              _ScheduleCard(
                item: provider.shiftAssignments[i],
                timeZone: widget.timeZone,
                isMobile: true,
              ),
              if (i < provider.shiftAssignments.length - 1)
                const SizedBox(height: AppSpacing.gutterMd),
            ],
          ],
        );
      },
    );
  }

  Widget _buildWebView() {
    return Consumer<PresenceProvider>(
      builder: (context, provider, _) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildWebFilterBar(),
            const SizedBox(height: AppSpacing.gutterMd),
            if (provider.isLoadingShiftAssignment &&
                provider.shiftAssignments.isEmpty)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(AppSpacing.gutterXl),
                  child: CircularProgressIndicator(),
                ),
              )
            else if (provider.shiftAssignmentError != null &&
                provider.shiftAssignments.isEmpty)
              AppEmptyCard(message: provider.shiftAssignmentError!)
            else if (provider.shiftAssignments.isEmpty)
              const AppEmptyCard(
                message: 'Tidak ada jadwal\nBelum ada jadwal yang ditugaskan untuk rentang tanggal ini.',
              )
            else
              _buildWebCard(provider),
          ],
        );
      },
    );
  }

  Widget _buildWebFilterBar() {
    final activeRange = widget.rangeNotifier.value;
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
                'Rentang:',
                style: AppTypography.labelSm.copyWith(
                  color: AppColors.onSurfaceVariant,
                ),
              ),
              _RangeChip(
                label: PresenceShiftRange.next7Days.label,
                selected: activeRange == PresenceShiftRange.next7Days,
                onTap: () => _applyRangePreset(PresenceShiftRange.next7Days),
              ),
              _RangeChip(
                label: PresenceShiftRange.thisMonth.label,
                selected: activeRange == PresenceShiftRange.thisMonth,
                onTap: () => _applyRangePreset(PresenceShiftRange.thisMonth),
              ),
            ],
          ),
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: AppSpacing.gutterSm,
            runSpacing: AppSpacing.gutterSm,
            children: [
              SizedBox(
                width: 148,
                child: AppDatePickerField(
                  date: widget.startDateNotifier.value,
                  height: 36,
                  semanticsLabel: 'Tanggal mulai jadwal',
                  onDateSelected: (picked) {
                    widget.rangeNotifier.value = PresenceShiftRange.custom;
                    widget.startDateNotifier.value = picked;
                  },
                ),
              ),
              Text(
                '–',
                style: AppTypography.bodyMd.copyWith(
                  color: AppColors.onSurfaceVariant,
                ),
              ),
              SizedBox(
                width: 148,
                child: AppDatePickerField(
                  date: widget.endDateNotifier.value,
                  height: 36,
                  semanticsLabel: 'Tanggal akhir jadwal',
                  onDateSelected: (picked) {
                    widget.rangeNotifier.value = PresenceShiftRange.custom;
                    widget.endDateNotifier.value = picked;
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildWebCard(PresenceProvider provider) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < provider.shiftAssignments.length; i++) ...[
          _ScheduleCard(
            item: provider.shiftAssignments[i],
            timeZone: widget.timeZone,
            isMobile: false,
          ),
          if (i < provider.shiftAssignments.length - 1)
            const SizedBox(height: AppSpacing.gutterSm),
        ],
        const SizedBox(height: AppSpacing.gutterMd),
        WebPaginationFooter(
          type: WebFooterType.bordered,
          currentPage: provider.shiftAssignmentCurrentPage,
          totalPages: provider.totalShiftAssignmentPage,
          visibleCount: provider.shiftAssignments.length,
          totalCount: provider.shiftAssignmentTotal,
          limit: provider.shiftAssignmentLimit,
          isLoading: provider.isLoadingShiftAssignment,
          hasPreviousPage: provider.hasShiftAssignmentPreviousPage,
          hasNextPage: provider.hasShiftAssignmentNextPage,
          onPreviousPage: (p) => provider.previousShiftAssignmentPage(
            user: widget.currentUser,
            page: p,
            startDate: widget.startDateNotifier.value,
            endDate: widget.endDateNotifier.value,
          ),
          onNextPage: (p) => provider.nextShiftAssignmentPage(
            user: widget.currentUser,
            endDate: widget.endDateNotifier.value,
            page: p,
            startDate: widget.startDateNotifier.value,
          ),
          onGoToPage: (p) => provider.goToPageShiftAssignment(
            user: widget.currentUser,
            page: p,
            startDate: widget.startDateNotifier.value,
            endDate: widget.endDateNotifier.value,
          ),
        ),
      ],
    );
  }
}

class _ScheduleCard extends StatelessWidget {
  final ShiftAssignment item;
  final IndonesiaTimeZone timeZone;
  final bool isMobile;

  const _ScheduleCard({
    required this.item,
    required this.timeZone,
    required this.isMobile,
  });

  @override
  Widget build(BuildContext context) {
    final isTodayInZone =
        DateTime(item.date.year, item.date.month, item.date.day) ==
        IndonesiaTimeZoneHelper.todayInZone(timeZone);
    final badge = isTodayInZone
        ? const ShiftPillBadge(label: 'Hari Ini', tone: ShiftPillTone.success)
        : (item.isOvernight ? ShiftPillBadge.overnight() : null);

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusDefault),
        border: Border.all(color: AppColors.outlineVariant),
      ),
      clipBehavior: Clip.antiAlias,
      child: Container(
        padding: EdgeInsets.all(
          isMobile ? AppSpacing.gutterMd : AppSpacing.gutterLg,
        ),
        decoration: isTodayInZone
            ? const BoxDecoration(
                border: Border(
                  left: BorderSide(color: AppColors.primary, width: 3),
                ),
              )
            : null,
        child: isMobile
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          AppDatePickerHelper.formatDayDate(item.date),
                          style: AppTypography.labelLg.copyWith(
                            color: AppColors.onSurface,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ),
                      ?badge,
                    ],
                  ),
                  const SizedBox(height: AppSpacing.gutterXs),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          item.shiftName,
                          style: AppTypography.bodyMd.copyWith(
                            color: AppColors.onSurface,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ),
                      Text(
                        item.compactHours,
                        style: AppTypography.bodyMd.copyWith(
                          color: AppColors.onSurfaceVariant,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  ),
                ],
              )
            : Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: AppSpacing.gutterMd,
                runSpacing: AppSpacing.gutterSm,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: AppSpacing.gutterSm,
                        runSpacing: AppSpacing.gutterXs,
                        children: [
                          Text(
                            AppDatePickerHelper.formatDayDate(item.date),
                            style: AppTypography.titleMd.copyWith(
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                          ?badge,
                        ],
                      ),
                      const SizedBox(height: AppSpacing.gutterXs),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              item.shiftName,
                              style: AppTypography.bodyMd.copyWith(
                                color: AppColors.onSurfaceVariant,
                              ),
                            ),
                          ),
                          Text(
                            item.compactHours,
                            style: AppTypography.bodyMd.copyWith(
                              color: AppColors.onSurfaceVariant,
                              fontFeatures: const [FontFeature.tabularFigures()],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  Text(
                    item.compactHours,
                    style: AppTypography.titleMd.copyWith(
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

class _RangeChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _RangeChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final bg = selected ? AppColors.primaryLight : AppColors.surface;
    final border = selected
        ? AppColors.statusSuccessBorder
        : AppColors.outlineVariant;
    final fg = selected ? AppColors.primary : AppColors.onSurface;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.small),
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.gutterMd,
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
