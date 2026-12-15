import 'package:flutter/material.dart';
import 'package:flutter_hris_app/core/config/enum.dart';
import 'package:flutter_hris_app/core/config/global.dart';
import 'package:flutter_hris_app/core/shared/builder/responsive_builder.dart';
import 'package:flutter_hris_app/core/shared/widget/navigation/sixbox_action_item.dart';
import 'package:flutter_hris_app/core/shared/widget/navigation/sixbox_drop_down_action_screen.dart';
import 'package:flutter_hris_app/core/theme/app_theme.dart';
import 'package:flutter_hris_app/modules/auth/domain/entity/user.dart';
import 'package:flutter_hris_app/modules/auth/presentation/provider/auth_provider.dart';
import 'package:flutter_hris_app/modules/dashboard/presentation/screen/admin_dashboard_screen.dart';
import 'package:flutter_hris_app/modules/employee/presentation/screen/employee_management_view.dart';
import 'package:flutter_hris_app/modules/employee/presentation/widget/employee_accounts_tab.dart';
import 'package:flutter_hris_app/modules/employee/presentation/widget/employee_data_tab.dart';
import 'package:flutter_hris_app/modules/overtime/presentation/screen/overtime_admin_screen.dart';
import 'package:flutter_hris_app/modules/piece_rate/presentation/screen/piece_rate_screen.dart';
import 'package:flutter_hris_app/modules/shift/domain/entity/shift_enums.dart';
import 'package:flutter_hris_app/modules/shift/presentation/screen/shift_management_screen.dart';
import 'package:provider/provider.dart';

