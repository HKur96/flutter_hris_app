import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_hris_app/core/components/app_card.dart';
import 'package:flutter_hris_app/core/components/app_primary_button.dart';
import 'package:flutter_hris_app/core/components/app_text_field.dart';
import 'package:flutter_hris_app/core/theme/app_theme.dart';
import 'package:flutter_hris_app/core/utils/indonesia_time_helper.dart';
import 'package:flutter_hris_app/modules/presence/domain/entity/employee_presence_models.dart';
import 'package:flutter_hris_app/modules/shift/domain/entity/shift_enums.dart';
import 'package:flutter_hris_app/modules/shift/presentation/widget/shift_shared_widgets.dart';

/// Hero Card "Presensi Hari Ini" hasil konversi `presensi_karyawan_mobile` dan `_web`.
/// Seluruh state dikelola reaktif dengan [ValueNotifier] tanpa `setState`.
class EmployeePresenceHeroCard extends StatelessWidget {
  final bool isMobile;
  final bool isShift;
  final EmployeePresenceHeroState heroState;
  final TextEditingController noteController;
  final IndonesiaTimeZone timeZone;
  final String shiftStripText;
  final String regularStripText;
  final String checkInTimeLabel;
  final String checkOutTimeLabel;
  final String totalDurationLabel;
  final VoidCallback onCheckIn;
  final VoidCallback onCheckOut;
  final AttendanceStatus attendanceStatus;

  const EmployeePresenceHeroCard({
    super.key,
    required this.isMobile,
    required this.isShift,
    required this.heroState,
    required this.noteController,
    this.timeZone = IndonesiaTimeZone.wib,
    required this.shiftStripText,
    required this.regularStripText,
    required this.checkInTimeLabel,
    required this.checkOutTimeLabel,
    required this.totalDurationLabel,
    required this.onCheckIn,
    required this.onCheckOut,
    required this.attendanceStatus,
  });

