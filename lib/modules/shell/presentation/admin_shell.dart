import 'package:flutter/material.dart';
import 'package:flutter_hris_app/core/shared/responsive_builder.dart';
import 'package:flutter_hris_app/core/theme/app_theme.dart';
import 'package:flutter_hris_app/modules/auth/domain/entity/user.dart';
import 'package:flutter_hris_app/modules/auth/presentation/provider/auth_provider.dart';
import 'package:provider/provider.dart';

// =============================================================================
// SCREEN 2: BERANDA OWNER (DASHBOARD)
// =============================================================================

enum ApprovalBadgeTone { warning, info, neutral }

class ApprovalItem {
  final String id;
  final String employeeName;
  final String badgeLabel;
  final ApprovalBadgeTone tone;
  final String details;

  const ApprovalItem({
    required this.id,
    required this.employeeName,
    required this.badgeLabel,
    required this.tone,
    required this.details,
  });
}

class AdminShell extends StatefulWidget {
  const AdminShell({super.key});

  @override
  State<AdminShell> createState() => _AdminShellState();
}

class _AdminShellState extends State<AdminShell> {
  final _activeNavNotifier = ValueNotifier<String>('beranda');

  static const _primaryBottomKeys = [
    'beranda',
    'karyawan',
    'presensi',
    'approval',
  ];

  // Daftar pengajuan yang bisa di-resolve (Setujui/Tolak)
  final _approvalsNotifier = ValueNotifier<List<ApprovalItem>>(const [
    ApprovalItem(
      id: '1',
      employeeName: 'Budi Santoso',
      badgeLabel: 'Cuti Tahunan',
      tone: ApprovalBadgeTone.warning,
      details: '03–04 Des 2026 (2 hari)',
    ),
    ApprovalItem(
      id: '2',
      employeeName: 'Siti Aminah',
      badgeLabel: 'Lembur',
      tone: ApprovalBadgeTone.info,
      details: '02 Des · 2 jam 30 mnt',
    ),
    ApprovalItem(
      id: '3',
      employeeName: 'Ahmad Fauzi',
      badgeLabel: 'Kasbon',
      tone: ApprovalBadgeTone.neutral,
      details: 'Rp 500.000 · 2x cicilan',
    ),
  ]);

  @override
  void dispose() {
    _activeNavNotifier.dispose();
    _approvalsNotifier.dispose();
    super.dispose();
  }

  void _resolveApproval(String id) {
    _approvalsNotifier.value = _approvalsNotifier.value
        .where((item) => item.id != id)
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    return Selector<AuthProvider, User?>(
      selector: (_, p) => p.user,
      builder: (context, user, _) {
        return ResponsiveBuilder(
          mobile: _buildShellLayout(
            user,
            showSidebar: false,
            showTopMetadata: false,
            twoColumnPanels: false,
          ),
          tablet: _buildShellLayout(
            user,
            showSidebar: false,
            showTopMetadata: true,
            twoColumnPanels: false,
          ),
          desktop: _buildShellLayout(
            user,
            showSidebar: true,
            showTopMetadata: true,
            twoColumnPanels: true,
          ),
        );
      },
    );
  }

  Widget _buildShellLayout(
    User? user, {
    required bool showSidebar,
    required bool showTopMetadata,
    required bool twoColumnPanels,
  }) {
    return Scaffold(
      backgroundColor: AppColors.surfaceContainerLow,
      bottomNavigationBar: showSidebar ? null : _buildBottomNavBar(user),
      body: Column(
        children: [
          // Top App Bar (56px)
          _buildTopAppBar(
            user,
            showSidebar: showSidebar,
            showTopMetadata: showTopMetadata,
          ),

          // Body Shell: Left Fixed Sidebar (220px) + Main Content
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (showSidebar)
                  Container(
                    width: 220,
                    decoration: const BoxDecoration(
                      color: AppColors.surface,
                      border: Border(
                        right: BorderSide(color: AppColors.outlineVariant),
                      ),
                    ),
                    child: _buildSidebarContent(user),
                  ),

                // Main Workspace
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(AppSpacing.gutterXl),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 1200),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            // 1. Context & Schedule Banner
                            _buildScheduleBanner(user),
                            const SizedBox(height: AppSpacing.gutterXl),

                            // 2. KPI Summary Row
                            _buildKpiGrid(),
                            const SizedBox(height: AppSpacing.gutterXl),

                            // 3. Quick Actions Row
                            _buildQuickActions(user),
                            const SizedBox(height: AppSpacing.gutterXl),

                            // 4. Main Operational Panels (60% / 40% split)
                            _buildOperationalPanels(
                              user,
                              twoColumn: twoColumnPanels,
                            ),
                          ],
                        ),
                      ),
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

