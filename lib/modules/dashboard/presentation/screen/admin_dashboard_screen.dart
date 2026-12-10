import 'package:flutter/material.dart';
import 'package:flutter_hris_app/core/config/enum.dart';
import 'package:flutter_hris_app/core/theme/app_colors.dart';
import 'package:flutter_hris_app/core/theme/app_radius.dart';
import 'package:flutter_hris_app/core/theme/app_spacing.dart';
import 'package:flutter_hris_app/core/theme/app_typography.dart';
import 'package:flutter_hris_app/modules/auth/domain/entity/user.dart';
import 'package:flutter_hris_app/modules/shell/presentation/admin_shell.dart';

class AdminDashboardScreen extends StatefulWidget {
  final User? user;
  final ValueNotifier<List<ApprovalItem>> approvalsNotifier;
  final bool twoColumnPanels;

  const AdminDashboardScreen({
    super.key,
    required this.user,
    required this.approvalsNotifier,
    this.twoColumnPanels = false,
  });

  @override
  State<AdminDashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<AdminDashboardScreen> {
  void _resolveApproval(String id) {
    widget.approvalsNotifier.value = widget.approvalsNotifier.value
        .where((item) => item.id != id)
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.gutterXl),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1200),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // 1. Context & Schedule Banner
              _buildScheduleBanner(widget.user),
              const SizedBox(height: AppSpacing.gutterXl),

              // 2. KPI Summary Row
              _buildKpiGrid(),
              const SizedBox(height: AppSpacing.gutterXl),

              // 3. Quick Actions Row
              _buildQuickActions(widget.user),
              const SizedBox(height: AppSpacing.gutterXl),

              // 4. Main Operational Panels (60% / 40% split)
              _buildOperationalPanels(
                widget.user,
                twoColumn: widget.twoColumnPanels,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildScheduleBanner(User? user) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.gutterLg,
        vertical: AppSpacing.gutterMd,
      ),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(color: AppColors.outlineVariant),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: user?.isShift == true
                ? Text(
                    'Sistem Shift Aktif · Jadwal per karyawan mengikuti penugasan shift',
                    style: AppTypography.bodyMd,
                  )
                : Text.rich(
                    TextSpan(
                      style: AppTypography.bodyMd,
                      children: const [
                        TextSpan(text: 'Jadwal Reguler: '),
                        TextSpan(
                          text: '08:30 – 17:30',
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                        TextSpan(text: ' · Istirahat 45 menit'),
                      ],
                    ),
                  ),
          ),
          const SizedBox(width: AppSpacing.gutterMd),
          TextButton(
            onPressed: () {},
            style: TextButton.styleFrom(
              padding: EdgeInsets.zero,
              minimumSize: const Size(0, 32),
              foregroundColor: AppColors.primary,
            ),
            child: Text(
              user?.isShift == true ? 'Kelola Shift' : 'Ubah',
              style: AppTypography.labelLg.copyWith(color: AppColors.primary),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildKpiGrid() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final crossAxisCount = width >= 960
            ? 4
            : width >= 540
            ? 2
            : 1;
        const spacing = AppSpacing.gutterLg;
        final cardWidth =
            (width - (spacing * (crossAxisCount - 1))) / crossAxisCount;

        return ValueListenableBuilder<List<ApprovalItem>>(
          valueListenable: widget.approvalsNotifier,
          builder: (context, approvals, _) {
            final pendingCount = approvals.length;

            final cards = [
              const _KpiCard(
                label: 'Karyawan Aktif',
                value: '28',
                sublabel: '18 Tetap · 6 Borongan · 4 Hybrid',
              ),
              const _KpiCard(
                label: 'Hadir Hari Ini',
                value: '24 / 28',
                sublabel: '2 Terlambat · 2 Belum Absen',
              ),
              _KpiCard(
                label: 'Menunggu Approval',
                value: '$pendingCount',
                valueColor: pendingCount > 0
                    ? AppColors.statusWarning
                    : AppColors.onSurface,
                sublabel: '2 Cuti · 2 Lembur · 1 Kasbon',
              ),
              const _KpiCard(
                label: 'Produksi & Payroll',
                value: '142 pcs',
                sublabel: 'Tercatat hari ini · Payroll: Draft',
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
      },
    );
  }

  Widget _buildQuickActions(User? user) {
    return Wrap(
      spacing: AppSpacing.gutterSm,
      runSpacing: AppSpacing.gutterSm,
      children: [
        _SolidButton(
          label: '+ Tambah Karyawan',
          bgColor: AppColors.primary,
          hoverColor: AppColors.primaryHover,
          height: 40,
          onPressed: () {},
        ),
        _OutlineButton(
          label: '+ Catat Hasil Borongan',
          height: 40,
          onPressed: () {},
        ),
        if (user?.isShift == true)
          _OutlineButton(label: 'Jadwal Shift', height: 40, onPressed: () {}),
        _OutlineButton(label: 'Jalankan Payroll', height: 40, onPressed: () {}),
      ],
    );
  }

  Widget _buildOperationalPanels(User? user, {required bool twoColumn}) {
    final leftPanel = _buildApprovalPanel();
    final rightPanel = _buildAttendanceProductionPanel(user);

    if (!twoColumn) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          leftPanel,
          const SizedBox(height: AppSpacing.gutterLg),
          rightPanel,
        ],
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(flex: 3, child: leftPanel),
        const SizedBox(width: AppSpacing.gutterLg),
        Expanded(flex: 2, child: rightPanel),
      ],
    );
  }

