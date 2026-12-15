import 'package:flutter/material.dart';
import 'package:flutter_hris_app/core/theme/app_theme.dart';
import 'package:flutter_hris_app/modules/overtime/domain/entity/overtime_enums.dart';
import 'package:flutter_hris_app/modules/overtime/domain/entity/overtime_request.dart';
import 'overtime_status_pill.dart';

/// Dialog detail pengajuan lembur dengan tombol Setujui / Tolak / Batalkan.
Future<bool?> showOvertimeDetailDialog({
  required BuildContext context,
  required OvertimeRequest request,
  required bool canManage,
}) async {
  return showDialog<bool>(
    context: context,
    barrierDismissible: true,
    builder: (dialogContext) {
      return Dialog(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildDetailHeader(dialogContext, request),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(AppSpacing.gutterXl),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _buildEmployeeInfo(request),
                      const SizedBox(height: AppSpacing.gutterLg),
                      _buildOvertimeInfo(request),
                      const SizedBox(height: AppSpacing.gutterLg),
                      _buildSubmissionInfo(request),
                    ],
                  ),
                ),
              ),
              _buildDetailFooter(dialogContext, request, canManage),
            ],
          ),
        ),
      );
    },
  );
}

Widget _buildDetailHeader(BuildContext context, OvertimeRequest request) {
  return Container(
    padding: const EdgeInsets.all(AppSpacing.gutterXl),
    decoration: BoxDecoration(
      color: AppColors.surface,
      border: Border(
        bottom: BorderSide(color: AppColors.outlineVariant),
      ),
    ),
    child: Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    'Detail Pengajuan Lembur',
                    style: AppTypography.titleMd,
                  ),
                  const SizedBox(width: AppSpacing.gutterSm),
                  OvertimeStatusPill.fromStatus(request.status),
                ],
              ),
              const SizedBox(height: AppSpacing.gutterXs),
              Text(
                'ID: OT-${request.id}',
                style: AppTypography.monoSm.copyWith(
                  color: AppColors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        IconButton(
          icon: const Icon(
            Icons.close,
            size: 20,
            color: AppColors.onSurfaceVariant,
          ),
          onPressed: () => Navigator.pop(context),
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(
            minWidth: 36,
            minHeight: 36,
          ),
        ),
      ],
    ),
  );
}

Widget _buildEmployeeInfo(OvertimeRequest request) {
  return Container(
    padding: const EdgeInsets.all(AppSpacing.gutterMd),
    decoration: BoxDecoration(
      color: AppColors.surfaceContainerLow,
      borderRadius: BorderRadius.circular(AppSpacing.radiusDefault),
      border: Border.all(color: AppColors.outlineVariant),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Informasi Karyawan',
          style: AppTypography.labelSm.copyWith(
            color: AppColors.onSurfaceVariant,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: AppSpacing.gutterSm),
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Nama Karyawan',
                    style: AppTypography.labelSm.copyWith(
                      color: AppColors.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.gutterXs),
                  Text(
                    request.employeeName.isNotEmpty
                        ? request.employeeName
                        : request.employeeId,
                    style: AppTypography.labelLg.copyWith(
                      color: AppColors.onSurface,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'NIK',
                    style: AppTypography.labelSm.copyWith(
                      color: AppColors.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.gutterXs),
                  Text(
                    request.employeeNik,
                    style: AppTypography.monoSm.copyWith(
                      color: AppColors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    ),
  );
}

Widget _buildOvertimeInfo(OvertimeRequest request) {
  return Container(
    padding: const EdgeInsets.all(AppSpacing.gutterMd),
    decoration: BoxDecoration(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(AppSpacing.radiusDefault),
      border: Border.all(color: AppColors.outlineVariant),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Detail Lembur',
          style: AppTypography.labelSm.copyWith(
            color: AppColors.onSurfaceVariant,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: AppSpacing.gutterSm),
        _buildInfoRow(
          'Tanggal Lembur',
          _formatDate(request.overtimeDate),
        ),
        _buildInfoRow(
          'Jam Mulai',
          _formatTime(request.startTime),
        ),
        _buildInfoRow(
          'Jam Selesai',
          _formatTime(request.endTime),
        ),
        _buildInfoRow(
          'Durasi',
          request.durationLabel,
        ),
        const Divider(
          height: 1,
          color: AppColors.outlineVariant,
        ),
        _buildInfoRow(
          'Estimasi Upah Lembur',
          'Rp ${_formatCurrency(request.estimatedOvertimePay ?? 0)}',
          valueColor: AppColors.primary,
          valueWeight: FontWeight.w700,
        ),
        const SizedBox(height: AppSpacing.gutterSm),
        _buildInfoRow(
          'Alasan Lembur',
          request.reason,
          isMultiline: true,
        ),
      ],
    ),
  );
}

Widget _buildSubmissionInfo(OvertimeRequest request) {
  return Container(
    padding: const EdgeInsets.all(AppSpacing.gutterMd),
    decoration: BoxDecoration(
      color: AppColors.surfaceContainerLow,
      borderRadius: BorderRadius.circular(AppSpacing.radiusDefault),
      border: Border.all(color: AppColors.outlineVariant),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Riwayat Pengajuan',
          style: AppTypography.labelSm.copyWith(
            color: AppColors.onSurfaceVariant,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: AppSpacing.gutterSm),
        _buildInfoRow('Diajukan Pada', _formatDateTime(request.createdAt)),
        _buildInfoRow('Diperbarui Pada', _formatDateTime(request.updatedAt)),
        if (request.status != OvertimeStatus.pending &&
            request.approvedBy != null) ...[
          const SizedBox(height: AppSpacing.gutterSm),
          _buildInfoRow('Disetujui Oleh', request.approvedBy ?? '-'),
          _buildInfoRow(
            'Waktu Keputusan',
            _formatDateTime(request.approvedAt),
          ),
        ],
      ],
    ),
  );
}

Widget _buildInfoRow(
  String label,
  String value, {
  Color? valueColor,
  FontWeight? valueWeight,
  bool isMultiline = false,
}) {
  return Padding(
    padding: const EdgeInsets.only(bottom: AppSpacing.gutterSm),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTypography.labelSm.copyWith(
            color: AppColors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: AppSpacing.gutterXs),
        Text(
          value,
          style: AppTypography.bodyMd.copyWith(
            color: valueColor ?? AppColors.onSurface,
            fontWeight: valueWeight ?? FontWeight.w400,
          ),
        ),
      ],
    ),
  );
}

