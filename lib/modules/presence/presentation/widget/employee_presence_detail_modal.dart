import 'package:flutter/material.dart';
import 'package:flutter_hris_app/core/components/app_secondary_button.dart';
import 'package:flutter_hris_app/core/theme/app_theme.dart';
import 'package:flutter_hris_app/core/utils/indonesia_time_helper.dart';
import 'package:flutter_hris_app/modules/presence/domain/entity/presence_history.dart';
import 'package:flutter_hris_app/modules/shift/presentation/widget/shift_shared_widgets.dart';

/// Menampilkan rincian 7 baris presensi karyawan secara responsif:
/// - Mobile (`width < 768`): Bottom Sheet (`detail_presensi_karyawan_sheet_mobile`)
/// - Tablet/Web (`width >= 768`): Modal Dialog terpusat (`detail_presensi_karyawan_modal_web`)
Future<void> showEmployeePresenceDetail(
  BuildContext context, {
  required PresenceHistory record,
  IndonesiaTimeZone? timeZone,
}) {
  final isMobile = MediaQuery.sizeOf(context).width < 768;
  final effectiveZone =
      timeZone ??
      record.recordedTimeZone ??
      IndonesiaTimeZoneHelper.detectDeviceTimeZone();

  if (isMobile) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppSpacing.radiusLg),
        ),
      ),
      clipBehavior: Clip.antiAlias,
      builder: (_) => _PresenceDetailContent(
        record: record,
        timeZone: effectiveZone,
        isMobile: true,
      ),
    );
  }

  return showDialog<void>(
    context: context,
    builder: (_) => Dialog(
      backgroundColor: AppColors.surface,
      insetPadding: const EdgeInsets.all(AppSpacing.gutterLg),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        side: const BorderSide(color: AppColors.outlineVariant),
      ),
      clipBehavior: Clip.antiAlias,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: _PresenceDetailContent(
          record: record,
          timeZone: effectiveZone,
          isMobile: false,
        ),
      ),
    ),
  );
}

class _PresenceDetailContent extends StatelessWidget {
  final PresenceHistory record;
  final IndonesiaTimeZone timeZone;
  final bool isMobile;

  const _PresenceDetailContent({
    required this.record,
    required this.timeZone,
    required this.isMobile,
  });

