import 'package:flutter/material.dart';
import 'package:flutter_hris_app/core/shared/builder/responsive_builder.dart';
import 'package:flutter_hris_app/core/theme/app_theme.dart';
import 'package:flutter_hris_app/core/utils/indonesia_time_helper.dart';
import 'package:flutter_hris_app/modules/auth/domain/entity/user.dart';
import 'package:flutter_hris_app/modules/presence/domain/entity/employee_presence_models.dart';
import 'package:flutter_hris_app/modules/presence/presentation/provider/presence_provider.dart';
import 'package:flutter_hris_app/modules/presence/presentation/widget/employee_presence_detail_modal.dart';
import 'package:flutter_hris_app/modules/presence/presentation/widget/employee_presence_history_tab.dart';
import 'package:flutter_hris_app/modules/presence/presentation/widget/employee_presence_schedule_tab.dart';
import 'package:flutter_hris_app/modules/shift/domain/entity/shift_enums.dart';
import 'package:provider/provider.dart';

/// Halaman standalone dengan [Scaffold] untuk menampilkan [EmployeePresenceView].
class EmployeePresenceScreen extends StatelessWidget {
  final User? user;
  final bool initialIsShift;
  final EmployeePresenceHeroState initialHeroState;
  final IndonesiaTimeZone? initialTimeZone;

  const EmployeePresenceScreen({
    super.key,
    this.user,
    this.initialIsShift = true,
    this.initialHeroState = EmployeePresenceHeroState.notCheckedIn,
    this.initialTimeZone,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surfaceContainerLow,
      body: SafeArea(
        child: EmployeePresenceView(
          user: user,
          initialIsShift: initialIsShift,
          initialHeroState: initialHeroState,
          initialTimeZone: initialTimeZone,
        ),
      ),
    );
  }
}

/// Konten Presensi Karyawan hasil konversi seluruh desain `stitch/presence/`
/// (`presensi_karyawan_*` dan `detail_presensi_karyawan_*`) yang responsif
/// serta mengelola seluruh state dengan [ValueNotifier] tanpa `setState`.
class EmployeePresenceView extends StatefulWidget {
  final User? user;
  final bool initialIsShift;
  final EmployeePresenceHeroState initialHeroState;
  final IndonesiaTimeZone? initialTimeZone;
  final ValueChanged<bool>? onShiftModeChanged;

  const EmployeePresenceView({
    super.key,
    this.user,
    this.initialIsShift = true,
    this.initialHeroState = EmployeePresenceHeroState.notCheckedIn,
    this.initialTimeZone,
    this.onShiftModeChanged,
  });

  @override
  State<EmployeePresenceView> createState() => _EmployeePresenceViewState();
}

class _EmployeePresenceViewState extends State<EmployeePresenceView> {
  final ValueNotifier<EmployeePresenceSubTab> _activeTabNotifier =
      ValueNotifier(EmployeePresenceSubTab.history);
  late final ValueNotifier<bool> _isShiftNotifier;
  late final ValueNotifier<IndonesiaTimeZone> _timeZoneNotifier;

  // State Riwayat Presensi
  final ValueNotifier<PresenceHistoryPeriod> _historyPeriodNotifier =
      ValueNotifier(PresenceHistoryPeriod.thisMonth);
  final ValueNotifier<DateTime?> _historyCustomDateNotifier = ValueNotifier(
    null,
  );
  final ValueNotifier<AttendanceStatus?> _historyStatusNotifier = ValueNotifier(
    null,
  );
  final ValueNotifier<int> _historyPageNotifier = ValueNotifier(1);

  // State Jadwal Shift Saya
  final ValueNotifier<PresenceShiftRange> _shiftRangeNotifier = ValueNotifier(
    PresenceShiftRange.next7Days,
  );
  late final ValueNotifier<DateTime> _shiftStartDateNotifier;
  late final ValueNotifier<DateTime> _shiftEndDateNotifier;

  void _applyDetectedTimeZone(IndonesiaTimeZone zone) {
    if (_timeZoneNotifier.value == zone) return;
    _timeZoneNotifier.value = zone;
    final today = IndonesiaTimeZoneHelper.todayInZone(zone, DateTime.now());
    if (_shiftRangeNotifier.value == PresenceShiftRange.next7Days) {
      _shiftStartDateNotifier.value = today;
      _shiftEndDateNotifier.value = today.add(const Duration(days: 6));
    } else if (_shiftRangeNotifier.value == PresenceShiftRange.thisMonth) {
      _shiftStartDateNotifier.value = DateTime(today.year, today.month, 1);
      _shiftEndDateNotifier.value = DateTime(today.year, today.month + 1, 0);
    }
  }

