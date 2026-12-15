// ignore_for_file: use_build_context_synchronously

import 'package:flutter/material.dart';
import 'package:flutter_hris_app/core/components/app_text_field.dart';
import 'package:flutter_hris_app/core/config/enum.dart';
import 'package:flutter_hris_app/core/config/extension.dart';
import 'package:flutter_hris_app/core/config/global.dart';
import 'package:flutter_hris_app/core/shared/builder/responsive_builder.dart';
import 'package:flutter_hris_app/core/theme/app_theme.dart';
import 'package:flutter_hris_app/core/utils/date_formatter.dart';
import 'package:flutter_hris_app/core/utils/debouncer.dart';
import 'package:flutter_hris_app/modules/employee/domain/entity/employee.dart';
import 'package:flutter_hris_app/modules/employee/domain/entity/employee_record.dart';
import 'package:flutter_hris_app/modules/employee/domain/entity/employee_user.dart';
import 'package:flutter_hris_app/modules/employee/presentation/provider/employee_provider.dart';
import 'package:flutter_hris_app/modules/employee/presentation/screen/employee_detail_screen.dart';
import 'package:flutter_hris_app/modules/employee/presentation/screen/employee_form_screen.dart';
import 'package:flutter_hris_app/modules/employee/presentation/widget/employee_accounts_tab.dart';
import 'package:flutter_hris_app/modules/employee/presentation/widget/employee_data_tab.dart';
import 'package:flutter_hris_app/modules/employee/presentation/widget/employee_detail_sections.dart';
import 'package:flutter_hris_app/modules/employee/presentation/widget/employee_form_sections.dart';
import 'package:provider/provider.dart';

/// Halaman standalone dengan [Scaffold] untuk menampilkan [EmployeeManagementView].
class EmployeeManagementScreen extends StatelessWidget {
  final bool canManage;

  const EmployeeManagementScreen({super.key, this.canManage = true});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surfaceContainerLow,
      body: SafeArea(child: EmployeeManagementView(canManage: canManage)),
    );
  }
}

/// Konten Manajemen Karyawan & Akun hasil konversi desain Stitch
/// (`karyawan_akun_mobile` dan `karyawan_akun_web`) yang adaptif dengan [ResponsiveBuilder].
class EmployeeManagementView extends StatefulWidget {
  final bool canManage;

  const EmployeeManagementView({super.key, this.canManage = true});

  @override
  State<EmployeeManagementView> createState() => _EmployeeManagementViewState();
}

class _EmployeeManagementViewState extends State<EmployeeManagementView> {
  EmployeeAccountTab _activeTab = EmployeeAccountTab.employees;

  final Debouncer _accountDebouncer = Debouncer();

  // Filter Akun Login
  final _accountSearchController = TextEditingController();
  Role? _selectedRole;
  bool? _selectedAccountActive;

  @override
  void dispose() {
    _accountSearchController.dispose();
    _accountDebouncer.dispose();
    super.dispose();
  }

  Future<void> _handleToggleAccountStatus(EmployeeUser emp) async {
    final provider = context.read<EmployeeProvider>();
    final deactivate = await provider.deactivateUser(emp.id, emp.isActive);

    if (!mounted) return;

    if (deactivate.$1 != null && !deactivate.$2) {
      showMessage(context, deactivate.$1!);
      return;
    }

    showMessage(
      context,
      emp.isActive
          ? 'Akun ${emp.email} dinonaktifkan'
          : 'Akun ${emp.email} diaktifkan',
    );
  }

  Future<void> _handleResetPassword(EmployeeUser emp) async {
    final newPassword = await showChangePasswordForm(context, emp);
    if (!mounted || newPassword == null) return;

    final reset = await context.read<EmployeeProvider>().resetPassword(
      emp,
      newPassword,
    );

    if (!mounted) return;

    if (reset.$1 != null && !reset.$2) {
      showMessage(context, reset.$1!);
      return;
    }

    showMessage(context, 'Password ${emp.email} direset');
  }

