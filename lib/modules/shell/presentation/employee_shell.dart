import 'package:flutter/material.dart';
import 'package:flutter_hris_app/core/config/global.dart';
import 'package:flutter_hris_app/core/shared/responsive_builder.dart';
import 'package:flutter_hris_app/core/theme/app_theme.dart';

/// State presensi karyawan:
/// - [notCheckedIn] (State A): Belum Check-In
/// - [working] (State B): Sedang Bekerja (sudah Check-In)
/// - [completed] (State C): Presensi Selesai (sudah Check-Out)
enum EmployeeAttendanceState { notCheckedIn, working, completed }

enum ActivityStatusTone { pending, approved, rejected }

class EmployeeActivityItem {
  final String title;
  final String subtitle;
  final String statusLabel;
  final ActivityStatusTone tone;

  const EmployeeActivityItem({
    required this.title,
    required this.subtitle,
    required this.statusLabel,
    required this.tone,
  });
}

class EmployeeShell extends StatefulWidget {
  final VoidCallback? onLogout;

  const EmployeeShell({super.key, this.onLogout});

  @override
  State<EmployeeShell> createState() => _EmployeeSheelState();
}

class _EmployeeSheelState extends State<EmployeeShell> {
  final _activeNavNotifier = ValueNotifier<String>('beranda');
  final _attendanceStateNotifier = ValueNotifier<EmployeeAttendanceState>(
    EmployeeAttendanceState.notCheckedIn,
  );

  static const _navItems = [
    ('beranda', Icons.home_outlined, Icons.home, 'Beranda'),
    ('presensi', Icons.schedule_outlined, Icons.schedule, 'Presensi'),
    ('cuti', Icons.event_note_outlined, Icons.event_note, 'Cuti & Izin'),
    ('slip-gaji', Icons.receipt_long_outlined, Icons.receipt_long, 'Slip Gaji'),
    ('profil', Icons.person_outline, Icons.person, 'Profil'),
  ];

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

  @override
  void dispose() {
    _activeNavNotifier.dispose();
    _attendanceStateNotifier.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ResponsiveBuilder(
      mobile: _buildShellLayout(
        showSidebar: false,
        showTopMetadata: false,
      ),
      tablet: _buildShellLayout(
        showSidebar: false,
        showTopMetadata: true,
      ),
      desktop: _buildShellLayout(
        showSidebar: true,
        showTopMetadata: true,
      ),
    );
  }

