import 'package:flutter/material.dart';
import 'package:flutter_hris_app/core/config/enum.dart';
import 'package:flutter_hris_app/core/config/extension.dart';
import 'package:flutter_hris_app/core/shared/builder/responsive_builder.dart';
import 'package:flutter_hris_app/core/theme/app_theme.dart';
import 'package:flutter_hris_app/core/utils/date_formatter.dart';
import 'package:flutter_hris_app/modules/auth/domain/entity/user.dart';
import 'package:flutter_hris_app/modules/auth/presentation/provider/auth_provider.dart';
import 'package:flutter_hris_app/modules/employee/domain/entity/employee.dart';
import 'package:flutter_hris_app/modules/employee/domain/entity/employee_record.dart';
import 'package:flutter_hris_app/modules/employee/presentation/provider/employee_provider.dart';
import 'package:flutter_hris_app/modules/employee/presentation/screen/employee_form_screen.dart';
import 'package:flutter_hris_app/modules/employee/presentation/widget/employee_detail_sections.dart';
import 'package:flutter_hris_app/modules/employee/presentation/widget/employee_form_sections.dart';
import 'package:provider/provider.dart';

Future<void> showEmployeeDetail(
  BuildContext context, {
  required bool canManage,
  required Employee emp,
}) async {
  if (context.isMobile) {
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) =>
            EmployeeDetailScreen(employee: emp, canManage: canManage),
      ),
    );
    return;
  }

  return showDialog(
    context: context,
    builder: (dialogContext) => EmployeeDetailView(
      canManage: canManage,
      employee: emp,
      onBack: () => Navigator.of(dialogContext).pop(),
    ),
  );
}

/// Halaman standalone Detail Karyawan & Status Akun (dipakai oleh `Navigator.push` pada Mobile).
class EmployeeDetailScreen extends StatelessWidget {
  final Employee employee;
  final bool canManage;

  const EmployeeDetailScreen({
    super.key,
    required this.employee,
    this.canManage = true,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surfaceContainerLow,
      body: SafeArea(
        child: EmployeeDetailView(
          employee: employee,
          canManage: canManage,
          onBack: () => Navigator.of(context).maybePop(),
        ),
      ),
    );
  }
}

/// Tampilan Detail Karyawan & Status Akun yang adaptif sesuai desain Stitch:
/// - **Mobile (`< 600px`)**: Contextual Detail Top Bar + single-column cards + danger CTA bawah.
/// - **Tablet / Web (`>= 600px`)**: Breadcrumb kembali + Edit Data bar + 2-column grid (8:4).
class EmployeeDetailView extends StatefulWidget {
  final Employee employee;
  final bool canManage;
  final VoidCallback onBack;

  const EmployeeDetailView({
    super.key,
    required this.employee,
    this.canManage = true,
    required this.onBack,
  });

  @override
  State<EmployeeDetailView> createState() => _EmployeeDetailViewState();
}

class _EmployeeDetailViewState extends State<EmployeeDetailView> {
  late Employee _employee;

  @override
  void initState() {
    super.initState();
    _employee = widget.employee;
  }

