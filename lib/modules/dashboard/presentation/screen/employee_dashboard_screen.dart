import 'package:flutter/material.dart';
import 'package:flutter_hris_app/core/config/extension.dart';
import 'package:flutter_hris_app/core/theme/app_colors.dart';
import 'package:flutter_hris_app/core/theme/app_radius.dart';
import 'package:flutter_hris_app/core/theme/app_spacing.dart';
import 'package:flutter_hris_app/core/theme/app_typography.dart';
import 'package:flutter_hris_app/core/utils/indonesia_time_helper.dart';
import 'package:flutter_hris_app/modules/auth/domain/entity/user.dart';
import 'package:flutter_hris_app/modules/presence/domain/entity/employee_presence_models.dart';
import 'package:flutter_hris_app/modules/presence/domain/entity/presence_history.dart';
import 'package:flutter_hris_app/modules/presence/presentation/provider/presence_provider.dart';
import 'package:flutter_hris_app/modules/presence/presentation/widget/employee_presence_hero_card.dart';
import 'package:flutter_hris_app/modules/shell/presentation/employee_shell.dart';
import 'package:flutter_hris_app/modules/shift/domain/entity/shift_assignment.dart';
import 'package:flutter_hris_app/modules/shift/domain/entity/shift_enums.dart';
import 'package:geolocator/geolocator.dart';
import 'package:provider/provider.dart';

class EmployeeDashboardScreen extends StatefulWidget {
  final User? user;
  final EmployeePresenceHeroState initialHeroState;

  const EmployeeDashboardScreen({
    super.key,
    this.user,
    required this.initialHeroState,
  });

  @override
  State<EmployeeDashboardScreen> createState() =>
      _EmployeeDashboardScreenState();
}

class _EmployeeDashboardScreenState extends State<EmployeeDashboardScreen> {
  final _attendanceStateNotifier = ValueNotifier<EmployeeAttendanceState>(
    EmployeeAttendanceState.notCheckedIn,
  );
  late final ValueNotifier<EmployeePresenceHeroState> _heroStateNotifier;
  late final ValueNotifier<IndonesiaTimeZone> _timeZoneNotifier;

  final TextEditingController _noteController = TextEditingController();
  final ValueNotifier<DateTime?> _checkInTimeNotifier = ValueNotifier(null);
  final ValueNotifier<DateTime?> _checkOutTimeNotifier = ValueNotifier(null);
  final ValueNotifier<String?> _totalDurationNotifier = ValueNotifier(null);

  final ValueNotifier<({double lat, double lng, bool isMock})?>
  _gpsPositionNotifier = ValueNotifier(null);
  final ValueNotifier<String> _gpsLabelNotifier = ValueNotifier(
    'Mendeteksi lokasi GPS...',
  );

  static const List<EmployeeActivityItem> _recentActivities = [
    EmployeeActivityItem(
      title: 'Pengajuan Cuti Tahunan',
      subtitle: '03–04 Des 2026 · 2 hari',
      statusLabel: 'PENDING',
      tone: ActivityStatusTone.pending,
    ),
    EmployeeActivityItem(
      title: 'Borongan: Kemeja Lengan Panjang',
      subtitle: '01 Des 2026 · 24 pcs (Rp 120.000)',
      statusLabel: 'APPROVED',
      tone: ActivityStatusTone.approved,
    ),
    EmployeeActivityItem(
      title: 'Pengajuan Lembur',
      subtitle: '28 Nov 2026 · 3 jam',
      statusLabel: 'REJECTED',
      tone: ActivityStatusTone.rejected,
    ),
  ];