  Widget _buildApprovalPanel() {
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
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    'Perlu Persetujuan Hari Ini',
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.titleMd,
                  ),
                ),
                const SizedBox(width: AppSpacing.gutterSm),
                TextButton(
                  onPressed: () {},
                  style: TextButton.styleFrom(
                    padding: EdgeInsets.zero,
                    minimumSize: const Size(0, 28),
                    foregroundColor: AppColors.primary,
                  ),
                  child: Text(
                    'Lihat Semua',
                    style: AppTypography.labelSm.copyWith(
                      color: AppColors.primary,
                    ),
                  ),
                ),
              ],
            ),
          ),
          ValueListenableBuilder<List<ApprovalItem>>(
            valueListenable: widget.approvalsNotifier,
            builder: (context, items, _) {
              if (items.isEmpty) {
                return Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.gutterLg,
                    vertical: AppSpacing.section,
                  ),
                  child: Text(
                    'Tidak ada pengajuan menunggu persetujuan.',
                    textAlign: TextAlign.center,
                    style: AppTypography.bodyMd.copyWith(
                      color: AppColors.onSurfaceVariant,
                    ),
                  ),
                );
              }

              return ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: items.length,
                separatorBuilder: (_, _) => const Divider(
                  height: 1,
                  thickness: 1,
                  color: AppColors.outlineVariant,
                ),
                itemBuilder: (context, index) {
                  final item = items[index];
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
                              Wrap(
                                spacing: AppSpacing.gutterSm,
                                runSpacing: AppSpacing.gutterXs,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  Text(
                                    item.employeeName,
                                    style: AppTypography.labelLg,
                                  ),
                                  _StatusPill(
                                    label: item.badgeLabel,
                                    tone: item.tone,
                                  ),
                                ],
                              ),
                              const SizedBox(height: AppSpacing.gutterXs),
                              Text(item.details, style: AppTypography.labelSm),
                            ],
                          ),
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            TextButton(
                              onPressed: () => _resolveApproval(item.id),
                              style: TextButton.styleFrom(
                                minimumSize: const Size(0, 36),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: AppSpacing.gutterSm,
                                ),
                                foregroundColor: AppColors.error,
                              ),
                              child: Text(
                                'Tolak',
                                style: AppTypography.labelLg.copyWith(
                                  color: AppColors.error,
                                ),
                              ),
                            ),
                            const SizedBox(width: AppSpacing.gutterSm),
                            TextButton(
                              onPressed: () => _resolveApproval(item.id),
                              style: TextButton.styleFrom(
                                minimumSize: const Size(0, 36),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: AppSpacing.gutterSm,
                                ),
                                foregroundColor: AppColors.primary,
                              ),
                              child: Text(
                                'Setujui',
                                style: AppTypography.labelLg.copyWith(
                                  color: AppColors.primary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                },
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildAttendanceProductionPanel(User? user) {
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
            child: Text(
              'Kehadiran & Produksi Hari Ini',
              style: AppTypography.titleMd,
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.gutterLg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (user?.isShift == true) ...[
                  _AttendanceStatRow(
                    label: 'Shift Pagi (08:00–16:00)',
                    value: '14 hadir',
                    valueColor: AppColors.primary,
                  ),
                  SizedBox(height: AppSpacing.gutterSm),
                  _AttendanceStatRow(
                    label: 'Shift Siang (14:00–22:00)',
                    value: '10 hadir',
                    valueColor: AppColors.primary,
                  ),
                ] else ...[
                  Row(
                    children: const [
                      Expanded(
                        child: _AttendanceStatRow(
                          label: 'Tepat Waktu',
                          value: '22',
                          valueColor: AppColors.primary,
                        ),
                      ),
                      SizedBox(width: AppSpacing.gutterSm),
                      Expanded(
                        child: _AttendanceStatRow(
                          label: 'Terlambat',
                          value: '2',
                          valueColor: AppColors.statusWarning,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.gutterSm),
                  Row(
                    children: const [
                      Expanded(
                        child: _AttendanceStatRow(
                          label: 'Izin / Cuti',
                          value: '2',
                          valueColor: AppColors.onSurface,
                        ),
                      ),
                      SizedBox(width: AppSpacing.gutterSm),
                      Expanded(
                        child: _AttendanceStatRow(
                          label: 'Belum Check-In',
                          value: '2',
                          valueColor: AppColors.error,
                        ),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: AppSpacing.gutterLg),
                Container(
                  padding: const EdgeInsets.only(top: AppSpacing.gutterMd),
                  decoration: const BoxDecoration(
                    border: Border(
                      top: BorderSide(color: AppColors.outlineVariant),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Ringkasan Borongan Hari Ini',
                        style: AppTypography.labelSm,
                      ),
                      const SizedBox(height: AppSpacing.gutterSm),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              'Kemeja Lengan Panjang',
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.bodyMd,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.gutterSm),
                          Text(
                            '84 pcs · Rp 420.000',
                            style: AppTypography.labelSm,
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.gutterSm),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              'Celana Chino Slim',
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.bodyMd,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.gutterSm),
                          Text(
                            '58 pcs · Rp 348.000',
                            style: AppTypography.labelSm,
                          ),
                        ],
                      ),
                    ],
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

class _KpiCard extends StatelessWidget {
  final String label;
  final String value;
  final Color valueColor;
  final String sublabel;

  const _KpiCard({
    required this.label,
    required this.value,
    required this.sublabel,
    this.valueColor = AppColors.onSurface,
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
          Text(
            value,
            style: AppTypography.displayLg.copyWith(color: valueColor),
          ),
          const SizedBox(height: AppSpacing.gutterSm),
          Text(sublabel, style: AppTypography.labelSm),
        ],
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  final String label;
  final ApprovalBadgeTone tone;

  const _StatusPill({required this.label, required this.tone});

  @override
  Widget build(BuildContext context) {
    final (bg, border, fg) = switch (tone) {
      ApprovalBadgeTone.warning => (
        AppColors.statusWarningBg,
        AppColors.statusWarningBorder,
        AppColors.statusWarning,
      ),
      ApprovalBadgeTone.info => (
        AppColors.statusInfoBg,
        AppColors.statusInfoBorder,
        AppColors.statusInfo,
      ),
      ApprovalBadgeTone.neutral => (
        AppColors.surfaceSubtle,
        AppColors.outlineVariant,
        AppColors.onSurface,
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

class _AttendanceStatRow extends StatelessWidget {
  final String label;
  final String value;
  final Color valueColor;

  const _AttendanceStatRow({
    required this.label,
    required this.value,
    required this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.gutterMd),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(AppSpacing.radiusDefault),
        border: Border.all(color: AppColors.outlineVariant),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(child: Text(label, style: AppTypography.labelSm)),
          const SizedBox(width: AppSpacing.gutterSm),
          Text(value, style: AppTypography.labelLg.copyWith(color: valueColor)),
        ],
      ),
    );
  }
}

class _SolidButton extends StatelessWidget {
  final String label;
  final Color bgColor;
  final Color hoverColor;
  final VoidCallback onPressed;
  final double height;

  const _SolidButton({
    required this.label,
    required this.bgColor,
    required this.hoverColor,
    required this.onPressed,
    this.height = 44,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ButtonStyle(
          backgroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.hovered)) return hoverColor;
            return bgColor;
          }),
          foregroundColor: WidgetStateProperty.all(AppColors.onPrimary),
          elevation: WidgetStateProperty.all(0),
          padding: WidgetStateProperty.all(
            const EdgeInsets.symmetric(horizontal: AppSpacing.gutterLg),
          ),
          shape: WidgetStateProperty.all(
            RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppSpacing.radiusDefault),
            ),
          ),
        ),
        child: Text(
          label,
          style: AppTypography.labelLg.copyWith(color: AppColors.onPrimary),
        ),
      ),
    );
  }
}

class _OutlineButton extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;
  final double height;

  const _OutlineButton({
    required this.label,
    required this.onPressed,
    this.height = 44,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          backgroundColor: AppColors.surface,
          foregroundColor: AppColors.onSurface,
          side: const BorderSide(color: AppColors.outlineVariant),
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.gutterLg),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSpacing.radiusDefault),
          ),
        ),
        child: Text(label, style: AppTypography.labelLg),
      ),
    );
  }
}