Widget _buildDetailFooter(
  BuildContext context,
  OvertimeRequest request,
  bool canManage,
) {
  if (!canManage) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.gutterXl),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border(
          top: BorderSide(color: AppColors.outlineVariant),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton(
              onPressed: () => Navigator.pop(context),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(0, 40),
                backgroundColor: AppColors.surface,
                side: const BorderSide(color: AppColors.outlineVariant),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(
                    AppSpacing.radiusDefault,
                  ),
                ),
              ),
              child: Text(
                'Tutup',
                style: AppTypography.labelLg.copyWith(
                  color: AppColors.onSurface,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  final isPending = request.status == OvertimeStatus.pending;
  final isApproved = request.status == OvertimeStatus.approved;

  return Container(
    padding: const EdgeInsets.all(AppSpacing.gutterXl),
    decoration: BoxDecoration(
      color: AppColors.surface,
      border: Border(
        top: BorderSide(color: AppColors.outlineVariant),
      ),
    ),
    child: isPending
        ? Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Navigator.pop(context, false),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(0, 40),
                    backgroundColor: AppColors.surface,
                    side: const BorderSide(color: AppColors.outlineVariant),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(
                        AppSpacing.radiusDefault,
                      ),
                    ),
                  ),
                  child: Text(
                    'Batalkan',
                    style: AppTypography.labelLg.copyWith(
                      color: AppColors.onSurfaceVariant,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.gutterSm),
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Navigator.pop(context, false),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(0, 40),
                    backgroundColor: AppColors.surface,
                    side: const BorderSide(color: AppColors.statusDangerBorder),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(
                        AppSpacing.radiusDefault,
                      ),
                    ),
                  ),
                  child: Text(
                    'Tolak',
                    style: AppTypography.labelLg.copyWith(
                      color: AppColors.statusDanger,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.gutterSm),
              Expanded(
                child: FilledButton(
                  onPressed: () => Navigator.pop(context, true),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(0, 40),
                    backgroundColor: AppColors.primary,
                    foregroundColor: AppColors.onPrimary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(
                        AppSpacing.radiusDefault,
                      ),
                    ),
                  ),
                  child: Text(
                    'Setujui',
                    style: AppTypography.labelLg.copyWith(
                      color: AppColors.onPrimary,
                    ),
                  ),
                ),
              ),
            ],
          )
        : isApproved
            ? Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context, false),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(0, 40),
                        backgroundColor: AppColors.surface,
                        side: const BorderSide(color: AppColors.outlineVariant),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(
                            AppSpacing.radiusDefault,
                          ),
                        ),
                      ),
                      child: Text(
                        'Tutup',
                        style: AppTypography.labelLg.copyWith(
                          color: AppColors.onSurface,
                        ),
                      ),
                    ),
                  ),
                ],
              )
            : Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context, false),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(0, 40),
                        backgroundColor: AppColors.surface,
                        side: const BorderSide(color: AppColors.outlineVariant),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(
                            AppSpacing.radiusDefault,
                          ),
                        ),
                      ),
                      child: Text(
                        'Tutup',
                        style: AppTypography.labelLg.copyWith(
                          color: AppColors.onSurface,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
  );
}

String _formatDate(DateTime date) {
  final day = date.day.toString().padLeft(2, '0');
  final month = date.month.toString().padLeft(2, '0');
  final year = date.year;
  return '$day $month $year';
}

String _formatTime(DateTime time) {
  final hour = time.hour.toString().padLeft(2, '0');
  final minute = time.minute.toString().padLeft(2, '0');
  return '$hour:$minute WIB';
}

String _formatDateTime(DateTime? dateTime) {
  if (dateTime == null) return '-';
  final day = dateTime.day.toString().padLeft(2, '0');
  final month = dateTime.month.toString().padLeft(2, '0');
  final year = dateTime.year;
  final hour = dateTime.hour.toString().padLeft(2, '0');
  final minute = dateTime.minute.toString().padLeft(2, '0');
  return '$day $month $year, $hour:$minute WIB';
}

String _formatCurrency(double value) {
  final intValue = value.round();
  final intPart = intValue.toString();
  final result = StringBuffer();
  for (int i = 0; i < intPart.length; i++) {
    if (i > 0 && (intPart.length - i) % 3 == 0) {
      result.write('.');
    }
    result.write(intPart[i]);
  }
  return result.toString();
}