// =============================================================================
// SCREEN 2: BERANDA OWNER (DASHBOARD)
// =============================================================================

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
  final _activeNavNotifier = ValueNotifier<MainNav>(MainNav.beranda);

  static const _primaryBottomKeys = [
    MainNav.beranda,
    MainNav.karyawan,
    MainNav.shiftPresensi,
    MainNav.approval,
  ];

  // Submenu state - persists when switching between main menus
  final _employeeSubmenuNotifier = ValueNotifier<SixboxActionItem>(
    employeesMenu.first,
  );
  final _shiftPresensiSubmenuNotifier = ValueNotifier<SixboxActionItem>(
    shiftsMenu.first,
  );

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
    _employeeSubmenuNotifier.dispose();
    _shiftPresensiSubmenuNotifier.dispose();
    _approvalsNotifier.dispose();
    super.dispose();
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
          if (showSidebar)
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
                  child: ValueListenableBuilder<MainNav>(
                    valueListenable: _activeNavNotifier,
                    builder: (_, activeNav, _) {
                      // Mobile: Use DropdownActionScreen for menus with submenus
                      if (!showSidebar) {
                        switch (activeNav) {
                          case MainNav.karyawan:
                            return _buildEmployeeDropdownScreen(user);
                          case MainNav.shiftPresensi:
                            return _buildShiftPresensiDropdownScreen(user);
                          default:
                            break;
                        }
                      }

                      // Tablet/Desktop: Use original content
                      switch (activeNav) {
                        case MainNav.beranda:
                          return AdminDashboardScreen(
                            user: user,
                            approvalsNotifier: _approvalsNotifier,
                            twoColumnPanels: twoColumnPanels,
                          );
                        case MainNav.karyawan:
                          return EmployeeManagementScreen(
                            canManage: user?.canManage == true,
                          );
                        case MainNav.shiftPresensi:
                          return ShiftManagementView(
                            key: const ValueKey('nav_shift'),
                            initialTab: ShiftSubTab.attendance,
                            initialIsShift: user?.isShift ?? true,
                            canManage: user?.canManage == true,
                          );
                        case MainNav.borongan:
                          return PieceRateView(
                            key: const ValueKey('nav_borongan'),
                            canManage: user?.canManage == true,
                          );
                        case MainNav.lembur:
                          return const OvertimeAdminScreen(
                            key: ValueKey('nav_lembur'),
                          );
                        default:
                          return Placeholder();
                      }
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

  Widget _buildEmployeeDropdownScreen(User? user) {
    return ValueListenableBuilder<SixboxActionItem>(
      valueListenable: _employeeSubmenuNotifier,
      builder: (_, activeSubmenu, _) {
        return SixboxDropDownActionScreen(
          title: MainNav.karyawan.display,
          subtitle: 'Kelola data dan akses karyawan',
          submenus: employeesMenu,
          selectedSubmenu: activeSubmenu,
          onSubmenuChanged: (value) {
            _employeeSubmenuNotifier.value = value;
          },
          body: Builder(
            builder: (context) {
              if (activeSubmenu.id == 'employees') {
                return EmployeeDataTab(canManage: user?.canManage == true);
              }

              return EmployeeAccountsTab(
                canManage: user?.canManage == true,
                searchController: searchController,
                selectedRole: selectedRole,
                selectedAccountActive: selectedAccountActive,
                onSearchChanged: onSearchChanged,
                onDeactivateAccount: onDeactivateAccount,
                onResetPassword: onResetPassword,
                onApplyFilter: onApplyFilter,
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildShiftPresensiDropdownScreen(User? user) {
    return ValueListenableBuilder<SixboxActionItem>(
      valueListenable: _shiftPresensiSubmenuNotifier,
      builder: (_, activeSubmenu, _) {
        return SixboxDropDownActionScreen(
          title: MainNav.shiftPresensi.display,
          subtitle: 'Kelola presensi dan shift karyawan',
          submenus: shiftsMenu,
          selectedSubmenu: activeSubmenu,
          onSubmenuChanged: (value) {
            _shiftPresensiSubmenuNotifier.value = value;
          },
          body: ShiftManagementView(
            key: ValueKey('shift_$activeSubmenu'),
            initialIsShift: user?.isShift ?? true,
            canManage: user?.canManage == true,
          ),
        );
      },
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
              constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
            ),
          ],
        ],
      ),
    );
  }

  List<MainNav> _extraNavItems() {
    return MainNav.values
        .where((nav) => !_primaryBottomKeys.contains(nav))
        .toList();
  }

  Widget _buildBottomNavBar(User? user) {
    return ListenableBuilder(
      listenable: Listenable.merge([_activeNavNotifier, _approvalsNotifier]),
      builder: (context, _) {
        final activeNav = _activeNavNotifier.value;
        final primaryIndex = _primaryBottomKeys.indexOf(activeNav);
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
                _showMoreNavSheet();
              }
            },
            items: [
              BottomNavigationBarItem(
                icon: Icon(MainNav.beranda.icon),
                activeIcon: const Icon(Icons.home),
                label: MainNav.beranda.display,
              ),
              BottomNavigationBarItem(
                icon: Icon(MainNav.karyawan.icon),
                activeIcon: const Icon(Icons.group),
                label: MainNav.karyawan.display,
              ),
              BottomNavigationBarItem(
                icon: Icon(MainNav.shiftPresensi.icon),
                activeIcon: const Icon(Icons.schedule),
                label: MainNav.shiftPresensi.display,
              ),
              BottomNavigationBarItem(
                icon: Badge.count(
                  count: pendingCount,
                  isLabelVisible: pendingCount > 0,
                  child: Icon(MainNav.approval.icon),
                ),
                activeIcon: Badge.count(
                  count: pendingCount,
                  isLabelVisible: pendingCount > 0,
                  child: const Icon(Icons.task_alt),
                ),
                label: MainNav.approval.display,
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

  void _showMoreNavSheet() {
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
                final extraItems = _extraNavItems();

                return Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text('Menu Lainnya', style: AppTypography.titleMd),
                    const SizedBox(height: AppSpacing.gutterMd),
                    ...extraItems.map((nav) {
                      return _SidebarItem(
                        icon: nav.icon,
                        label: nav.display,
                        isActive: _activeNavNotifier.value == nav,
                        badgeCount: nav == MainNav.approval
                            ? _approvalsNotifier.value.length
                            : null,
                        onTap: () {
                          _activeNavNotifier.value = nav;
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
              final pendingCount = _approvalsNotifier.value.length;
              return Column(
                children: MainNav.values.map((nav) {
                  return _SidebarItem(
                    icon: nav.icon,
                    label: nav.display,
                    isActive: _activeNavNotifier.value == nav,
                    badgeCount: nav == MainNav.approval ? pendingCount : null,
                    onTap: () => _activeNavNotifier.value = nav,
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
                        user?.name ?? '-',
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

  void _handleLogout() async {
    showLogoutConfirmationDialog(context);
  }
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