  void _setHeroState(EmployeePresenceHeroState nextState) {
    _heroStateNotifier.value = nextState;
    final now = DateTime.now();
    if (nextState == EmployeePresenceHeroState.workingLate ||
        nextState == EmployeePresenceHeroState.workingPresent) {
      _checkInTimeNotifier.value ??= now;
    } else if (nextState == EmployeePresenceHeroState.completed) {
      final checkIn = _checkInTimeNotifier.value ?? now;
      _checkInTimeNotifier.value = checkIn;
      _checkOutTimeNotifier.value ??= now;
      _totalDurationNotifier.value ??= IndonesiaTimeZoneHelper.formatDuration(
        _checkOutTimeNotifier.value!.difference(checkIn),
      );
    } else if (nextState == EmployeePresenceHeroState.notCheckedIn) {
      _checkInTimeNotifier.value = null;
      _checkOutTimeNotifier.value = null;
      _totalDurationNotifier.value = null;
    }
  }

  EmployeePresenceHeroState _resolveInitialHeroState() {
    if (widget.user != null && widget.user!.employeeId.isEmpty) {
      return EmployeePresenceHeroState.blockedError;
    }
    return widget.initialHeroState;
  }

  Future<void> _loadInitialPresenceData() async {
    final provider = context.read<PresenceProvider>();
    final zone = _timeZoneNotifier.value;
    final today = IndonesiaTimeZoneHelper.todayInZone(zone);

    if (widget.user?.isShift == true &&
        !provider.hasLoadedTodayShiftAssignment &&
        !provider.isLoadingTodayShiftAssignment) {
      await provider.getTodayShiftAssignment(today);
    }

    if (!mounted) return;

    if (!provider.hasLoadedTodayAttendance &&
        !provider.isLoadingTodayAttendance) {
      await provider.getTodayAttendance(today);
    }

    if (!mounted) return;
    _syncHeroWithTodayRecord(provider.todayAttendance);
  }

  void _syncHeroWithTodayRecord(PresenceHistory? todayRecord) {
    if (todayRecord == null) return;

    if (todayRecord.checkIn != null && todayRecord.checkOut != null) {
      _checkInTimeNotifier.value = todayRecord.checkIn;
      _checkOutTimeNotifier.value = todayRecord.checkOut;
      _totalDurationNotifier.value =
          todayRecord.durationLabel ??
          IndonesiaTimeZoneHelper.formatDuration(
            todayRecord.checkOut!.difference(todayRecord.checkIn!),
          );
      _heroStateNotifier.value = EmployeePresenceHeroState.completed;
    } else if (todayRecord.isPendingCheckOut) {
      _checkInTimeNotifier.value = todayRecord.checkIn;
      _heroStateNotifier.value = todayRecord.status == AttendanceStatus.late
          ? EmployeePresenceHeroState.workingLate
          : EmployeePresenceHeroState.workingPresent;
    }
  }

  Future<void> _detectGpsLocation() async {
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        if (mounted) _gpsLabelNotifier.value = 'Layanan GPS nonaktif';
        return;
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        if (mounted) _gpsLabelNotifier.value = 'Izin lokasi GPS ditolak';
        return;
      }