  bool _onScrollNotification(
    ScrollNotification notification, {
    required bool isMobile,
  }) {
    if (!isMobile) return false;
    if (notification.metrics.axis != Axis.vertical) return false;
    if (notification.metrics.extentAfter <=
        notification.metrics.viewportDimension) {
      final provider = context.read<EmployeeProvider>();
      if (_activeTab == EmployeeAccountTab.employees) {
        provider.loadMoreEmployees();
      } else {
        provider.loadMoreUsers();
      }
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    return ResponsiveBuilder(
      mobile: _buildContent(isMobile: true),
      tablet: _buildContent(isMobile: false),
      desktop: _buildContent(isMobile: false),
    );
  }

  Widget _buildContent({required bool isMobile}) {
    final horizontalPadding = isMobile
        ? AppSpacing.gutterLg
        : AppSpacing.gutterXl;
    final sectionGap = isMobile ? AppSpacing.gutterLg : AppSpacing.gutterXl;

    return NotificationListener<ScrollNotification>(
      onNotification: (notification) =>
          _onScrollNotification(notification, isMobile: isMobile),
      child: SingleChildScrollView(
        padding: EdgeInsets.all(horizontalPadding),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1200),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildHeader(isMobile: isMobile),
                SizedBox(
                  height: isMobile ? AppSpacing.gutterMd : AppSpacing.gutterLg,
                ),
                _buildTabSwitcher(isMobile: isMobile),
                SizedBox(height: sectionGap),
                if (_activeTab == EmployeeAccountTab.employees)
                  EmployeeDataTab(canManage: widget.canManage)
                else
                  EmployeeAccountsTab(
                    canManage: widget.canManage,
                    searchController: _accountSearchController,
                    selectedRole: _selectedRole,
                    selectedAccountActive: _selectedAccountActive,
                    onSearchChanged: (val) {
                      _accountDebouncer.run(() {
                        if (!mounted) return;
                        context.read<EmployeeProvider>().getUsers(
                          keyword: val,
                          page: 1,
                        );
                      });
                    },
                    onApplyFilter: ({required isActive, required role}) {
                      setState(() {
                        _selectedRole = role;
                        _selectedAccountActive = isActive;
                      });

                      final status = isActive == null
                          ? null
                          : (isActive ? 'active' : 'inactive');

                      context.read<EmployeeProvider>().getUsers(
                        role: role,
                        clearRole: role == null,
                        status: status,
                        clearStatus: status == null,
                        page: 1,
                      );
                    },
                    onDeactivateAccount: (emp) =>
                        _handleToggleAccountStatus(emp),
                    onResetPassword: (emp) => _handleResetPassword(emp),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader({required bool isMobile}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            'Karyawan & Akun',
            overflow: TextOverflow.ellipsis,
            style: AppTypography.headlineLg,
          ),
        ),
        if (widget.canManage) ...[
          const SizedBox(width: AppSpacing.gutterSm),
          SizedBox(
            height: isMobile ? 44 : 40,
            child: ElevatedButton.icon(
              onPressed: _onAddEmployee,
              icon: const Icon(Icons.add, size: 18),
              label: Text(
                'Tambah Karyawan',
                style: AppTypography.labelLg.copyWith(
                  color: AppColors.onPrimary,
                ),
              ),
              style: ButtonStyle(
                backgroundColor: WidgetStateProperty.resolveWith((states) {
                  if (states.contains(WidgetState.hovered)) {
                    return AppColors.primaryHover;
                  }
                  return AppColors.primary;
                }),
                foregroundColor: WidgetStateProperty.all(AppColors.onPrimary),
                elevation: WidgetStateProperty.all(0),
                padding: WidgetStateProperty.all(
                  EdgeInsets.symmetric(
                    horizontal: isMobile
                        ? AppSpacing.gutterMd
                        : AppSpacing.gutterLg,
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
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildTabSwitcher({required bool isMobile}) {
    return Container(
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.outlineVariant)),
      ),
      child: Row(
        children: [
          _buildTabButton(
            label: 'Data Karyawan',
            tab: EmployeeAccountTab.employees,
            isMobile: isMobile,
          ),
          const SizedBox(width: AppSpacing.gutterLg),
          _buildTabButton(
            label: 'Akun Login',
            tab: EmployeeAccountTab.users,
            isMobile: isMobile,
          ),
        ],
      ),
    );
  }

  Widget _buildTabButton({
    required String label,
    required EmployeeAccountTab tab,
    required bool isMobile,
  }) {
    final isSelected = _activeTab == tab;
    return InkWell(
      onTap: () => setState(() => _activeTab = tab),
      child: Container(
        constraints: BoxConstraints(minHeight: isMobile ? 44 : 36),
        padding: EdgeInsets.only(bottom: isMobile ? 0 : AppSpacing.gutterMd),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: isSelected ? AppColors.primary : Colors.transparent,
              width: 2,
            ),
          ),
        ),
        child: Text(
          label,
          style: isSelected
              ? AppTypography.labelLg.copyWith(color: AppColors.primary)
              : AppTypography.bodyMd.copyWith(
                  color: AppColors.onSurfaceVariant,
                ),
        ),
      ),
    );
  }

  void _onAddEmployee() async {
    final provider = context.read<EmployeeProvider>();
    final existingNiks = provider.employees.map((e) => e.nik).toSet();
    final result = await showEmployeeForm(context, existingNiks: existingNiks);
    if (!mounted || result == null) return;

    await provider.getEmployees(page: 1);
    if (!mounted) return;

    if (result.createLoginAccount) {
      await provider.getUsers(page: 1);
      if (!mounted) return;
    }
    showMessage(
      context,
      'Karyawan ${result.employee.name} berhasil ditambahkan',
    );
  }
}

Future<String?> showChangePasswordForm(BuildContext context, EmployeeUser emp) {
  return showDialog<String?>(
    context: context,
    barrierDismissible: false,
    builder: (_) => _ChangePasswordDialog(emp: emp),
  );
}

class _ChangePasswordDialog extends StatefulWidget {
  final EmployeeUser emp;
  const _ChangePasswordDialog({required this.emp});

  @override
  State<_ChangePasswordDialog> createState() => __ChangePasswordDialogState();
}

class __ChangePasswordDialogState extends State<_ChangePasswordDialog> {
  final _formKey = GlobalKey<FormState>();
  final _passwordController = TextEditingController();

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    Navigator.of(context).pop(_passwordController.text.trim());
  }

  @override
  void dispose() {
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppColors.surface,
      insetPadding: const EdgeInsets.all(AppSpacing.gutterLg),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        side: const BorderSide(color: AppColors.outlineVariant),
      ),
      clipBehavior: Clip.antiAlias,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.gutterXl,
                vertical: AppSpacing.gutterLg,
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
                        Text('Reset Password', style: AppTypography.titleMd),
                        const SizedBox(height: AppSpacing.gutterXs),
                        Text(
                          'Reset kata sandi untuk ${widget.emp.name}.',
                          style: AppTypography.bodyMd.copyWith(
                            color: AppColors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, size: 20),
                    tooltip: 'Tutup',
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppSpacing.gutterXl),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      AppTextField(
                        label: 'Kata Sandi Baru',
                        controller: _passwordController,
                        hintText: 'Min. 6 karakter',
                        isRequired: true,
                        isPassword: true,
                        textInputAction: TextInputAction.done,
                        onSubmitted: (_) => _submit(),
                        validator: (val) {
                          if (val == null || val.trim().length < 6) {
                            return 'Kata sandi minimal 6 karakter';
                          }
                          return null;
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.gutterXl,
                vertical: AppSpacing.gutterMd,
              ),
              decoration: const BoxDecoration(
                color: AppColors.surfaceContainerLow,
                border: Border(
                  top: BorderSide(color: AppColors.outlineVariant),
                ),
              ),
              child: Wrap(
                alignment: WrapAlignment.end,
                spacing: AppSpacing.gutterSm,
                runSpacing: AppSpacing.gutterSm,
                children: [
                  OutlinedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(0, 40),
                      backgroundColor: AppColors.surface,
                      side: const BorderSide(color: AppColors.outlineVariant),
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.gutterLg,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(
                          AppSpacing.radiusDefault,
                        ),
                      ),
                    ),
                    child: Text(
                      'Batal',
                      style: AppTypography.labelLg.copyWith(
                        color: AppColors.onSurface,
                      ),
                    ),
                  ),
                  ElevatedButton(
                    onPressed: _submit,
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(0, 40),
                      elevation: 0,
                      backgroundColor: AppColors.primary,
                      foregroundColor: AppColors.onPrimary,
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.gutterLg,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(
                          AppSpacing.radiusDefault,
                        ),
                      ),
                    ),
                    child: Text(
                      'Ganti Password',
                      style: AppTypography.labelLg.copyWith(
                        color: AppColors.onPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