  Widget _buildShellLayout({
    required bool showSidebar,
    required bool showTopMetadata,
  }) {
    return Scaffold(
      backgroundColor: AppColors.surfaceContainerLow,
      bottomNavigationBar: showSidebar ? null : _buildBottomNavBar(),
      body: Column(
        children: [
          // Top App Bar (56px height)
          _buildTopAppBar(
            showSidebar: showSidebar,
            showTopMetadata: showTopMetadata,
          ),

          // Body Shell: Left Sidebar + Main Workspace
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
                    child: _buildSidebarContent(),
                  ),

                // Main Content
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(AppSpacing.gutterXl),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 1040),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            // 1. Employee Identity Header
                            _buildEmployeeIdentityCard(),
                            const SizedBox(height: AppSpacing.gutterXl),

                            // 2. Hero Attendance Card ("Presensi Hari Ini")
                            _buildHeroAttendanceCard(),
                            const SizedBox(height: AppSpacing.gutterXl),

                            // 3. Personal Summary Cards (3-col row)
                            _buildPersonalSummaryGrid(),
                            const SizedBox(height: AppSpacing.gutterXl),

                            // 4. Quick Actions Row
                            _buildQuickActions(),
                            const SizedBox(height: AppSpacing.gutterXl),

                            // 5. Recent Personal Activity
                            _buildRecentActivityCard(),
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

  Widget _buildTopAppBar({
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
                    'Sixbox Tailor Studio',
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
          const SizedBox(width: AppSpacing.gutterSm),
          Row(
            children: [
              if (showTopMetadata) ...[
                Text('Budi Santoso', style: AppTypography.bodyMd),
                const SizedBox(width: AppSpacing.gutterMd),
              ],
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.gutterSm,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: AppColors.surfaceSubtle,
                  borderRadius: BorderRadius.circular(AppRadius.small),
                  border: Border.all(color: AppColors.outlineVariant),
                ),
                child: Text(
                  'KARYAWAN',
                  style: AppTypography.labelSm.copyWith(
                    color: AppColors.onSurface,
                  ),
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
                  onPressed: widget.onLogout,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(
                    minWidth: 36,
                    minHeight: 36,
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBottomNavBar() {
    return ValueListenableBuilder<String>(
      valueListenable: _activeNavNotifier,
      builder: (context, activeNav, _) {
        final foundIndex = _navItems.indexWhere((item) => item.$1 == activeNav);
        final currentIndex = foundIndex >= 0 ? foundIndex : 0;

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
              _activeNavNotifier.value = _navItems[index].$1;
            },
            items: _navItems
                .map(
                  (item) => BottomNavigationBarItem(
                    icon: Icon(item.$2),
                    activeIcon: Icon(item.$3),
                    label: item.$4,
                  ),
                )
                .toList(),
          ),
        );
      },
    );
  }

  Widget _buildSidebarContent() {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.gutterMd),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          ValueListenableBuilder<String>(
            valueListenable: _activeNavNotifier,
            builder: (context, activeNav, _) {
              return Column(
                children: _navItems.map((item) {
                  final (key, icon, _, label) = item;
                  final isActive = activeNav == key;
                  return Padding(
                    padding: const EdgeInsets.only(
                      bottom: AppSpacing.gutterXs,
                    ),
                    child: InkWell(
                      onTap: () => _activeNavNotifier.value = key,
                      borderRadius: BorderRadius.circular(
                        AppSpacing.radiusDefault,
                      ),
                      child: Container(
                        height: 40,
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.gutterMd,
                        ),
                        decoration: BoxDecoration(
                          color: isActive
                              ? AppColors.primaryLight
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(
                            AppSpacing.radiusDefault,
                          ),
                        ),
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
                    ),
                  );
                }).toList(),
              );
            },
          ),

          // Bottom Sidebar: Jam Reguler & Keluar
          Container(
            padding: const EdgeInsets.only(top: AppSpacing.gutterMd),
            decoration: const BoxDecoration(
              border: Border(
                top: BorderSide(color: AppColors.outlineVariant),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.gutterMd,
                  ),
                  child: Text('Jam Reguler', style: AppTypography.labelSm),
                ),
                const SizedBox(height: AppSpacing.gutterSm),
                InkWell(
                  onTap: _handleLogout,
                  borderRadius: BorderRadius.circular(
                    AppSpacing.radiusDefault,
                  ),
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

  /// 1. Employee Identity Header
  Widget _buildEmployeeIdentityCard() {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.gutterLg),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(color: AppColors.outlineVariant),
      ),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: AppSpacing.gutterMd,
        runSpacing: AppSpacing.gutterMd,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Budi Santoso', style: AppTypography.titleMd),
              const SizedBox(height: AppSpacing.gutterXs),
              Wrap(
                spacing: AppSpacing.gutterSm,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    'Penjahit · Produksi',
                    style: AppTypography.bodyMd.copyWith(
                      color: AppColors.onSurfaceVariant,
                    ),
                  ),
                  Text(
                    '·',
                    style: AppTypography.bodyMd.copyWith(
                      color: AppColors.outlineVariant,
                    ),
                  ),
                  Text('3201123456780001', style: AppTypography.monoSm),
                ],
              ),
            ],
          ),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.gutterMd,
              vertical: 4,
            ),
            decoration: BoxDecoration(
              color: AppColors.statusInfoBg,
              borderRadius: BorderRadius.circular(AppRadius.small),
              border: Border.all(color: AppColors.statusInfoBorder),
            ),
            child: Text(
              'Hybrid: Tetap + Borongan',
              style: AppTypography.labelSm.copyWith(color: AppColors.statusInfo),
            ),
          ),
        ],
      ),
    );
  }

  /// 2. Hero Attendance Card ("Presensi Hari Ini") with Interactive State A / B / C
  Widget _buildHeroAttendanceCard() {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.gutterXl),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(color: AppColors.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Presensi Hari Ini', style: AppTypography.labelSm),
                    const SizedBox(height: AppSpacing.gutterXs),
                    Text('Rabu, 02 Des 2026', style: AppTypography.titleMd),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.gutterSm),
              Flexible(
                child: Text(
                  '08:28 WIB',
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.headlineLg,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.gutterLg),
          Text(
            'Jam Kerja Toko: 08:30 – 17:30 · Istirahat 45 mnt',
            style: AppTypography.bodyMd.copyWith(
              color: AppColors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: AppSpacing.gutterLg),

          // State A / B / C
          ValueListenableBuilder<EmployeeAttendanceState>(
            valueListenable: _attendanceStateNotifier,
            builder: (context, state, _) {
              switch (state) {
                case EmployeeAttendanceState.notCheckedIn:
                  return Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: AppSpacing.gutterMd,
                    runSpacing: AppSpacing.gutterSm,
                    children: [
                      SizedBox(
                        height: 48,
                        child: ElevatedButton(
                          onPressed: () {
                            _attendanceStateNotifier.value =
                                EmployeeAttendanceState.working;
                          },
                          style: ButtonStyle(
                            backgroundColor: WidgetStateProperty.resolveWith((
                              states,
                            ) {
                              if (states.contains(WidgetState.hovered)) {
                                return AppColors.primaryHover;
                              }
                              return AppColors.primary;
                            }),
                            foregroundColor: WidgetStateProperty.all(
                              AppColors.onPrimary,
                            ),
                            elevation: WidgetStateProperty.all(0),
                            padding: WidgetStateProperty.all(
                              const EdgeInsets.symmetric(
                                horizontal: AppSpacing.gutterXl,
                              ),
                            ),
                            shape: WidgetStateProperty.all(
                              RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(
                                  AppSpacing.radiusDefault,
                                ),
                              ),
                            ),
                          ),
                          child: Text(
                            'Check-In Sekarang',
                            style: AppTypography.labelLg.copyWith(
                              color: AppColors.onPrimary,
                            ),
                          ),
                        ),
                      ),
                      Text(
                        'Lokasi GPS akan dicatat otomatis',
                        style: AppTypography.labelSm,
                      ),
                    ],
                  );

                case EmployeeAttendanceState.working:
                  return Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: AppSpacing.gutterMd,
                    runSpacing: AppSpacing.gutterMd,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.gutterMd,
                          vertical: AppSpacing.gutterSm,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.statusSuccessBg,
                          borderRadius: BorderRadius.circular(
                            AppRadius.small,
                          ),
                          border: Border.all(color: AppColors.statusSuccessBorder),
                        ),
                        child: Text(
                          'Sedang Bekerja · Masuk pukul 08:28',
                          style: AppTypography.labelLg.copyWith(
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                      SizedBox(
                        height: 48,
                        child: ElevatedButton(
                          onPressed: () {
                            _attendanceStateNotifier.value =
                                EmployeeAttendanceState.completed;
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.onSurface,
                            foregroundColor: AppColors.surface,
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.gutterXl,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(
                                AppSpacing.radiusDefault,
                              ),
                            ),
                          ),
                          child: Text(
                            'Check-Out Sekarang',
                            style: AppTypography.labelLg.copyWith(
                              color: AppColors.surface,
                            ),
                          ),
                        ),
                      ),
                    ],
                  );

                case EmployeeAttendanceState.completed:
                  return Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: AppSpacing.gutterMd,
                    runSpacing: AppSpacing.gutterSm,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.gutterMd,
                          vertical: AppSpacing.gutterSm,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceSubtle,
                          borderRadius: BorderRadius.circular(
                            AppRadius.small,
                          ),
                          border: Border.all(
                            color: AppColors.outlineVariant,
                          ),
                        ),
                        child: Text(
                          'Presensi Selesai · Masuk 08:28 · Keluar 17:32',
                          style: AppTypography.labelLg,
                        ),
                      ),
                      TextButton(
                        onPressed: () {
                          _attendanceStateNotifier.value =
                              EmployeeAttendanceState.notCheckedIn;
                        },
                        style: TextButton.styleFrom(
                          padding: EdgeInsets.zero,
                          minimumSize: const Size(0, 32),
                          foregroundColor: AppColors.primary,
                        ),
                        child: Text(
                          'Reset Demo',
                          style: AppTypography.labelSm.copyWith(
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                    ],
                  );
              }
            },
          ),
        ],
      ),
    );
  }

  /// 3. Personal Summary Cards (3-col row)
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

  /// 4. Quick Actions Row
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

  /// 5. Recent Personal Activity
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

  void _handleLogout() async {
    showLogoutConfirmationDialog(context);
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

class _SixboxLogoPainter extends CustomPainter {
  final Color accentColor;

  const _SixboxLogoPainter({required this.accentColor});

  @override
  void paint(Canvas canvas, Size size) {
    final primaryPaint = Paint()..color = AppColors.onSurface;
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
