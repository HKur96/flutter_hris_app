import 'package:flutter/material.dart';
import 'package:flutter_hris_app/modules/auth/presentation/provider/auth_provider.dart';
import 'package:flutter_hris_app/modules/auth/domain/entity/user.dart';
import 'package:flutter_hris_app/core/config/global.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import 'package:flutter_hris_app/core/components/components.dart';
import 'package:flutter_hris_app/core/shared/responsive_builder.dart';
import 'widgets/profile_view.dart';

/// Shell Navigasi Utama untuk Peran Admin & Owner
/// Mendukung layout responsif (BottomNavigationBar pada Mobile, NavigationRail pada Tablet/Desktop).
class AdminShell extends StatefulWidget {
  const AdminShell({super.key});

  @override
  State<AdminShell> createState() => _AdminShellState();
}

class _AdminShellState extends State<AdminShell> {
  final ValueNotifier<int> _currentIndex = ValueNotifier(0);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AuthProvider>().refreshProfile();
    });
  }

  @override
  void dispose() {
    _currentIndex.dispose();
    super.dispose();
  }

  void _onTabSelected(int index) {
    if (_currentIndex.value != index) {
      _currentIndex.value = index;
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ResponsiveBuilder(
        mobile: _buildMobileLayout(),
        tablet: _buildWideLayout(isDesktop: false),
        desktop: _buildWideLayout(isDesktop: true),
      ),
    );
  }

  Widget _buildMobileLayout() {
    return Scaffold(
      backgroundColor: AppColors.canvas,
      // appBar: _buildAppBar(),
      body: _buildCurrentTab(),
      bottomNavigationBar: ValueListenableBuilder<int>(
        valueListenable: _currentIndex,
        builder: (context, currentIndex, child) {
          return Selector<AuthProvider, User?>(
            selector: (_, p) => p.user,
            builder: (context, user, _) {
              final navItems = user?.navItems ?? [];
              final safeIndex = (currentIndex >= navItems.length)
                  ? (navItems.isNotEmpty ? navItems.length - 1 : 0)
                  : (currentIndex < 0 ? 0 : currentIndex);

              return AppBottomNavBar(
                currentIndex: safeIndex,
                onTap: _onTabSelected,
                currentUser: user,
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildWideLayout({required bool isDesktop}) {
    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: _buildAppBar(),
      body: Row(
        children: [
          Container(
            width: 190,
            color: AppColors.surface,
            child: Column(
              children: [
                Expanded(
                  child: Selector<AuthProvider, User?>(
                    selector: (_, p) => p.user,
                    builder: (context, user, _) {
                      final navItems = user?.navItems ?? [];
                      return ValueListenableBuilder<int>(
                        valueListenable: _currentIndex,
                        builder: (context, currentIndex, child) {
                          final safeIndex = (currentIndex >= navItems.length)
                              ? (navItems.isNotEmpty ? navItems.length - 1 : 0)
                              : (currentIndex < 0 ? 0 : currentIndex);

                          return NavigationRail(
                            selectedIndex: safeIndex,
                            onDestinationSelected: _onTabSelected,
                            extended: true,
                            minExtendedWidth: 190,
                            minWidth: 16,
                            useIndicator: false,
                            backgroundColor: AppColors.surface,
                            leading: const SizedBox(height: 8),
                            destinations: List.generate(navItems.length, (index) {
                              final item = navItems[index];
                              final isSelected = index == safeIndex;

                              return NavigationRailDestination(
                                icon: const SizedBox.shrink(),
                                selectedIcon: const SizedBox.shrink(),
                                label: Container(
                                  width: 154,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 11,
                                  ),
                                  decoration: BoxDecoration(
                                    color: isSelected
                                        ? AppColors.brand50
                                        : Colors.transparent,
                                    borderRadius: BorderRadius.circular(
                                      AppRadius.medium,
                                    ),
                                  ),
                                  child: Text(
                                    item.label,
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 13,
                                      fontWeight: isSelected
                                          ? FontWeight.w700
                                          : FontWeight.w500,
                                      color: isSelected
                                          ? AppColors.primary
                                          : AppColors.textSecondary,
                                    ),
                                  ),
                                ),
                              );
                            }),
                          );
                        },
                      );
                    },
                  ),
                ),
                // Tombol Logout di paling bawah sidebar
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                  child: SizedBox(
                    width: double.infinity,
                    height: 44,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFFFDAD6),
                        foregroundColor: const Color(0xFF93000A),
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: () => showLogoutConfirmationDialog(context),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              'Logout',
                              style: GoogleFonts.inter(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: const Color(0xFF93000A),
                              ),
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
          const VerticalDivider(
            width: 1,
            thickness: 1,
            color: AppColors.border,
          ),
          Expanded(child: _buildCurrentTab()),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      automaticallyImplyLeading: false,
      title: Selector<AuthProvider, User?>(
        selector: (_, p) => p.user,
        builder: (context, user, _) {
          return Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      user?.storeName.isNotEmpty == true &&
                              user?.storeName != '-'
                          ? user!.storeName
                          : 'Sixbox HRIS',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    Selector<AuthProvider, User?>(
                      selector: (_, p) => p.user,
                      builder: (context, user, _) {
                        return Text(
                          user?.email ?? 'email tidak tersedia',
                          style: GoogleFonts.inter(
                            fontSize: 11,
                            color: AppColors.textSecondary,
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
              _buildAppbarActions(user),
            ],
          );
        },
      ),
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(1),
        child: Container(color: AppColors.border, height: 1),
      ),
    );
  }

  void _openAddEmployee() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Form Tambah Karyawan siap dikembangkan')),
    );
  }

  Widget _buildAppbarActions(User? user) {
    return ValueListenableBuilder<int>(
      valueListenable: _currentIndex,
      builder: (context, currentIndex, child) {
        final navItems = user?.navItems ?? [];
        final safeIndex = (currentIndex >= 0 && currentIndex < navItems.length)
            ? currentIndex
            : 0;
        final currentLabel = navItems.isNotEmpty
            ? navItems[safeIndex].label
            : '';

        if (currentLabel == 'Karyawan' && user?.canManage == true) {
          return ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              minimumSize: const Size(0, 42),
              elevation: 0,
              padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 10),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.medium),
              ),
            ),
            icon: const Icon(Icons.add_rounded, size: 18),
            label: Text(
              'Tambah Karyawan',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
            onPressed: _openAddEmployee,
          );
        }

        if (currentLabel == 'Shift' && user?.canManage == true) {
          return ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              elevation: 0,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.small),
              ),
            ),
            icon: const Icon(Icons.add_rounded, size: 16),
            label: Text(
              'Tambah Penugasan',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Penugasan Shift siap dikembangkan')),
              );
            },
          );
        }

        return const SizedBox.shrink();
      },
    );
  }

  Widget _buildPlaceholderTab(String title) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.construction_rounded, size: 48, color: AppColors.textSecondary),
          const SizedBox(height: 12),
          Text(
            'Modul $title',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Modul siap dibangun kembali dari awal.',
            style: GoogleFonts.inter(
              fontSize: 13,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCurrentTab() {
    return Selector<AuthProvider, User?>(
      selector: (_, p) => p.user,
      builder: (context, user, _) {
        final navItems = user?.navItems ?? [];

        return ValueListenableBuilder<int>(
          valueListenable: _currentIndex,
          builder: (context, currentIndex, child) {
            // Koreksi otomatis jika currentIndex melebihi panjang navItems
            // (misal isShift diubah dari true ke false saat di tab Profil)
            final safeIndex = (currentIndex >= navItems.length)
                ? (navItems.isNotEmpty ? navItems.length - 1 : 0)
                : (currentIndex < 0 ? 0 : currentIndex);

            if (_currentIndex.value != safeIndex) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (mounted) {
                  _currentIndex.value = safeIndex;
                }
              });
            }

            final currentLabel = navItems.isNotEmpty
                ? navItems[safeIndex].label
                : '';

            switch (currentLabel) {
              case 'Beranda':
                return _buildPlaceholderTab('Beranda');
              case 'Karyawan':
                return _buildPlaceholderTab('Karyawan');
              case 'Shift':
                return _buildPlaceholderTab('Shift');
              case 'Approval':
                return _buildApprovalTab();
              case 'Payroll':
                return _buildPayrollTab();
              case 'Profil':
                return const ProfileView();
              default:
                return _buildPlaceholderTab('Beranda');
            }
          },
        );
      },
    );
  }

  Widget _buildApprovalTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.space16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppCard(
            title: 'Pusat Persetujuan (Approval Center)',
            trailing: const AppBadge.pending(label: '2 Menunggu'),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Verifikasi permohonan cuti, lembur, dan koreksi presensi karyawan.',
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: AppSpacing.space12),
                SizedBox(
                  width: double.infinity,
                  child: AppButton.secondary(
                    text: 'Buka Data Presensi Tim',
                    icon: const Icon(Icons.rule_folder_rounded, size: 16),
                    onPressed: () {
                     
                    },
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.space16),
          Text(
            'Permohonan Masuk',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: AppSpacing.space12),
          AppCard(
            child: Column(
              children: [
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(
                    Icons.beach_access_rounded,
                    color: AppColors.primary,
                  ),
                  title: Text(
                    'Budi Santoso — Cuti Tahunan',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  subtitle: Text(
                    'Tanggal 25 Nov 2026 (1 Hari) • Keperluan Keluarga',
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  trailing: const AppBadge.pending(),
                ),
                const Divider(height: 1, color: AppColors.border),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(
                    Icons.more_time_rounded,
                    color: AppColors.statusWarning,
                  ),
                  title: Text(
                    'Ahmad Fauzi — Lembur 3 Jam',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  subtitle: Text(
                    '21 Nov 2026 • Maintenance Server Operasional',
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  trailing: const AppBadge.pending(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPayrollTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.space16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppCard(
            title: 'Periode Penggajian',
            trailing: const AppBadge.pending(label: 'Status: DRAFT'),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Periode November 2026 (01 Nov - 30 Nov)',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '24 Karyawan siap dihitung gajinya berdasarkan kalkulasi absensi dan kasbon.',
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: AppSpacing.space16),
                AppButton.primary(
                  text: 'Kalkulasi & Kunci Periode Payroll',
                  icon: const Icon(Icons.calculate_rounded, size: 18),
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Kalkulasi payroll siap diintegrasikan'),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