  @override
  Widget build(BuildContext context) {
    final padding = EdgeInsets.all(
      isMobile ? AppSpacing.gutterLg : AppSpacing.gutterXl,
    );
    final sectionGap = isMobile ? AppSpacing.gutterMd : AppSpacing.gutterLg;

    return AppCard(
      padding: padding,
      borderColor: AppColors.outlineVariant,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _UserInfoTimeZone(isMobile: isMobile, timeZone: timeZone),
          SizedBox(height: sectionGap),
          _buildScheduleStrip(),
          if (heroState != EmployeePresenceHeroState.blockedError &&
              heroState != EmployeePresenceHeroState.completed) ...[
            SizedBox(height: sectionGap),
            _buildNoteSection(),
          ],
          SizedBox(height: sectionGap),
          _buildHeroStateFooter(),
        ],
      ),
    );
  }

  Widget _buildScheduleStrip() {
    final label = isShift ? shiftStripText : regularStripText;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.gutterMd,
        vertical: AppSpacing.gutterSm,
      ),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(AppSpacing.radiusDefault),
        border: Border.all(color: AppColors.outlineVariant),
      ),
      child: Text(
        label,
        style: (isMobile ? AppTypography.labelSm : AppTypography.bodyMd)
            .copyWith(
              color: AppColors.onSurface,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
      ),
    );
  }

  Widget _buildNoteSection() {
    final noteField = AppTextField(
      controller: noteController,
      hintText: 'Catatan presensi (opsional, mis. tugas luar kota)',
      textInputAction: TextInputAction.done,
    );

    if (isMobile) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [noteField],
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [Expanded(flex: 7, child: noteField)],
    );
  }

  Widget _buildHeroStateFooter() {
    switch (heroState) {
      case EmployeePresenceHeroState.notCheckedIn:
        return Container(
          padding: isMobile
              ? EdgeInsets.zero
              : const EdgeInsets.only(top: AppSpacing.gutterSm),
          decoration: isMobile
              ? null
              : const BoxDecoration(
                  border: Border(
                    top: BorderSide(color: AppColors.outlineVariant),
                  ),
                ),
          child: isMobile
              ? AppPrimaryButton(
                  label: 'Check-In Sekarang',
                  isFullWidth: true,
                  onPressed: onCheckIn,
                )
              : Wrap(
                  alignment: WrapAlignment.start,
                  children: [
                    ConstrainedBox(
                      constraints: const BoxConstraints(minWidth: 220),
                      child: AppPrimaryButton(
                        label: 'Check-In Sekarang',
                        onPressed: onCheckIn,
                      ),
                    ),
                  ],
                ),
        );

      case EmployeePresenceHeroState.workingPresent:
      case EmployeePresenceHeroState.workingLate:
        final isLate = heroState == EmployeePresenceHeroState.workingLate;
        final bg = isLate
            ? AppColors.statusWarningBg
            : AppColors.statusSuccessBg;
        final border = isLate
            ? AppColors.statusWarningBorder
            : AppColors.statusSuccessBorder;
        final fg = isLate ? AppColors.statusWarning : AppColors.primary;
        final statusText = isLate ? 'LATE' : 'PRESENT';

        final statusPill = Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.gutterMd,
            vertical: AppSpacing.gutterSm,
          ),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(AppRadius.small),
            border: Border.all(color: border),
          ),
          child: isMobile
              ? Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        'Sudah Check-In · $checkInTimeLabel ${timeZone.code}',
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.labelSm.copyWith(
                          color: fg,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.gutterSm),
                    Text(
                      statusText,
                      style: AppTypography.labelSm.copyWith(color: fg),
                    ),
                  ],
                )
              : Text(
                  'Sudah Check-In · $checkInTimeLabel ${timeZone.code} · $statusText',
                  style: AppTypography.labelSm.copyWith(
                    color: fg,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
        );

        final checkOutBtn = SizedBox(
          height: 48,
          width: isMobile ? double.infinity : null,
          child: ConstrainedBox(
            constraints: BoxConstraints(minWidth: isMobile ? 0 : 220),
            child: ElevatedButton(
              onPressed: onCheckOut,
              style: ElevatedButton.styleFrom(
                elevation: 0,
                backgroundColor: AppColors.onSurface,
                foregroundColor: AppColors.surface,
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.gutterXl,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppSpacing.radiusDefault),
                ),
              ),
              child: Text(
                'Check-Out Sekarang',
                style: AppTypography.labelLg.copyWith(color: AppColors.surface),
              ),
            ),
          ),
        );

        if (isMobile) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              statusPill,
              const SizedBox(height: AppSpacing.gutterSm),
              checkOutBtn,
            ],
          );
        }

        return Container(
          padding: const EdgeInsets.only(top: AppSpacing.gutterSm),
          decoration: const BoxDecoration(
            border: Border(top: BorderSide(color: AppColors.outlineVariant)),
          ),
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: AppSpacing.gutterMd,
            runSpacing: AppSpacing.gutterMd,
            children: [
              Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: AppSpacing.gutterMd,
                runSpacing: AppSpacing.gutterSm,
                children: [statusPill],
              ),
              checkOutBtn,
            ],
          ),
        );

      case EmployeePresenceHeroState.completed:
        final doneBanner = Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.gutterMd,
            vertical: AppSpacing.gutterSm,
          ),
          decoration: BoxDecoration(
            color: AppColors.statusSuccessBg,
            borderRadius: BorderRadius.circular(AppSpacing.radiusDefault),
            border: Border.all(color: AppColors.statusSuccessBorder),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  'Presensi Hari Ini Selesai',
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.labelLg.copyWith(
                    color: AppColors.primary,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.gutterSm),
              ShiftPillBadge.attendanceStatus(attendanceStatus),
            ],
          ),
        );

        final metrics = [
          (
            isMobile ? 'Masuk' : 'Jam Masuk',
            isMobile ? checkInTimeLabel : '$checkInTimeLabel ${timeZone.code}',
          ),
          (
            isMobile ? 'Pulang' : 'Jam Pulang',
            isMobile
                ? checkOutTimeLabel
                : '$checkOutTimeLabel ${timeZone.code}',
          ),
          (isMobile ? 'Durasi' : 'Total Durasi', totalDurationLabel),
        ];

        final metricsRow = Row(
          children: [
            for (var i = 0; i < metrics.length; i++) ...[
              Expanded(
                child: Container(
                  padding: EdgeInsets.all(
                    isMobile ? AppSpacing.gutterSm : AppSpacing.gutterMd,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(
                      AppSpacing.radiusDefault,
                    ),
                    border: Border.all(color: AppColors.outlineVariant),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        metrics[i].$1,
                        style: AppTypography.labelSm.copyWith(
                          color: AppColors.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        metrics[i].$2,
                        style:
                            (isMobile
                                    ? AppTypography.labelLg
                                    : AppTypography.titleMd)
                                .copyWith(
                                  color: AppColors.onSurface,
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                      ),
                    ],
                  ),
                ),
              ),
              if (i < metrics.length - 1)
                SizedBox(
                  width: isMobile ? AppSpacing.gutterXs : AppSpacing.gutterMd,
                ),
            ],
          ],
        );

        return Container(
          padding: isMobile
              ? EdgeInsets.zero
              : const EdgeInsets.only(top: AppSpacing.gutterSm),
          decoration: isMobile
              ? null
              : const BoxDecoration(
                  border: Border(
                    top: BorderSide(color: AppColors.outlineVariant),
                  ),
                ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              doneBanner,
              SizedBox(
                height: isMobile ? AppSpacing.gutterSm : AppSpacing.gutterMd,
              ),
              metricsRow,
            ],
          ),
        );

      case EmployeePresenceHeroState.blockedError:
        final errorBox = Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.gutterMd,
            vertical: AppSpacing.gutterSm,
          ),
          decoration: BoxDecoration(
            color: AppColors.statusDangerBg,
            borderRadius: BorderRadius.circular(AppSpacing.radiusDefault),
            border: Border.all(color: AppColors.statusDangerBorder),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.only(top: 2),
                child: Icon(
                  Icons.error_outline,
                  size: 16,
                  color: AppColors.error,
                ),
              ),
              const SizedBox(width: AppSpacing.gutterSm),
              Expanded(
                child: Text(
                  'Akun Anda belum terhubung ke data karyawan. Hubungi Admin untuk melakukan presensi.',
                  style:
                      (isMobile ? AppTypography.labelSm : AppTypography.bodyMd)
                          .copyWith(color: AppColors.error),
                ),
              ),
            ],
          ),
        );

        final disabledBtn = SizedBox(
          height: 48,
          width: isMobile ? double.infinity : null,
          child: ConstrainedBox(
            constraints: BoxConstraints(minWidth: isMobile ? 0 : 220),
            child: OutlinedButton(
              onPressed: null,
              style: OutlinedButton.styleFrom(
                disabledBackgroundColor: AppColors.surfaceContainerLow,
                disabledForegroundColor: AppColors.onSurfaceVariant,
                side: const BorderSide(color: AppColors.outlineVariant),
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.gutterXl,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppSpacing.radiusDefault),
                ),
              ),
              child: Text(
                'Check-In Sekarang',
                style: AppTypography.labelLg.copyWith(
                  color: AppColors.onSurfaceVariant,
                ),
              ),
            ),
          ),
        );

        return Container(
          padding: isMobile
              ? EdgeInsets.zero
              : const EdgeInsets.only(top: AppSpacing.gutterSm),
          decoration: isMobile
              ? null
              : const BoxDecoration(
                  border: Border(
                    top: BorderSide(color: AppColors.outlineVariant),
                  ),
                ),
          child: Column(
            crossAxisAlignment: isMobile
                ? CrossAxisAlignment.stretch
                : CrossAxisAlignment.end,
            children: [
              errorBox,
              SizedBox(
                height: isMobile ? AppSpacing.gutterSm : AppSpacing.gutterMd,
              ),
              disabledBtn,
            ],
          ),
        );
    }
  }
}