      final position = await Geolocator.getCurrentPosition();
      if (!mounted) return;
      _gpsPositionNotifier.value = (
        lat: position.latitude,
        lng: position.longitude,
        isMock: position.isMocked,
      );
      _gpsLabelNotifier.value =
          '${position.latitude.toStringAsFixed(6)}, ${position.longitude.toStringAsFixed(6)}';
      final detectedZone =
          IndonesiaTimeZoneHelper.detectTimeZoneFromCoordinates(
            latitude: position.latitude,
            longitude: position.longitude,
          );
      _timeZoneNotifier.value = detectedZone;
    } catch (_) {
      if (mounted) {
        _gpsLabelNotifier.value = 'Lokasi GPS tidak tersedia';
      }
    }
  }

  Future<void> _handleCheckIn() async {
    if (_gpsPositionNotifier.value == null) {
      await _detectGpsLocation();
    }
    if (!mounted) return;

    final provider = context.read<PresenceProvider>();
    final note = _noteController.text.trim();
    final now = DateTime.now();
    final pos = _gpsPositionNotifier.value;

    final ok = await provider.checkIn(
      date: now,
      notes: note.isNotEmpty ? note : null,
      isMockLocation: pos?.isMock ?? false,
      lat: pos?.lat ?? 0,
      long: pos?.lng ?? 0,
    );
    if (!mounted) return;

    final zone = _timeZoneNotifier.value;
    if (!ok) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(provider.actionError ?? 'Gagal mencatat Check-In'),
          ),
        );
      return;
    }

    final todayRecord = provider.todayAttendance;
    final checkInAt = todayRecord?.checkIn ?? now;
    _checkInTimeNotifier.value = checkInAt;
    _heroStateNotifier.value = todayRecord?.status == AttendanceStatus.late
        ? EmployeePresenceHeroState.workingLate
        : EmployeePresenceHeroState.workingPresent;

    final timeWithZone = IndonesiaTimeZoneHelper.formatHmWithZone(
      checkInAt,
      zone,
    );
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Check-In berhasil dicatat ($timeWithZone · GPS)'),
        ),
      );
  }

  Future<void> _handleCheckOut() async {
    if (_gpsPositionNotifier.value == null) {
      await _detectGpsLocation();
    }
    if (!mounted) return;

    final provider = context.read<PresenceProvider>();
    final note = _noteController.text.trim();
    final now = DateTime.now();
    final pos = _gpsPositionNotifier.value;

    final ok = await provider.checkOut(
      date: now,
      notes: note.isNotEmpty ? note : null,
      isMockLocation: pos?.isMock ?? false,
      lat: pos?.lat ?? 0,
      long: pos?.lng ?? 0,
    );
    if (!mounted) return;

    final zone = _timeZoneNotifier.value;
    if (!ok) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(provider.actionError ?? 'Gagal mencatat Check-Out'),
          ),
        );
      return;
    }

    final todayRecord = provider.todayAttendance;
    final checkInAt = todayRecord?.checkIn ?? _checkInTimeNotifier.value ?? now;
    final checkOutAt = todayRecord?.checkOut ?? now;
    final duration =
        todayRecord?.durationLabel ??
        IndonesiaTimeZoneHelper.formatDuration(
          checkOutAt.difference(checkInAt),
        );

    _checkInTimeNotifier.value = checkInAt;
    _checkOutTimeNotifier.value = checkOutAt;
    _totalDurationNotifier.value = duration;
    _heroStateNotifier.value = EmployeePresenceHeroState.completed;

    final timeWithZone = IndonesiaTimeZoneHelper.formatHmWithZone(
      checkOutAt,
      zone,
    );
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            'Check-Out berhasil dicatat ($timeWithZone · $duration)',
          ),
        ),
      );
  }

  void _init() {
    _timeZoneNotifier = ValueNotifier(
      IndonesiaTimeZoneHelper.detectDeviceTimeZone(),
    );
    _heroStateNotifier = ValueNotifier(_resolveInitialHeroState());

    if (_heroStateNotifier.value == EmployeePresenceHeroState.workingLate ||
        _heroStateNotifier.value == EmployeePresenceHeroState.workingPresent) {
      _checkInTimeNotifier.value = DateTime.now();
    } else if (_heroStateNotifier.value ==
        EmployeePresenceHeroState.completed) {
      final now = DateTime.now();
      _checkInTimeNotifier.value = now;
      _checkOutTimeNotifier.value = now;
      _totalDurationNotifier.value = IndonesiaTimeZoneHelper.formatDuration(
        Duration.zero,
      );
    }
  }

  @override
  void initState() {
    super.initState();
    _init();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _detectGpsLocation();
      _loadInitialPresenceData();
    });
  }

  @override
  void dispose() {
    _attendanceStateNotifier.dispose();
    _noteController.dispose();
    _checkInTimeNotifier.dispose();
    _checkOutTimeNotifier.dispose();
    _totalDurationNotifier.dispose();
    _gpsPositionNotifier.dispose();
    _gpsLabelNotifier.dispose();
    _heroStateNotifier.dispose();
    _timeZoneNotifier.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant EmployeeDashboardScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialHeroState != widget.initialHeroState) {
      _setHeroState(widget.initialHeroState);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.gutterXl),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1040),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // 1. Hero Attendance Card ("Presensi Hari Ini")
              _buildHeroAttendanceCard(context.isMobile),
              const SizedBox(height: AppSpacing.gutterXl),

              // 2. Personal Summary Cards (3-col row)
              _buildPersonalSummaryGrid(),
              const SizedBox(height: AppSpacing.gutterXl),

              // 3. Quick Actions Row
              _buildQuickActions(),
              const SizedBox(height: AppSpacing.gutterXl),

              // 4. Recent Personal Activity
              _buildRecentActivityCard(),
            ],
          ),
        ),
      ),
    );
  }

  /// 1. Hero Attendance Card ("Presensi Hari Ini") with Interactive State A / B / C
  Widget _buildHeroAttendanceCard(bool isMobile) {
    return Selector<
      PresenceProvider,
      ({PresenceHistory? presenceHistory, ShiftAssignment? todayShift})
    >(
      selector: (_, p) => (
        presenceHistory: p.todayAttendance,
        todayShift: p.todayShiftAssignment,
      ),
      builder: (context, state, _) {
        return ListenableBuilder(
          listenable: Listenable.merge([
            _timeZoneNotifier,
            _heroStateNotifier,
            _checkInTimeNotifier,
            _checkOutTimeNotifier,
            _totalDurationNotifier,
          ]),
          builder: (context, _) {
            final timeZone = _timeZoneNotifier.value;
            final isShift = widget.user?.isShift == true;
            final heroState = _heroStateNotifier.value;

            final shiftStripText =
                state.todayShift != null && state.todayShift!.id.isNotEmpty
                ? 'Jadwal Shift Hari Ini: ${state.todayShift!.shiftName} (${state.todayShift!.compactHours})'
                : 'Jadwal Shift Hari Ini: Tidak ada shift terjadwal';

            final checkInDt = _checkInTimeNotifier.value;
            final checkOutDt = _checkOutTimeNotifier.value;
            final checkInLabel = checkInDt != null
                ? IndonesiaTimeZoneHelper.formatClockHm(checkInDt, timeZone)
                : '—';
            final checkOutLabel = checkOutDt != null
                ? IndonesiaTimeZoneHelper.formatClockHm(checkOutDt, timeZone)
                : '—';
            final totalDurationLabel =
                _totalDurationNotifier.value ??
                (checkInDt != null && checkOutDt != null
                    ? IndonesiaTimeZoneHelper.formatDuration(
                        checkOutDt.difference(checkInDt),
                      )
                    : '—');
            return EmployeePresenceHeroCard(
              isMobile: isMobile,
              isShift: isShift,
              heroState: heroState,
              noteController: _noteController,
              timeZone: timeZone,
              shiftStripText: shiftStripText,
              // TODO: HANDLE REGULAR STRIP TEXT BY GET STORE SETTINGS
              regularStripText:
                  'Jam Kerja Toko: 09:00 – 17:00 ${timeZone.code} · Istirahat 60 menit',
              checkInTimeLabel: checkInLabel,
              checkOutTimeLabel: checkOutLabel,
              totalDurationLabel: totalDurationLabel,
              onCheckIn: _handleCheckIn,
              onCheckOut: _handleCheckOut,
              attendanceStatus: state.presenceHistory?.status ?? AttendanceStatus.absent,
            );
          },
        );
      },
    );
  }

  /// 2. Personal Summary Cards (3-col row)
  Widget _buildPersonalSummaryGrid() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final crossAxisCount = width >= 640 ? 3 : 1;
        const spacing = AppSpacing.gutterLg;
        final cardWidth =
            (width - (spacing * (crossAxisCount - 1))) / crossAxisCount;

        const cards = [
          _SummaryMetricCard(
            label: 'Sisa Cuti Tahunan',
            value: '10 Hari',
            sublabel: 'Terpakai 2 dari 12 hari',
          ),
          _SummaryMetricCard(
            label: 'Hasil Borongan Bulan Ini',
            value: 'Rp 1.290.000',
            sublabel: '86 pcs selesai · + Gaji Pokok',
          ),
          _SummaryMetricCard(
            label: 'Kasbon Aktif',
            value: 'Rp 500.000',
            sublabel: 'Sisa 1x cicilan bulan ini',
          ),
        ];

        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: cards
              .map((card) => SizedBox(width: cardWidth, child: card))
              .toList(),
        );
      },
    );
  }

  /// 3. Quick Actions Row
  Widget _buildQuickActions() {
    const actions = [
      'Ajukan Cuti',
      'Ajukan Lembur',
      'Ajukan Kasbon',
      'Lihat Slip Gaji',
    ];

    return Wrap(
      spacing: AppSpacing.gutterSm,
      runSpacing: AppSpacing.gutterSm,
      children: actions.map((label) {
        return SizedBox(
          height: 40,
          child: OutlinedButton(
            onPressed: () {},
            style: OutlinedButton.styleFrom(
              backgroundColor: AppColors.surface,
              foregroundColor: AppColors.onSurface,
              side: const BorderSide(color: AppColors.outlineVariant),
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.gutterLg,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppSpacing.radiusDefault),
              ),
            ),
            child: Text(label, style: AppTypography.labelLg),
          ),
        );
      }).toList(),
    );
  }

  /// 4. Recent Personal Activity
  Widget _buildRecentActivityCard() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(color: AppColors.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.gutterLg,
              vertical: AppSpacing.gutterMd,
            ),
            decoration: const BoxDecoration(
              border: Border(
                bottom: BorderSide(color: AppColors.outlineVariant),
              ),
            ),
            child: Text('Aktivitas Terakhir', style: AppTypography.titleMd),
          ),
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _recentActivities.length,
            separatorBuilder: (_, _) => const Divider(
              height: 1,
              thickness: 1,
              color: AppColors.outlineVariant,
            ),
            itemBuilder: (context, index) {
              final item = _recentActivities[index];
              return Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.gutterLg,
                  vertical: AppSpacing.gutterMd,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(item.title, style: AppTypography.labelLg),
                          const SizedBox(height: AppSpacing.gutterXs),
                          Text(item.subtitle, style: AppTypography.labelSm),
                        ],
                      ),
                    ),
                    const SizedBox(width: AppSpacing.gutterMd),
                    _ActivityStatusBadge(
                      label: item.statusLabel,
                      tone: item.tone,
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _SummaryMetricCard extends StatelessWidget {
  final String label;
  final String value;
  final String sublabel;

  const _SummaryMetricCard({
    required this.label,
    required this.value,
    required this.sublabel,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.gutterLg),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(color: AppColors.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: AppTypography.labelSm),
          const SizedBox(height: AppSpacing.gutterSm),
          Text(value, style: AppTypography.displayLg),
          const SizedBox(height: AppSpacing.gutterSm),
          Text(sublabel, style: AppTypography.labelSm),
        ],
      ),
    );
  }
}

class _ActivityStatusBadge extends StatelessWidget {
  final String label;
  final ActivityStatusTone tone;

  const _ActivityStatusBadge({required this.label, required this.tone});

  @override
  Widget build(BuildContext context) {
    final (bg, border, fg) = switch (tone) {
      ActivityStatusTone.pending => (
        AppColors.statusWarningBg,
        AppColors.statusWarningBorder,
        AppColors.statusWarning,
      ),
      ActivityStatusTone.approved => (
        AppColors.statusSuccessBg,
        AppColors.statusSuccessBorder,
        AppColors.primary,
      ),
      ActivityStatusTone.rejected => (
        AppColors.statusDangerBg,
        AppColors.statusDangerBorder,
        AppColors.error,
      ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.gutterSm,
        vertical: 2,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppRadius.small),
        border: Border.all(color: border),
      ),
      child: Text(label, style: AppTypography.labelSm.copyWith(color: fg)),
    );
  }
}