  @override
  void didUpdateWidget(covariant EmployeeDetailView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.employee != widget.employee) {
      _employee = widget.employee;
    }
  }

  bool _isSelfAccount(User? currentUser) {
    if (currentUser == null) return false;
    if (_employee.userId != null && _employee.userId == currentUser.id) {
      return true;
    }
    return currentUser.email.toLowerCase() == _employee.email.toLowerCase();
  }

  EmployeeRecord _toEmployeeRecord(Employee emp) {
    return EmployeeRecord(
      id: emp.id,
      name: emp.name,
      email: emp.email,
      phone: emp.phone,
      nik: emp.nik,
      position: emp.position,
      department: emp.department,
      joinDate: DateFormatter.dateTimeToString(emp.joinDate, 'dd MMMM yyyy'),
      compensationType: emp.compensationType,
      baseSalary: emp.compensationType == CompensationType.performance
          ? null
          : emp.baseSalary.toDouble(),
      isActive: emp.isActive,
      hasLoginAccount: emp.hasUser,
      accountActive: emp.hasUser && emp.isActive,
      userId: emp.userId,
      role: emp.role,
    );
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _handleEditData() async {
    final provider = context.read<EmployeeProvider>();
    final existingNiks = provider.employees.map((e) => e.nik).toSet();
    final result = await showEmployeeForm(
      context,
      initialEmployee: _toEmployeeRecord(_employee),
      existingNiks: existingNiks,
    );
    if (!mounted || result == null) return;

    final updated = result.employee;
    setState(() {
      _employee = Employee(
        id: _employee.id,
        nik: updated.nik,
        name: updated.name,
        email: updated.email,
        phone: updated.phone,
        department: updated.department,
        position: updated.position,
        joinDate: DateTime.tryParse(updated.joinDate) ?? _employee.joinDate,
        status: updated.isActive
            ? EmploymentStatus.active
            : EmploymentStatus.inactive,
        baseSalary: (updated.baseSalary ?? 0).toInt(),
        compensationType: updated.compensationType,
        createdAt: _employee.createdAt,
        updatedAt: DateTime.now(),
        hasUser: _employee.hasUser,
        userId: _employee.userId,
        role: updated.role,
      );
    });
    await provider.getEmployees(page: provider.currentPage);
    if (!mounted) return;
    _showMessage('Data ${updated.name} berhasil diperbarui');
  }

  Future<void> _handleToggleEmployeeStatus() async {
    final confirmed = await showEmployeeDeactivateConfirmationDialog(
      context,
      employee: _employee,
    );
    if (!mounted || !confirmed) return;

    final willBeActive = !_employee.isActive;
    setState(() {
      _employee = Employee(
        id: _employee.id,
        nik: _employee.nik,
        name: _employee.name,
        email: _employee.email,
        phone: _employee.phone,
        department: _employee.department,
        position: _employee.position,
        joinDate: _employee.joinDate,
        status: willBeActive
            ? EmploymentStatus.active
            : EmploymentStatus.inactive,
        baseSalary: _employee.baseSalary,
        compensationType: _employee.compensationType,
        createdAt: _employee.createdAt,
        updatedAt: DateTime.now(),
        hasUser: _employee.hasUser,
        userId: _employee.userId,
        role: _employee.role,
      );
    });

    final (message, deactivated) = await context
        .read<EmployeeProvider>()
        .deactivateEmployee(_employee);

    if (message != null && !deactivated) {
      _showMessage(message);
    }

    _showMessage(
      willBeActive
          ? 'Karyawan ${_employee.name} diaktifkan kembali'
          : 'Karyawan ${_employee.name} dinonaktifkan',
    );
  }

  Future<void> _handleCreateAccount() async {
    final form = await showCreateUserForm(context);
    if (form == null || !mounted) {
      return;
    }

    final created = await context.read<EmployeeProvider>().createUser(
      email: _employee.email,
      employeeId: _employee.id,
      password: form.initialPassword,
      role: form.accountRole,
      isExistingEmployee: true,
    );
    if (!mounted) return;
    if (created) {
      setState(() {
        _employee = _employee.copyWith(
          hasUser: true,
          updatedAt: DateTime.now(),
        );
      });
      _showMessage('Akun login untuk ${_employee.name} berhasil dibuat');
    } else {
      _showMessage('Gagal membuat akun login untuk ${_employee.name}');
    }
  }

  Future<void> _handleToggleAccountStatus() async {
    final wasActive = _employee.isActive;
    final (message, deactivated) = await context
        .read<EmployeeProvider>()
        .deactivateUser(_employee.userId, wasActive);
    if (!mounted) return;
    if (message != null && !deactivated) {
      _showMessage(message);
      return;
    }

    setState(() {
      _employee = _employee.copyWith(
        status: wasActive ? EmploymentStatus.inactive : EmploymentStatus.active,
        updatedAt: DateTime.now(),
      );
    });
    _showMessage(
      wasActive
          ? 'Akun ${_employee.email} dinonaktifkan'
          : 'Akun ${_employee.email} diaktifkan',
    );
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = context.select<AuthProvider, User?>((p) => p.user);

    final isSelf = _isSelfAccount(currentUser);

    return ResponsiveBuilder(
      mobile: _buildMobileLayout(isSelf: isSelf),
      tablet: _buildWebLayout(isSelf: isSelf),
      desktop: _buildWebLayout(isSelf: isSelf),
    );
  }

  Widget _buildMobileLayout({required bool isSelf}) {
    return Column(
      children: [
        _buildMobileTopBar(),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.gutterLg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                EmployeeProfileDetailCard(employee: _employee, isMobile: true),
                const SizedBox(height: AppSpacing.gutterLg),
                EmployeeCompensationDetailCard(
                  employee: _employee,
                  isMobile: true,
                ),
                const SizedBox(height: AppSpacing.gutterLg),
                EmployeeAccessAccountCard(
                  employee: _employee,
                  isSelf: isSelf,
                  canManage: widget.canManage,
                  isMobile: true,
                  onCreateAccount: _handleCreateAccount,
                  onEditOrResetAccount: () => _handleEditData(),
                  onToggleAccountStatus: () => _handleToggleAccountStatus(),
                ),
                if (widget.canManage) ...[
                  const SizedBox(height: AppSpacing.gutterLg),
                  OutlinedButton(
                    onPressed: _handleToggleEmployeeStatus,
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 44),
                      backgroundColor: AppColors.surface,
                      side: BorderSide(
                        color: _employee.isActive
                            ? AppColors.statusDangerBorder
                            : AppColors.statusSuccessBorder,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(
                          AppSpacing.radiusDefault,
                        ),
                      ),
                    ),
                    child: Text(
                      _employee.isActive
                          ? 'Nonaktifkan Karyawan'
                          : 'Aktifkan Karyawan',
                      style: AppTypography.labelLg.copyWith(
                        color: _employee.isActive
                            ? AppColors.error
                            : AppColors.primary,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMobileTopBar() {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.gutterLg,
        vertical: AppSpacing.gutterMd,
      ),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(bottom: BorderSide(color: AppColors.outlineVariant)),
      ),
      child: Row(
        children: [
          IconButton(
            onPressed: widget.onBack,
            tooltip: 'Kembali ke karyawan',
            constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
            padding: EdgeInsets.zero,
            icon: const Icon(
              Icons.arrow_back,
              size: 20,
              color: AppColors.onSurface,
            ),
          ),
          const SizedBox(width: AppSpacing.gutterSm),
          Expanded(
            child: Text(
              'Detail Karyawan',
              style: AppTypography.titleMd,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (widget.canManage)
            TextButton(
              onPressed: () => _handleEditData(),
              style: TextButton.styleFrom(
                foregroundColor: AppColors.primary,
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.gutterSm,
                ),
              ),
              child: Text(
                'Edit Data',
                style: AppTypography.labelLg.copyWith(color: AppColors.primary),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildWebLayout({required bool isSelf}) {
    final leftColumn = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        EmployeeProfileDetailCard(employee: _employee, isMobile: false),
        const SizedBox(height: AppSpacing.gutterXl),
        EmployeeCompensationDetailCard(employee: _employee, isMobile: false),
      ],
    );

    final rightColumn = EmployeeAccessAccountCard(
      employee: _employee,
      isSelf: isSelf,
      canManage: widget.canManage,
      isMobile: false,
      onCreateAccount: _handleCreateAccount,
      onEditOrResetAccount: () => _handleEditData(),
      onToggleAccountStatus: () => _handleToggleAccountStatus(),
    );

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.gutterXl),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1200),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildWebActionBar(),
              const SizedBox(height: AppSpacing.gutterXl),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 8, child: leftColumn),
                  const SizedBox(width: AppSpacing.gutterXl),
                  Expanded(flex: 4, child: rightColumn),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildWebActionBar() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        TextButton.icon(
          onPressed: widget.onBack,
          style: TextButton.styleFrom(
            foregroundColor: AppColors.onSurfaceVariant,
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.gutterXs,
              vertical: AppSpacing.gutterSm,
            ),
          ),
          icon: const Icon(Icons.arrow_back, size: 18),
          label: Text(
            'Kembali ke Karyawan',
            style: AppTypography.labelLg.copyWith(
              color: AppColors.onSurfaceVariant,
            ),
          ),
        ),
        if (widget.canManage)
          ElevatedButton.icon(
            onPressed: () => _handleEditData(),
            icon: const Icon(Icons.edit, size: 18),
            label: Text(
              'Edit Data',
              style: AppTypography.labelLg.copyWith(color: AppColors.onPrimary),
            ),
            style: ButtonStyle(
              backgroundColor: WidgetStateProperty.all(AppColors.primary),
              foregroundColor: WidgetStateProperty.all(AppColors.onPrimary),
              elevation: WidgetStateProperty.all(0),
              padding: WidgetStateProperty.all(
                const EdgeInsets.symmetric(
                  horizontal: AppSpacing.gutterLg,
                  vertical: AppSpacing.gutterSm,
                ),
              ),
              shape: WidgetStateProperty.all(
                RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppSpacing.radiusDefault),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