  Widget _buildTopAppBar(
    User? user, {
    required bool showSidebar,
    required bool showTopMetadata,
  }) {
    return Container(
      height: 56,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.gutterXl),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(bottom: BorderSide(color: AppColors.outlineVariant)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Row(
              children: [
                CustomPaint(
                  size: const Size(20, 20),
                  painter: _SixboxLogoPainter(accentColor: AppColors.primary),
                ),
                const SizedBox(width: AppSpacing.gutterSm),
                Flexible(
                  child: Text(
                    user?.storeName ?? '-',
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.titleMd,
                  ),
                ),
                if (showTopMetadata) ...[
                  const SizedBox(width: AppSpacing.gutterMd),
                  Text(
                    '|',
                    style: AppTypography.bodyMd.copyWith(
                      color: AppColors.outlineVariant,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.gutterMd),
                  Text('Konveksi & Garment', style: AppTypography.labelSm),
                ],
              ],
            ),
          ),
          if (!showSidebar) ...[
            const SizedBox(width: AppSpacing.gutterSm),
            IconButton(
              icon: const Icon(
                Icons.logout,
                size: 20,
                color: AppColors.onSurfaceVariant,
              ),
              tooltip: 'Keluar',
              onPressed: _handleLogout,
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(
                minWidth: 36,
                minHeight: 36,
              ),
            ),
          ],
        ],
      ),
    );
  }

  List<(String, IconData, String, int?)> _navItems(
    User? user,
    int pendingApprovals,
  ) {
    return [
      ('beranda', Icons.home_outlined, 'Beranda', null),
      ('karyawan', Icons.group_outlined, 'Karyawan', null),
      if (user?.isShift == true)
        ('shift', Icons.calendar_month_outlined, 'Shift', null),
      ('presensi', Icons.schedule_outlined, 'Presensi', null),
      ('borongan', Icons.inventory_2_outlined, 'Borongan', null),
      ('approval', Icons.task_alt_outlined, 'Approval', pendingApprovals),
      ('payroll', Icons.payments_outlined, 'Payroll', null),
      ('pengaturan', Icons.settings_outlined, 'Pengaturan Toko', null),
    ];
  }

  Widget _buildBottomNavBar(User? user) {
    return ListenableBuilder(
      listenable: Listenable.merge([_activeNavNotifier, _approvalsNotifier]),
      builder: (context, _) {
        final activeKey = _activeNavNotifier.value;
        final primaryIndex = _primaryBottomKeys.indexOf(activeKey);
        final currentIndex = primaryIndex >= 0 ? primaryIndex : 4;
        final pendingCount = _approvalsNotifier.value.length;

        return Container(
          decoration: const BoxDecoration(
            border: Border(top: BorderSide(color: AppColors.outlineVariant)),
          ),
          child: BottomNavigationBar(
            currentIndex: currentIndex,
            type: BottomNavigationBarType.fixed,
            backgroundColor: AppColors.surface,
            selectedItemColor: AppColors.primary,
            unselectedItemColor: AppColors.onSurfaceVariant,
            selectedLabelStyle: AppTypography.labelSm,
            unselectedLabelStyle: AppTypography.labelSm,
            elevation: 0,
            onTap: (index) {
              if (index < _primaryBottomKeys.length) {
                _activeNavNotifier.value = _primaryBottomKeys[index];
              } else {
                _showMoreNavSheet(user);
              }
            },
            items: [
              const BottomNavigationBarItem(
                icon: Icon(Icons.home_outlined),
                activeIcon: Icon(Icons.home),
                label: 'Beranda',
              ),
              const BottomNavigationBarItem(
                icon: Icon(Icons.group_outlined),
                activeIcon: Icon(Icons.group),
                label: 'Karyawan',
              ),
              const BottomNavigationBarItem(
                icon: Icon(Icons.schedule_outlined),
                activeIcon: Icon(Icons.schedule),
                label: 'Presensi',
              ),
              BottomNavigationBarItem(
                icon: Badge.count(
                  count: pendingCount,
                  isLabelVisible: pendingCount > 0,
                  child: const Icon(Icons.task_alt_outlined),
                ),
                activeIcon: Badge.count(
                  count: pendingCount,
                  isLabelVisible: pendingCount > 0,
                  child: const Icon(Icons.task_alt),
                ),
                label: 'Approval',
              ),
              const BottomNavigationBarItem(
                icon: Icon(Icons.more_horiz_outlined),
                activeIcon: Icon(Icons.more_horiz),
                label: 'Lainnya',
              ),
            ],
          ),
        );
      },
    );
  }

  void _showMoreNavSheet(User? user) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: AppRadius.roundedTopLarge,
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.gutterLg),
            child: ListenableBuilder(
              listenable: Listenable.merge([
                _activeNavNotifier,
                _approvalsNotifier,
              ]),
              builder: (context, _) {
                final extraItems = _navItems(
                  user,
                  _approvalsNotifier.value.length,
                ).where((item) => !_primaryBottomKeys.contains(item.$1));

                return Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text('Menu Lainnya', style: AppTypography.titleMd),
                    const SizedBox(height: AppSpacing.gutterMd),
                    ...extraItems.map((item) {
                      final (key, icon, label, badgeCount) = item;
                      return _SidebarItem(
                        icon: icon,
                        label: label,
                        isActive: _activeNavNotifier.value == key,
                        badgeCount: badgeCount,
                        onTap: () {
                          _activeNavNotifier.value = key;
                          Navigator.pop(sheetContext);
                        },
                      );
                    }),
                  ],
                );
              },
            ),
          ),
        );
      },
    );
  }

  Widget _buildSidebarContent(User? user) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.gutterMd),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          ListenableBuilder(
            listenable: Listenable.merge([
              _activeNavNotifier,
              _approvalsNotifier,
            ]),
            builder: (context, _) {
              final items = _navItems(user, _approvalsNotifier.value.length);
              return Column(
                children: items.map((item) {
                  final (key, icon, label, badgeCount) = item;
                  return _SidebarItem(
                    icon: icon,
                    label: label,
                    isActive: _activeNavNotifier.value == key,
                    badgeCount: badgeCount,
                    onTap: () => _activeNavNotifier.value = key,
                  );
                }).toList(),
              );
            },
          ),

          // Bottom Sidebar: Simulasi Mode & Keluar
          Container(
            padding: const EdgeInsets.only(top: AppSpacing.gutterMd),
            decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: AppColors.outlineVariant)),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        'Ahmad Wijaya',
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.bodyMd,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.gutterMd),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.gutterSm,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primaryLight,
                        borderRadius: BorderRadius.circular(AppRadius.small),
                        border: Border.all(
                          color: AppColors.statusSuccessBorder,
                        ),
                      ),
                      child: Text(
                        'OWNER',
                        style: AppTypography.labelSm.copyWith(
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: AppSpacing.space12),
                InkWell(
                  onTap: _handleLogout,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusDefault),
                  child: Container(
                    height: 40,
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.gutterMd,
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.logout,
                          size: 18,
                          color: AppColors.onSurfaceVariant,
                        ),
                        const SizedBox(width: AppSpacing.gutterSm),
                        Text(
                          'Keluar',
                          style: AppTypography.bodyMd.copyWith(
                            color: AppColors.onSurfaceVariant,
                          ),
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
          valueListenable: _approvalsNotifier,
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
            valueListenable: _approvalsNotifier,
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

  void _handleLogout() {}
}

// =============================================================================
// REUSABLE SHARED COMPONENTS
// =============================================================================

class _SidebarItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isActive;
  final int? badgeCount;
  final VoidCallback onTap;

  const _SidebarItem({
    required this.icon,
    required this.label,
    required this.isActive,
    required this.onTap,
    this.badgeCount,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.gutterXs),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSpacing.radiusDefault),
        child: Container(
          height: 40,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.gutterMd),
          decoration: BoxDecoration(
            color: isActive ? AppColors.primaryLight : Colors.transparent,
            borderRadius: BorderRadius.circular(AppSpacing.radiusDefault),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    Icon(
                      icon,
                      size: 18,
                      color: isActive
                          ? AppColors.primary
                          : AppColors.onSurfaceVariant,
                    ),
                    const SizedBox(width: AppSpacing.gutterSm),
                    Expanded(
                      child: Text(
                        label,
                        overflow: TextOverflow.ellipsis,
                        style: isActive
                            ? AppTypography.labelLg.copyWith(
                                color: AppColors.primary,
                              )
                            : AppTypography.bodyMd.copyWith(
                                color: AppColors.onSurfaceVariant,
                              ),
                      ),
                    ),
                  ],
                ),
              ),
              if (badgeCount != null && badgeCount! > 0)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.statusWarningBg,
                    borderRadius: BorderRadius.circular(AppRadius.small),
                    border: Border.all(color: AppColors.statusWarningBorder),
                  ),
                  child: Text(
                    '$badgeCount',
                    style: AppTypography.labelSm.copyWith(
                      color: AppColors.statusWarning,
                    ),
                  ),
                ),
            ],
          ),
        ),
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

class _SixboxLogoPainter extends CustomPainter {
  final Color accentColor;

  const _SixboxLogoPainter({required this.accentColor});

  @override
  void paint(Canvas canvas, Size size) {
    final primaryPaint = Paint()..color = AppColors.textPrimary;
    final accentPaint = Paint()..color = accentColor;

    final scale = size.width / 24.0;
    final boxSize = 5.5 * scale;
    final radius = 1.2 * scale;

    final rects = [
      (2.0 * scale, 2.0 * scale, primaryPaint),
      (9.25 * scale, 2.0 * scale, primaryPaint),
      (16.5 * scale, 2.0 * scale, primaryPaint),
      (2.0 * scale, 9.25 * scale, primaryPaint),
      (9.25 * scale, 9.25 * scale, accentPaint),
      (16.5 * scale, 9.25 * scale, primaryPaint),
    ];

    for (final (x, y, paint) in rects) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x, y, boxSize, boxSize),
          Radius.circular(radius),
        ),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _SixboxLogoPainter oldDelegate) =>
      oldDelegate.accentColor != accentColor;
}
