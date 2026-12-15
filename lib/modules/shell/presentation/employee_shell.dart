import 'package:flutter/material.dart';
import 'package:flutter_hris_app/core/config/global.dart';
import 'package:flutter_hris_app/core/shared/builder/responsive_builder.dart';
import 'package:flutter_hris_app/core/theme/app_theme.dart';
import 'package:flutter_hris_app/modules/auth/domain/entity/user.dart';
import 'package:flutter_hris_app/modules/auth/presentation/provider/auth_provider.dart';
import 'package:flutter_hris_app/modules/dashboard/presentation/screen/employee_dashboard_screen.dart';
import 'package:flutter_hris_app/modules/presence/domain/entity/employee_presence_models.dart';
import 'package:flutter_hris_app/modules/presence/presentation/screen/employee_presence_screen.dart';
import 'package:flutter_hris_app/modules/piece_rate/presentation/screen/my_piece_rate_screen.dart';
import 'package:flutter_hris_app/modules/overtime/presentation/screen/overtime_employee_screen.dart';
import 'package:provider/provider.dart';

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

  static const _navItems = [
    ('beranda', Icons.home_outlined, Icons.home, 'Beranda'),
    ('presensi', Icons.schedule_outlined, Icons.schedule, 'Presensi'),
    (
      'borongan-saya',
      Icons.inventory_2_outlined,
      Icons.inventory_2,
      'Hasil Borongan',
    ),
    ('lembur', Icons.access_time_outlined, Icons.access_time, 'Lembur'),
    ('cuti', Icons.event_note_outlined, Icons.event_note, 'Cuti & Izin'),
    ('slip-gaji', Icons.receipt_long_outlined, Icons.receipt_long, 'Slip Gaji'),
    ('profil', Icons.person_outline, Icons.person, 'Profil'),
  ];

  @override
  void dispose() {
    _activeNavNotifier.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Selector<AuthProvider, User?>(
      selector: (_, p) => p.user,
      builder: (context, user, child) {
        return ResponsiveBuilder(
          mobile: _buildShellLayout(
            user,
            showSidebar: false,
            showTopMetadata: false,
          ),
          tablet: _buildShellLayout(
            user,
            showSidebar: false,
            showTopMetadata: true,
          ),
          desktop: _buildShellLayout(
            user,
            showSidebar: true,
            showTopMetadata: true,
          ),
        );
      },
    );
  }

  Widget _buildShellLayout(
    User? user, {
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
                  child: ValueListenableBuilder<String>(
                    valueListenable: _activeNavNotifier,
                    builder: (context, activeNav, _) {
                      if (activeNav == 'presensi') {
                        return EmployeePresenceView(
                          key: ValueKey('employee_nav_presensi'),
                          user: user,
                        );
                      }
                      if (activeNav == 'borongan-saya') {
                        return const MyPieceRateView(
                          key: ValueKey('employee_nav_borongan'),
                        );
                      }
                      if (activeNav == 'lembur') {
                        return const OvertimeEmployeeScreen(
                          key: ValueKey('employee_nav_lembur'),
                        );
                      }
                      return EmployeeDashboardScreen(
                        user: user,
                        initialHeroState:
                            EmployeePresenceHeroState.notCheckedIn,
                      );
                    },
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
                    label: item.$1 == 'borongan-saya' ? 'Borongan' : item.$4,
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
                    padding: const EdgeInsets.only(bottom: AppSpacing.gutterXs),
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
              border: Border(top: BorderSide(color: AppColors.outlineVariant)),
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

  void _handleLogout() async {
    showLogoutConfirmationDialog(context);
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
