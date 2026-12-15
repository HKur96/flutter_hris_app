import 'package:flutter/material.dart';
import 'package:flutter_hris_app/core/theme/app_theme.dart';

class OvertimeSummaryCard extends StatelessWidget {
  final String label;
  final String value;
  final String? subLabel;
  final Color valueColor;
  final IconData? icon;

  const OvertimeSummaryCard({
    super.key,
    required this.label,
    required this.value,
    this.subLabel,
    this.valueColor = AppColors.onSurface,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusDefault),
        border: Border.all(color: AppColors.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.gutterMd),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Row(
                children: [
                  Icon(icon, size: 18, color: valueColor),
                  const SizedBox(width: AppSpacing.gutterSm),
                  Expanded(
                    child: Text(
                      label,
                      style: AppTypography.labelSm.copyWith(
                        color: AppColors.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.gutterSm),
            ] else ...[
              Text(
                label,
                style: AppTypography.labelSm.copyWith(
                  color: AppColors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: AppSpacing.gutterXs),
            ],
            Text(
              value,
              style: AppTypography.headlineLg.copyWith(
                color: valueColor,
                fontWeight: FontWeight.w700,
              ),
            ),
            if (subLabel != null) ...[
              const SizedBox(height: AppSpacing.gutterXs),
              Text(
                subLabel!,
                style: AppTypography.labelSm.copyWith(
                  color: AppColors.onSurfaceVariant,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class OvertimeSummaryCards extends StatelessWidget {
  final int totalRequests;
  final int pendingCount;
  final int approvedCount;
  final String estimatedPay;

  const OvertimeSummaryCards({
    super.key,
    required this.totalRequests,
    required this.pendingCount,
    required this.approvedCount,
    required this.estimatedPay,
  });

  @override
  Widget build(BuildContext context) {
    return ResponsiveLayout(
      mobile: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: OvertimeSummaryCard(
                  label: 'Total Pengajuan',
                  value: totalRequests.toString(),
                  subLabel: 'Periode ini',
                  icon: Icons.task_alt_outlined,
                ),
              ),
              const SizedBox(width: AppSpacing.gutterSm),
              Expanded(
                child: OvertimeSummaryCard(
                  label: 'Menunggu Persetujuan',
                  value: pendingCount.toString(),
                  subLabel: 'Perlu ditinjau',
                  valueColor: AppColors.statusWarning,
                  icon: Icons.pending_outlined,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.gutterSm),
          Row(
            children: [
              Expanded(
                child: OvertimeSummaryCard(
                  label: 'Disetujui',
                  value: approvedCount.toString(),
                  subLabel: 'Pengajuan disetujui',
                  valueColor: AppColors.statusSuccess,
                  icon: Icons.check_circle_outline,
                ),
              ),
              const SizedBox(width: AppSpacing.gutterSm),
              Expanded(
                child: OvertimeSummaryCard(
                  label: 'Estimasi Upah Lembur',
                  value: estimatedPay,
                  subLabel: 'Berdasarkan data pengajuan',
                  valueColor: AppColors.primary,
                  icon: Icons.attach_money_outlined,
                ),
              ),
            ],
          ),
        ],
      ),
      tablet: Row(
        children: [
          Expanded(
            child: OvertimeSummaryCard(
              label: 'Total Pengajuan',
              value: totalRequests.toString(),
              subLabel: 'Periode ini',
              icon: Icons.task_alt_outlined,
            ),
          ),
          const SizedBox(width: AppSpacing.gutterLg),
          Expanded(
            child: OvertimeSummaryCard(
              label: 'Menunggu Persetujuan',
              value: pendingCount.toString(),
              subLabel: 'Perlu ditinjau',
              valueColor: AppColors.statusWarning,
              icon: Icons.pending_outlined,
            ),
          ),
          const SizedBox(width: AppSpacing.gutterLg),
          Expanded(
            child: OvertimeSummaryCard(
              label: 'Disetujui',
              value: approvedCount.toString(),
              subLabel: 'Pengajuan disetujui',
              valueColor: AppColors.statusSuccess,
              icon: Icons.check_circle_outline,
            ),
          ),
          const SizedBox(width: AppSpacing.gutterLg),
          Expanded(
            child: OvertimeSummaryCard(
              label: 'Estimasi Upah Lembur',
              value: estimatedPay,
              subLabel: 'Berdasarkan data pengajuan',
              valueColor: AppColors.primary,
              icon: Icons.attach_money_outlined,
            ),
          ),
        ],
      ),
    );
  }
}

class ResponsiveLayout extends StatelessWidget {
  final Widget mobile;
  final Widget tablet;

  const ResponsiveLayout({
    super.key,
    required this.mobile,
    required this.tablet,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraint) {
        if (constraint.maxWidth >= 600) {
          return tablet;
        }
        return mobile;
      },
    );
  }
}
