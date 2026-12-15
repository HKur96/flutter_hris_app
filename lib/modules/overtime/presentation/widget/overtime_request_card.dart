import 'package:flutter/material.dart';
import 'package:flutter_hris_app/core/theme/app_theme.dart';
import 'package:flutter_hris_app/modules/overtime/domain/entity/overtime_enums.dart';
import 'package:flutter_hris_app/modules/overtime/domain/entity/overtime_request.dart';
import 'overtime_status_pill.dart';

class OvertimeRequestCard extends StatelessWidget {
  final OvertimeRequest request;
  final bool showActions;
  final VoidCallback? onDetail;
  final VoidCallback? onApprove;
  final VoidCallback? onReject;
  final VoidCallback? onCancel;

  const OvertimeRequestCard({
    super.key,
    required this.request,
    this.showActions = false,
    this.onDetail,
    this.onApprove,
    this.onReject,
    this.onCancel,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusDefault),
        border: Border.all(color: AppColors.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.all(AppSpacing.gutterLg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            request.employeeName.isNotEmpty
                                ? request.employeeName
                                : request.employeeId,
                            style: AppTypography.titleMd,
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
                    OvertimeStatusPill.fromStatus(request.status),
                  ],
                ),
                const SizedBox(height: AppSpacing.gutterSm),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${_formatDate(request.overtimeDate)} · ${_formatTime(request.startTime)}–${_formatTime(request.endTime)}',
                        style: AppTypography.bodyMd,
                      ),
                    ),
                    Text(
                      request.durationLabel,
                      style: AppTypography.labelLg.copyWith(
                        color: AppColors.onSurface,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.gutterSm),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Estimasi Upah Lembur',
                        style: AppTypography.labelSm.copyWith(
                          color: AppColors.onSurfaceVariant,
                        ),
                      ),
                    ),
                    Text(
                      'Rp ${_formatCurrency(request.estimatedOvertimePay ?? 0)}',
                      style: AppTypography.labelLg.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.gutterSm),
                Text(
                  request.reason,
                  style: AppTypography.bodyMd.copyWith(
                    color: AppColors.onSurfaceVariant,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          if (showActions &&
              (onDetail != null || onApprove != null || onReject != null ||
                  onCancel != null)) ...[
            Container(
              decoration: BoxDecoration(
                border: Border(
                  top: BorderSide(color: AppColors.outlineVariant),
                ),
              ),
              child: _buildActionsRow(),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildActionsRow() {
    final buttons = <Widget>[];

    if (onDetail != null) {
      buttons.add(
        Expanded(
          child: _buildActionButton(
            label: 'Detail',
            tone: OvertimeActionTone.neutral,
            onTap: onDetail!,
          ),
        ),
      );
    }

    if (request.status == OvertimeStatus.pending) {
      if (onReject != null) {
        buttons.add(
          Expanded(
            child: _buildActionButton(
              label: 'Tolak',
              tone: OvertimeActionTone.error,
              onTap: onReject!,
            ),
          ),
        );
      }
      if (onApprove != null) {
        buttons.add(
          Expanded(
            child: _buildActionButton(
              label: 'Setujui',
              tone: OvertimeActionTone.primary,
              onTap: onApprove!,
            ),
          ),
        );
      }
    } else if (request.status == OvertimeStatus.approved && onCancel != null) {
      buttons.add(
        Expanded(
          child: _buildActionButton(
            label: 'Batalkan',
            tone: OvertimeActionTone.error,
            onTap: onCancel!,
          ),
        ),
      );
    }

    if (buttons.isEmpty) return const SizedBox.shrink();

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: buttons.length,
        childAspectRatio: 4,
        crossAxisSpacing: AppSpacing.gutterXs,
        mainAxisSpacing: AppSpacing.gutterXs,
      ),
      itemCount: buttons.length,
      itemBuilder: (_, index) => buttons[index],
    );
  }

  Widget _buildActionButton({
    required String label,
    required OvertimeActionTone tone,
    required VoidCallback onTap,
  }) {
    final (bg, fg, border) = switch (tone) {
      OvertimeActionTone.primary => (
        AppColors.primary,
        AppColors.onPrimary,
        AppColors.primary,
      ),
      OvertimeActionTone.error => (
        AppColors.surface,
        AppColors.statusDanger,
        AppColors.statusDangerBorder,
      ),
      OvertimeActionTone.neutral => (
        AppColors.surface,
        AppColors.onSurface,
        AppColors.outlineVariant,
      ),
    };

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppSpacing.radiusDefault),
      child: Container(
        height: 44,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(AppSpacing.radiusDefault),
          border: Border.all(color: border),
        ),
        child: Text(
          label,
          style: AppTypography.labelLg.copyWith(
            color: fg,
            fontWeight: FontWeight.w600,
          ),
        ),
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
    return '$hour:$minute';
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
}

enum OvertimeActionTone { primary, error, neutral }

class OvertimeRequestTableRow extends StatelessWidget {
  final OvertimeRequest request;
  final VoidCallback? onDetail;
  final VoidCallback? onApprove;
  final VoidCallback? onReject;
  final VoidCallback? onCancel;

  const OvertimeRequestTableRow({
    super.key,
    required this.request,
    this.onDetail,
    this.onApprove,
    this.onReject,
    this.onCancel,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: AppColors.outlineVariant),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.gutterLg,
                vertical: AppSpacing.gutterMd,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        request.employeeName.isNotEmpty
                            ? request.employeeName
                            : request.employeeId,
                        style: AppTypography.labelLg,
                      ),
                      const SizedBox(width: AppSpacing.gutterSm),
                      Text(
                        request.employeeNik,
                        style: AppTypography.monoSm.copyWith(
                          color: AppColors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.gutterMd,
                vertical: AppSpacing.gutterMd,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _formatDate(request.overtimeDate),
                    style: AppTypography.bodyMd,
                  ),
                  const SizedBox(height: AppSpacing.gutterXs),
                  Text(
                    '${_formatTime(request.startTime)}–${_formatTime(request.endTime)}',
                    style: AppTypography.bodyMd,
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            flex: 1,
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.gutterMd,
                vertical: AppSpacing.gutterMd,
              ),
              child: Text(
                request.durationLabel,
                style: AppTypography.labelLg.copyWith(
                  color: AppColors.onSurface,
                ),
              ),
            ),
          ),
          Expanded(
            flex: 1,
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.gutterMd,
                vertical: AppSpacing.gutterMd,
              ),
              child: Text(
                'Rp ${_formatCurrency(request.estimatedOvertimePay ?? 0)}',
                style: AppTypography.labelLg.copyWith(
                  color: AppColors.onSurface,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.gutterMd,
                vertical: AppSpacing.gutterMd,
              ),
              child: Text(
                request.reason,
                style: AppTypography.bodyMd.copyWith(
                  color: AppColors.onSurfaceVariant,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
          Expanded(
            flex: 1,
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.gutterMd,
                vertical: AppSpacing.gutterMd,
              ),
              child: OvertimeStatusPill.fromStatus(request.status),
            ),
          ),
          Expanded(
            flex: 2,
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.gutterLg,
                vertical: AppSpacing.gutterMd,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: _buildTableActions(),
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildTableActions() {
    final buttons = <Widget>[];

    if (onDetail != null) {
      buttons.add(
        _buildTableActionButton(
          label: 'Detail',
          tone: OvertimeActionTone.neutral,
          onTap: onDetail!,
        ),
      );
    }

    if (request.status == OvertimeStatus.pending) {
      if (onReject != null) {
        buttons.add(
          const SizedBox(width: AppSpacing.gutterXs),
        );
        buttons.add(
          _buildTableActionButton(
            label: 'Tolak',
            tone: OvertimeActionTone.error,
            onTap: onReject!,
          ),
        );
      }
      if (onApprove != null) {
        buttons.add(
          const SizedBox(width: AppSpacing.gutterXs),
        );
        buttons.add(
          _buildTableActionButton(
            label: 'Setujui',
            tone: OvertimeActionTone.primary,
            onTap: onApprove!,
          ),
        );
      }
    } else if (request.status == OvertimeStatus.approved && onCancel != null) {
      buttons.add(
        const SizedBox(width: AppSpacing.gutterXs),
      );
      buttons.add(
        _buildTableActionButton(
          label: 'Batalkan',
          tone: OvertimeActionTone.error,
          onTap: onCancel!,
        ),
      );
    }

    return buttons;
  }

  Widget _buildTableActionButton({
    required String label,
    required OvertimeActionTone tone,
    required VoidCallback onTap,
  }) {
    final (bg, fg, border) = switch (tone) {
      OvertimeActionTone.primary => (
        AppColors.primary,
        AppColors.onPrimary,
        AppColors.primary,
      ),
      OvertimeActionTone.error => (
        AppColors.surface,
        AppColors.statusDanger,
        AppColors.statusDangerBorder,
      ),
      OvertimeActionTone.neutral => (
        AppColors.surface,
        AppColors.onSurface,
        AppColors.outlineVariant,
      ),
    };

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppSpacing.radiusDefault),
      child: Container(
        height: 32,
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.gutterSm),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(AppSpacing.radiusDefault),
          border: Border.all(color: border),
        ),
        child: Text(
          label,
          style: AppTypography.labelSm.copyWith(
            color: fg,
            fontWeight: FontWeight.w600,
          ),
        ),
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
    return '$hour:$minute';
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
}