  @override
  void initState() {
    super.initState();
    final initialZone =
        widget.initialTimeZone ??
        IndonesiaTimeZoneHelper.detectDeviceTimeZone();
    final today = IndonesiaTimeZoneHelper.todayInZone(initialZone);
    _isShiftNotifier = ValueNotifier(widget.initialIsShift);
    _shiftStartDateNotifier = ValueNotifier(today);
    _shiftEndDateNotifier = ValueNotifier(today.add(const Duration(days: 6)));
    _timeZoneNotifier = ValueNotifier(initialZone);
    _applyDetectedTimeZone(initialZone);
  }

  @override
  void dispose() {
    _isShiftNotifier.dispose();
    _timeZoneNotifier.dispose();
    _activeTabNotifier.dispose();
    _historyPeriodNotifier.dispose();
    _historyCustomDateNotifier.dispose();
    _historyStatusNotifier.dispose();
    _historyPageNotifier.dispose();
    _shiftRangeNotifier.dispose();
    _shiftStartDateNotifier.dispose();
    _shiftEndDateNotifier.dispose();
    super.dispose();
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
    final pad = isMobile ? AppSpacing.gutterLg : AppSpacing.gutterXl;
    final sectionGap = isMobile ? AppSpacing.gutterLg : AppSpacing.gutterXl;

    return SingleChildScrollView(
      padding: EdgeInsets.all(pad),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1040),
          child: Consumer<PresenceProvider>(
            builder: (context, provider, _) {
              return ListenableBuilder(
                listenable: Listenable.merge([
                  _isShiftNotifier,
                  _activeTabNotifier,
                  _timeZoneNotifier,
                ]),
                builder: (context, _) {
                  final isShift = _isShiftNotifier.value;
                  final activeTab = _activeTabNotifier.value;
                  final timeZone = _timeZoneNotifier.value;

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _buildHeader(isMobile: isMobile, isShift: isShift),
                      SizedBox(height: sectionGap),
                      _buildSubTabBar(
                        isMobile: isMobile,
                        isShift: isShift,
                        activeTab: activeTab,
                      ),
                      const SizedBox(height: AppSpacing.gutterMd),
                      if (activeTab == EmployeePresenceSubTab.history ||
                          !isShift)
                        EmployeePresenceHistoryTab(
                          user: widget.user,
                          timeZone: timeZone,
                          periodNotifier: _historyPeriodNotifier,
                          customDateNotifier: _historyCustomDateNotifier,
                          statusFilterNotifier: _historyStatusNotifier,
                          currentPageNotifier: _historyPageNotifier,
                          onTapDetail: (record) => showEmployeePresenceDetail(
                            context,
                            record: record,
                            timeZone: timeZone,
                          ),
                        )
                      else
                        EmployeePresenceScheduleTab(
                          currentUser: widget.user,
                          timeZone: timeZone,
                          rangeNotifier: _shiftRangeNotifier,
                          startDateNotifier: _shiftStartDateNotifier,
                          endDateNotifier: _shiftEndDateNotifier,
                        ),
                    ],
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildHeader({required bool isMobile, required bool isShift}) {
    if (isMobile) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  'Presensi',
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.headlineLg,
                ),
              ),
            ],
          ),
        ],
      );
    }

    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: AppSpacing.gutterMd,
      runSpacing: AppSpacing.gutterMd,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Presensi', style: AppTypography.headlineLg),
            const SizedBox(height: AppSpacing.gutterXs),
            Text(
              'Catat kehadiran harian, pantau riwayat, dan lihat jadwal kerja Anda.',
              style: AppTypography.bodyMd.copyWith(
                color: AppColors.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSubTabBar({
    required bool isMobile,
    required bool isShift,
    required EmployeePresenceSubTab activeTab,
  }) {
    final visibleTabs = isShift
        ? EmployeePresenceSubTab.values
        : const [EmployeePresenceSubTab.history];

    return Container(
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.outlineVariant)),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: visibleTabs.map((tab) {
            final selected = tab == activeTab;
            return Padding(
              padding: EdgeInsets.only(
                right: isMobile ? AppSpacing.gutterLg : AppSpacing.gutterXl,
              ),
              child: InkWell(
                onTap: () => _activeTabNotifier.value = tab,
                child: Container(
                  height: 40,
                  alignment: Alignment.center,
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
    );
  }
}