class _UserInfoTimeZone extends StatefulWidget {
  final bool isMobile;
  final IndonesiaTimeZone timeZone;
  const _UserInfoTimeZone({required this.isMobile, required this.timeZone});

  @override
  State<_UserInfoTimeZone> createState() => _UserInfoTimeZoneState();
}

class _UserInfoTimeZoneState extends State<_UserInfoTimeZone> {
  Timer? _clockTimer;

  late final ValueNotifier<DateTime> _nowNotifier;

  @override
  void initState() {
    super.initState();
    _nowNotifier = ValueNotifier(DateTime.now());

    _clockTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) _nowNotifier.value = DateTime.now();
    });
  }

  @override
  void dispose() {
    _nowNotifier.dispose();
    _clockTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<DateTime>(
      valueListenable: _nowNotifier,
      builder: (context, now, child) {
        final currentDateLabel = IndonesiaTimeZoneHelper.formatDayDate(
          now,
          widget.timeZone,
        );
        final currentClockLabel = IndonesiaTimeZoneHelper.formatHmsWithZone(
          now,
          widget.timeZone,
        );
        return Container(
          padding: EdgeInsets.only(
            bottom: widget.isMobile ? AppSpacing.gutterMd : AppSpacing.gutterLg,
          ),
          decoration: const BoxDecoration(
            border: Border(bottom: BorderSide(color: AppColors.outlineVariant)),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Presensi Hari Ini',
                      style: AppTypography.labelSm.copyWith(
                        color: AppColors.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.gutterXs),
                    Text(
                      currentDateLabel,
                      style: widget.isMobile
                          ? AppTypography.titleMd
                          : AppTypography.titleMd.copyWith(
                              fontSize: 20,
                              height: 28 / 20,
                            ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.gutterSm),
              Text(
                currentClockLabel,
                style:
                    (widget.isMobile
                            ? AppTypography.titleMd.copyWith(
                                fontSize: 20,
                                height: 28 / 20,
                              )
                            : AppTypography.displayLg)
                        .copyWith(
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
              ),
            ],
          ),
        );
      },
    );
  }
}