  @override
  Widget build(BuildContext context) {
    final horizontalPad = isMobile ? AppSpacing.gutterLg : AppSpacing.gutterXl;
    final rowVerticalPad = isMobile ? AppSpacing.gutterSm : AppSpacing.gutterMd;
    final labelStyle = isMobile
        ? AppTypography.labelSm.copyWith(color: AppColors.onSurfaceVariant)
        : AppTypography.bodyMd.copyWith(color: AppColors.onSurfaceVariant);

    final clockIn = record.clockInInZone(timeZone);
    final clockOut = record.clockOutInZone(timeZone);

    final rows = <(String, String, bool)>[
      ('Jadwal Kerja', record.scheduleLabel, false),
      (
        'Waktu Check-In',
        clockIn != null ? '$clockIn ${timeZone.code}' : '—',
        false,
      ),
      (
        'Lokasi GPS Check-In',
        record.checkInGps != null && record.checkInGps!.isNotEmpty
            ? record.checkInGps!
            : '—',
        true,
      ),
      (
        'Waktu Check-Out',
        clockOut != null
            ? '$clockOut ${timeZone.code}'
            : (record.isPendingCheckOut ? 'Belum Check-Out' : '—'),
        false,
      ),
      (
        'Lokasi GPS Check-Out',
        record.checkOutGps != null && record.checkOutGps!.isNotEmpty
            ? record.checkOutGps!
            : '—',
        true,
      ),
      (
        'Total Durasi Kerja',
        record.durationLabel != null && record.durationLabel!.isNotEmpty
            ? record.durationLabel!
            : '—',
        false,
      ),
      (
        'Catatan',
        record.note != null && record.note!.isNotEmpty ? record.note! : '—',
        false,
      ),
    ];

    final closeButton = IconButton(
      onPressed: () => Navigator.of(context).pop(),
      tooltip: isMobile ? 'Tutup' : 'Tutup modal',
      style: IconButton.styleFrom(
        minimumSize: Size(isMobile ? 40 : 36, isMobile ? 40 : 36),
        backgroundColor: AppColors.surface,
        side: const BorderSide(color: AppColors.outlineVariant),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusDefault),
        ),
      ),
      icon: const Icon(Icons.close, size: 18, color: AppColors.onSurface),
    );

    final noticeText = Text(
      'Data jam masuk dan pulang bersifat final. Hubungi Admin atau Manager jika memerlukan koreksi presensi.',
      style: AppTypography.labelSm.copyWith(color: AppColors.onSurfaceVariant),
    );

    return SafeArea(
      top: false,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (isMobile)
            Padding(
              padding: const EdgeInsets.only(
                top: AppSpacing.gutterSm,
                bottom: AppSpacing.gutterXs,
              ),
              child: Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.outlineVariant,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
            ),
          Container(
            padding: EdgeInsets.symmetric(
              horizontal: horizontalPad,
              vertical: isMobile ? AppSpacing.gutterMd : AppSpacing.gutterLg,
            ),
            decoration: const BoxDecoration(
              border: Border(
                bottom: BorderSide(color: AppColors.outlineVariant),
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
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
                          Text(
                            'Detail Presensi',
                            style: AppTypography.titleMd.copyWith(
                              fontSize: 20,
                              height: 28 / 20,
                            ),
                          ),
                          ShiftPillBadge.attendanceStatus(record.status),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.gutterXs),
                      Text(
                        IndonesiaTimeZoneHelper.formatDayDate(
                          record.date,
                          timeZone,
                        ),
                        style: AppTypography.bodyMd.copyWith(
                          color: AppColors.onSurfaceVariant,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.gutterSm),
                closeButton,
              ],
            ),
          ),
          Flexible(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(
                horizontal: horizontalPad,
                vertical: isMobile ? AppSpacing.gutterMd : AppSpacing.gutterLg,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var i = 0; i < rows.length; i++) ...[
                    Padding(
                      padding: EdgeInsets.only(
                        top: i == 0 ? 0 : rowVerticalPad,
                        bottom: i == rows.length - 1 ? 0 : rowVerticalPad,
                      ),
                      child: Row(
                        crossAxisAlignment: rows[i].$1 == 'Catatan'
                            ? CrossAxisAlignment.start
                            : CrossAxisAlignment.center,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(rows[i].$1, style: labelStyle),
                          const SizedBox(width: AppSpacing.gutterMd),
                          Expanded(
                            child: Text(
                              rows[i].$2,
                              textAlign: TextAlign.right,
                              style:
                                  (rows[i].$3
                                          ? AppTypography.monoSm
                                          : (rows[i].$1 == 'Catatan'
                                                ? AppTypography.bodyMd
                                                : AppTypography.labelLg))
                                      .copyWith(
                                        color: AppColors.onSurface,
                                        fontFeatures: const [
                                          FontFeature.tabularFigures(),
                                        ],
                                      ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (i < rows.length - 1)
                      const Divider(height: 1, color: AppColors.outlineVariant),
                  ],
                ],
              ),
            ),
          ),
          Container(
            padding: EdgeInsets.symmetric(
              horizontal: horizontalPad,
              vertical: isMobile ? AppSpacing.gutterMd : AppSpacing.gutterLg,
            ),
            decoration: const BoxDecoration(
              color: AppColors.surfaceContainerLow,
              border: Border(top: BorderSide(color: AppColors.outlineVariant)),
            ),
            child: isMobile
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      noticeText,
                      const SizedBox(height: AppSpacing.gutterMd),
                      AppSecondaryButton(
                        label: 'Tutup',
                        isFullWidth: true,
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                    ],
                  )
                : Row(
                    children: [
                      Expanded(child: noticeText),
                      const SizedBox(width: AppSpacing.gutterMd),
                      AppSecondaryButton(
                        label: 'Tutup',
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}
