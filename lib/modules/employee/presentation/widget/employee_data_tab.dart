import 'package:flutter/material.dart';
import 'package:flutter_hris_app/core/components/app_primary_button.dart';
import 'package:flutter_hris_app/core/components/components.dart';
import 'package:flutter_hris_app/core/config/enum.dart';
import 'package:flutter_hris_app/core/config/global.dart';
import 'package:flutter_hris_app/core/shared/pagination_footer.dart';
import 'package:flutter_hris_app/core/shared/builder/responsive_builder.dart';
import 'package:flutter_hris_app/core/utils/currency_formatter.dart';
import 'package:flutter_hris_app/core/utils/date_formatter.dart';
import 'package:flutter_hris_app/core/utils/debouncer.dart';
import 'package:flutter_hris_app/modules/employee/domain/entity/employee.dart';
import 'package:flutter_hris_app/modules/employee/domain/entity/employee_record.dart';
import 'package:flutter_hris_app/modules/employee/presentation/provider/employee_provider.dart';
import 'package:flutter_hris_app/modules/employee/presentation/screen/employee_detail_screen.dart';
import 'package:flutter_hris_app/modules/employee/presentation/screen/employee_form_screen.dart';
import 'package:flutter_hris_app/modules/employee/presentation/widget/employee_detail_sections.dart';
import 'package:flutter_hris_app/modules/employee/presentation/widget/employee_form_sections.dart';
import 'package:flutter_hris_app/modules/employee/presentation/widget/employee_status_badges.dart';
import 'package:provider/provider.dart';

/// Panel tab "Data Karyawan" yang responsif:
/// - **Mobile**: Kartu karyawan dengan infinite scroll.
/// - **Tablet & Desktop**: DataTable dengan pagination per halaman.
class EmployeeDataTab extends StatefulWidget {
  final bool canManage;

  const EmployeeDataTab({super.key, required this.canManage});

  @override
  State<EmployeeDataTab> createState() => _EmployeeDataTabState();
}

class _EmployeeDataTabState extends State<EmployeeDataTab> {
  final Debouncer _debouncer = Debouncer();
  final _searchController = TextEditingController();

  final ValueNotifier<String> _selectedDepartment = ValueNotifier('');
  final ValueNotifier<String> _selectedStatus = ValueNotifier('');
  final ValueNotifier<CompensationType?> _selectedCompensation = ValueNotifier(
    null,
  );

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final provider = context.read<EmployeeProvider>();
      if (!provider.hasLoadedEmployees && !provider.isLoadingEmployees) {
        provider.getEmployees(page: 1);
      }
    });
  }

  @override
  void dispose() {
    _debouncer.dispose();
    _searchController.dispose();
    _selectedDepartment.dispose();
    _selectedStatus.dispose();
    _selectedCompensation.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ResponsiveBuilder(
      mobile: _buildMobileView(),
      tablet: _buildWebView(isDesktop: false),
      desktop: _buildWebView(isDesktop: true),
    );
  }

  Widget _buildMobileView() {
    return Consumer<EmployeeProvider>(
      builder: (context, provider, _) {
        return ListenableBuilder(
          listenable: Listenable.merge([
            _selectedCompensation,
            _selectedDepartment,
            _selectedStatus,
          ]),
          builder: (context, value) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _EmployeeDataFilterBar(
                  isMobile: true,
                  searchController: _searchController,
                  onSearchChanged: _onSearchChanged,
                  selectedDepartment: _selectedDepartment.value,
                  selectedStatus: _selectedStatus.value,
                  selectedCompensationType: _selectedCompensation.value,
                  onApplyFilters: _onApplyFilters,
                ),
                const SizedBox(height: AppSpacing.gutterMd),
                if (provider.isLoadingEmployees && provider.employees.isEmpty)
                  const EmployeeLoadingCard()
                else if (provider.employees.isEmpty)
                  _buildEmptyState()
                else ...[
                  for (var i = 0; i < provider.employees.length; i++) ...[
                    _EmployeeMobileCard(
                      employee: provider.employees[i],
                      onTap: () => _onViewDetail(provider.employees[i]),
                    ),
                    if (i < provider.employees.length - 1)
                      const SizedBox(height: AppSpacing.gutterMd),
                  ],
                  const SizedBox(height: AppSpacing.gutterMd),
                  MobileInfinitePaginationFooter(
                    isLoadingMore: provider.isLoadingMoreEmployees,
                    hasMore: provider.hasMoreEmployees,
                    visibleCount: provider.employees.length,
                    totalCount: provider.totalEmployees,
                    loadingText: 'Memuat karyawan berikutnya...',
                    onLoadMore: provider.loadMoreEmployees,
                  ),
                ],
              ],
            );
          },
        );
      },
    );
  }

  Widget _buildWebView({required bool isDesktop}) {
    return Consumer<EmployeeProvider>(
      builder: (context, provider, _) {
        return ListenableBuilder(
          listenable: Listenable.merge([
            _selectedDepartment,
            _selectedCompensation,
            _selectedStatus,
          ]),
          builder: (context, value) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _EmployeeDataFilterBar(
                  isDesktop: isDesktop,
                  searchController: _searchController,
                  onSearchChanged: _onSearchChanged,
                  selectedDepartment: _selectedDepartment.value,
                  selectedStatus: _selectedStatus.value,
                  selectedCompensationType: _selectedCompensation.value,
                  onApplyFilters: _onApplyFilters,
                ),
                const SizedBox(height: AppSpacing.gutterLg),
                if (provider.isLoadingEmployees && provider.employees.isEmpty)
                  const EmployeeLoadingCard()
                else if (provider.employees.isEmpty)
                  _buildEmptyState()
                else
                  _buildWebTableCard(provider, provider.employees),
              ],
            );
          },
        );
      },
    );
  }

  Widget _buildWebTableCard(
    EmployeeProvider provider,
    List<Employee> employees,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(color: AppColors.outlineVariant),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (provider.isLoadingEmployees)
            const LinearProgressIndicator(
              minHeight: 2,
              color: AppColors.primary,
              backgroundColor: AppColors.primaryTint,
            ),
          LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: ConstrainedBox(
                  constraints: BoxConstraints(minWidth: constraints.maxWidth),
                  child: DataTable(
                    clipBehavior: Clip.antiAlias,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                    ),
                    headingRowColor: WidgetStateProperty.all(
                      AppColors.surfaceContainerLow,
                    ),
                    headingRowHeight: 44,
                    dataRowMinHeight: 68,
                    dataRowMaxHeight: 76,
                    dividerThickness: 1,
                    horizontalMargin: AppSpacing.gutterLg,
                    columnSpacing: AppSpacing.gutterMd,
                    columns: [
                      DataColumn(
                        label: Text('Karyawan', style: AppTypography.labelSm),
                      ),
                      DataColumn(
                        label: Text('NIK', style: AppTypography.labelSm),
                      ),
                      DataColumn(
                        label: Text(
                          'Jabatan & Dept',
                          style: AppTypography.labelSm,
                        ),
                      ),
                      DataColumn(
                        label: Text(
                          'Sistem Penggajian',
                          style: AppTypography.labelSm,
                        ),
                      ),
                      DataColumn(
                        label: Text('Status', style: AppTypography.labelSm),
                      ),
                      DataColumn(
                        numeric: true,
                        label: Text('Aksi', style: AppTypography.labelSm),
                      ),
                    ],
                    rows: employees.map((emp) {
                      final isEmpActive = emp.isActive;
                      final primaryTextColor = isEmpActive
                          ? AppColors.onSurface
                          : AppColors.onSurfaceVariant;
                      final hasAccount = emp.hasUser;
                      final salaryLabel =
                          emp.compensationType == CompensationType.performance
                          ? 'Berdasarkan Hasil'
                          : CurrencyFormatter.format(emp.baseSalary.toDouble());

                      return DataRow(
                        cells: [
                          DataCell(
                            Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  emp.name,
                                  style: AppTypography.labelLg.copyWith(
                                    color: primaryTextColor,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  emp.email,
                                  style: AppTypography.labelSm.copyWith(
                                    color: AppColors.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          DataCell(
                            Text(
                              emp.nik,
                              style: AppTypography.monoSm.copyWith(
                                color: primaryTextColor,
                              ),
                            ),
                          ),
                          DataCell(
                            Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  emp.position,
                                  style: AppTypography.labelLg.copyWith(
                                    color: primaryTextColor,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  emp.department,
                                  style: AppTypography.labelSm.copyWith(
                                    color: AppColors.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          DataCell(
                            Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                EmployeePillBadge.compensation(
                                  emp.compensationType,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  salaryLabel,
                                  style: AppTypography.labelSm.copyWith(
                                    color:
                                        emp.compensationType ==
                                            CompensationType.performance
                                        ? AppColors.onSurfaceVariant
                                        : primaryTextColor,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          DataCell(
                            Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                EmployeePillBadge.activeStatus(
                                  isActive: isEmpActive,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  hasAccount
                                      ? (isEmpActive
                                            ? 'Akun Aktif'
                                            : 'Akun Nonaktif')
                                      : 'Belum Ada Akun',
                                  style: AppTypography.labelSm.copyWith(
                                    color: !hasAccount
                                        ? AppColors.statusWarning
                                        : AppColors.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          DataCell(
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                TextButton(
                                  onPressed: () => _onViewDetail(emp),
                                  style: TextButton.styleFrom(
                                    foregroundColor: AppColors.onSurface,
                                    minimumSize: const Size(0, 32),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: AppSpacing.gutterSm,
                                    ),
                                  ),
                                  child: Text(
                                    'Detail',
                                    style: AppTypography.labelSm.copyWith(
                                      color: AppColors.onSurface,
                                    ),
                                  ),
                                ),
                                if (widget.canManage) ...[
                                  TextButton(
                                    onPressed: () => _onEditEmployee(emp),
                                    style: TextButton.styleFrom(
                                      foregroundColor: AppColors.primary,
                                      minimumSize: const Size(0, 32),
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: AppSpacing.gutterSm,
                                      ),
                                    ),
                                    child: Text(
                                      'Edit',
                                      style: AppTypography.labelSm.copyWith(
                                        color: AppColors.primary,
                                      ),
                                    ),
                                  ),
                                  if (!hasAccount)
                                    TextButton(
                                      onPressed: () => _onCreateAccount(emp),
                                      style: TextButton.styleFrom(
                                        foregroundColor: AppColors.primary,
                                        minimumSize: const Size(0, 32),
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: AppSpacing.gutterSm,
                                        ),
                                      ),
                                      child: Text(
                                        'Buat Akun',
                                        style: AppTypography.labelSm.copyWith(
                                          color: AppColors.primary,
                                        ),
                                      ),
                                    ),
                                  TextButton(
                                    onPressed: () => _onDeactivateEmployee(emp),
                                    style: TextButton.styleFrom(
                                      foregroundColor: AppColors.error,
                                      minimumSize: const Size(0, 32),
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: AppSpacing.gutterSm,
                                      ),
                                    ),
                                    child: Text(
                                      'Nonaktifkan',
                                      style: AppTypography.labelSm.copyWith(
                                        color: AppColors.error,
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ],
                      );
                    }).toList(),
                  ),
                ),
              );
            },
          ),
          WebPaginationFooter(
            currentPage: provider.currentPage,
            totalPages: provider.totalPages,
            visibleCount: employees.length,
            totalCount: provider.totalEmployees,
            limit: provider.limit,
            isLoading: provider.isLoadingEmployees,
            hasPreviousPage: provider.hasPreviousPage,
            hasNextPage: provider.hasNextPage,
            onPreviousPage: (p) => provider.previousPage(),
            onNextPage: (p) => provider.nextPage(),
            onGoToPage: provider.goToPage,
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.section),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(color: AppColors.outlineVariant),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 360),
            child: Column(
              children: [
                Text(
                  'Belum ada data karyawan',
                  textAlign: TextAlign.center,
                  style: AppTypography.titleMd,
                ),
                const SizedBox(height: AppSpacing.gutterXs),
                Text(
                  'Tambahkan data karyawan pertama untuk mulai mengelola presensi, upah borongan, dan penggajian.',
                  textAlign: TextAlign.center,
                  style: AppTypography.bodyMd.copyWith(
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          if (widget.canManage) ...[
            const SizedBox(height: AppSpacing.gutterMd),
            AppPrimaryButton(
              label: 'Tambah Karyawan',
              onPressed: _onAddEmployee,
            ),
          ],
        ],
      ),
    );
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

  void _onSearchChanged(String value) {
    if (!mounted) return;
    _debouncer.run(() {
      context.read<EmployeeProvider>().getEmployees(keyword: value, page: 1);
    });
  }

  void _onViewDetail(Employee emp) async {
    await showEmployeeDetail(context, emp: emp, canManage: widget.canManage);
  }

  void _onEditEmployee(Employee emp) async {
    final provider = context.read<EmployeeProvider>();
    final existingNiks = provider.employees
        .where((e) => e.id != emp.id)
        .map((e) => e.nik)
        .toSet();
    final result = await showEmployeeForm(
      context,
      initialEmployee: _toEmployeeRecord(emp),
      existingNiks: existingNiks,
    );
    if (!mounted || result == null) return;

    final updated = result.employee;
    await provider.getEmployees(page: provider.currentPage);
    if (!mounted) return;
    showMessage(context, 'Data ${updated.name} berhasil diperbarui');
  }

  void _onDeactivateEmployee(Employee emp) async {
    final confirmed = await showEmployeeDeactivateConfirmationDialog(
      context,
      employee: emp,
    );
    if (!mounted || !confirmed) return;

    final (message, deactivated) = await context
        .read<EmployeeProvider>()
        .deactivateEmployee(emp);

    if (!mounted) return;
    if (!deactivated) {
      showMessage(context, message ?? 'Gagal mengubah status karyawan');
      return;
    }

    showMessage(
      context,
      !emp.isActive
          ? 'Karyawan ${emp.name} diaktifkan kembali'
          : 'Karyawan ${emp.name} dinonaktifkan',
    );
  }

  void _onCreateAccount(Employee emp) async {
    final form = await showCreateUserForm(context);
    if (form == null || !mounted) {
      return;
    }

    final created = await context.read<EmployeeProvider>().createUser(
      email: emp.email,
      password: form.initialPassword,
      role: form.accountRole,
      employeeId: emp.id,
      isExistingEmployee: true,
    );
    if (!mounted) return;
    showMessage(
      context,
      created
          ? 'Akun login untuk ${emp.name} berhasil dibuat'
          : 'Gagal membuat akun login untuk ${emp.name}',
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

  void _onApplyFilters({
    required CompensationType? compensationType,
    required String department,
    required String status,
  }) {
    _selectedCompensation.value = compensationType;
    _selectedDepartment.value = department;
    _selectedStatus.value = status;

    context.read<EmployeeProvider>().getEmployees(
      department: department,
      status: status,
      compensationType: compensationType,
      clearCompensationType: compensationType == null,
      page: 1,
    );
  }
}

class _EmployeeMobileCard extends StatelessWidget {
  final Employee employee;
  final VoidCallback onTap;

  const _EmployeeMobileCard({required this.employee, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final nameColor = employee.isActive
        ? AppColors.onSurface
        : AppColors.onSurfaceVariant;
    final salaryText = employee.compensationType == CompensationType.performance
        ? 'Upah Borongan'
        : CurrencyFormatter.format(employee.baseSalary.toDouble());

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.gutterLg),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
          border: Border.all(color: AppColors.outlineVariant),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        employee.name,
                        style: AppTypography.titleMd.copyWith(color: nameColor),
                      ),
                      const SizedBox(height: 2),
                      Text.rich(
                        TextSpan(
                          style: AppTypography.labelSm.copyWith(
                            color: AppColors.onSurfaceVariant,
                          ),
                          children: [
                            TextSpan(
                              text:
                                  '${employee.position} · ${employee.department} · ',
                            ),
                            TextSpan(
                              text: employee.nik,
                              style: AppTypography.monoSm.copyWith(
                                color: nameColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.gutterSm),
                EmployeePillBadge.activeStatus(isActive: employee.isActive),
              ],
            ),
            const SizedBox(height: AppSpacing.gutterMd),
            Container(
              padding: const EdgeInsets.only(top: AppSpacing.gutterSm),
              decoration: const BoxDecoration(
                border: Border(
                  top: BorderSide(color: AppColors.outlineVariant),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  EmployeePillBadge.compensation(employee.compensationType),
                  const SizedBox(width: AppSpacing.gutterSm),
                  Flexible(
                    child: Text(
                      salaryText,
                      overflow: TextOverflow.ellipsis,
                      style:
                          employee.compensationType ==
                              CompensationType.performance
                          ? AppTypography.labelSm.copyWith(
                              color: AppColors.onSurfaceVariant,
                            )
                          : AppTypography.labelLg.copyWith(color: nameColor),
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

class _EmployeeDataFilterBar extends StatelessWidget {
  final TextEditingController searchController;
  final ValueChanged<String> onSearchChanged;

  final String selectedDepartment;
  final String selectedStatus;
  final CompensationType? selectedCompensationType;

  final void Function({
    required String department,
    required String status,
    required CompensationType? compensationType,
  })
  onApplyFilters;

  final bool isDesktop;
  final bool isMobile;

  const _EmployeeDataFilterBar({
    this.isDesktop = false,
    this.isMobile = false,
    required this.searchController,
    required this.onSearchChanged,
    required this.selectedDepartment,
    required this.selectedStatus,
    required this.selectedCompensationType,
    required this.onApplyFilters,
  });

  @override
  Widget build(BuildContext context) {
    // ============================================================
    // MOBILE
    // ============================================================

    if (isMobile) {
      return IntrinsicHeight(
        child: Row(
          spacing: AppSpacing.gutterMd,
          children: [
            Expanded(child: _buildSearchBar()),
            Material(
              borderRadius: BorderRadius.circular(AppSpacing.radiusDefault),
              child: InkWell(
                onTap: () => _showFilterBottomSheet(context),
                borderRadius: BorderRadius.circular(AppSpacing.radiusDefault),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.gutterMd,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(
                      AppSpacing.radiusDefault,
                    ),
                    border: Border.all(
                      color: AppColors.outlineVariant,
                      width: 1.1,
                    ),
                  ),
                  child: const Center(
                    child: Icon(Icons.filter_alt_outlined, size: 18),
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    }

    // ============================================================
    // WEB / TABLET / DESKTOP
    // ============================================================

    return Container(
      padding: const EdgeInsets.all(AppSpacing.gutterMd),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(color: AppColors.outlineVariant),
      ),
      child: isDesktop
          ? Row(
              children: [
                Expanded(flex: 5, child: _buildSearchBar()),
                const SizedBox(width: AppSpacing.gutterMd),
                Expanded(flex: 2, child: _buildDeptDropdown()),
                const SizedBox(width: AppSpacing.gutterMd),
                Expanded(flex: 2, child: _buildStatusDropdown()),
                const SizedBox(width: AppSpacing.gutterMd),
                Expanded(flex: 3, child: _buildCompDropdown()),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildSearchBar(),
                const SizedBox(height: AppSpacing.gutterMd),
                Row(
                  children: [
                    Expanded(child: _buildDeptDropdown()),
                    const SizedBox(width: AppSpacing.gutterMd),
                    Expanded(child: _buildStatusDropdown()),
                    const SizedBox(width: AppSpacing.gutterMd),
                    Expanded(child: _buildCompDropdown()),
                  ],
                ),
              ],
            ),
    );
  }

  // ============================================================
  // SEARCH BAR
  // ============================================================

  Widget _buildSearchBar() {
    return AppSearchField(
      controller: searchController,
      hintText: 'Cari nama, NIK, atau email...',
      onChanged: onSearchChanged,
    );
  }

  // ============================================================
  // DEPARTMENT DROPDOWN
  // ============================================================

  Widget _buildDeptDropdown({
    String? value,
    ValueChanged<String?>? onChanged,
    bool useLocalValue = false,
  }) {
    return AppFilterDropdown<String>(
      value: value ?? selectedDepartment,
      items: const [
        DropdownMenuItem(value: '', child: Text('Dept: Semua')),
        DropdownMenuItem(value: 'Produksi', child: Text('Produksi')),
        DropdownMenuItem(value: 'Kasir', child: Text('Kasir')),
        DropdownMenuItem(value: 'Gudang', child: Text('Gudang')),
      ],
      onChanged: onChanged ?? _onWebDepartmentChanged,
    );
  }

  // ============================================================
  // STATUS DROPDOWN
  // ============================================================

  Widget _buildStatusDropdown({
    String? value,
    ValueChanged<String?>? onChanged,
    bool useLocalValue = false,
  }) {
    return AppFilterDropdown<String>(
      value: value ?? selectedStatus,
      items: const [
        DropdownMenuItem(value: '', child: Text('Status: Semua')),
        DropdownMenuItem(value: 'ACTIVE', child: Text('Aktif')),
        DropdownMenuItem(value: 'INACTIVE', child: Text('Non Aktif')),
      ],
      onChanged: onChanged ?? _onWebStatusChanged,
    );
  }

  // ============================================================
  // COMPENSATION DROPDOWN
  // ============================================================

  Widget _buildCompDropdown({
    CompensationType? value,
    ValueChanged<CompensationType?>? onChanged,
    bool useLocalValue = false,
  }) {
    return AppFilterDropdown<CompensationType?>(
      value: useLocalValue ? value : selectedCompensationType,
      items: const [
        DropdownMenuItem(value: null, child: Text('Penggajian: Semua')),
        DropdownMenuItem(value: CompensationType.fixed, child: Text('Tetap')),
        DropdownMenuItem(
          value: CompensationType.performance,
          child: Text('Borongan'),
        ),
        DropdownMenuItem(value: CompensationType.hybrid, child: Text('Hybrid')),
      ],
      onChanged: onChanged ?? _onWebCompensationChanged,
    );
  }

  // ============================================================
  // WEB FILTER HANDLERS
  // ============================================================

  void _onWebDepartmentChanged(String? value) {
    final newDepartment = value ?? '';

    if (newDepartment == selectedDepartment) return;

    onApplyFilters(
      department: newDepartment,
      status: selectedStatus,
      compensationType: selectedCompensationType,
    );
  }

  void _onWebStatusChanged(String? value) {
    final newStatus = value ?? '';

    if (newStatus == selectedStatus) return;

    onApplyFilters(
      department: selectedDepartment,
      status: newStatus,
      compensationType: selectedCompensationType,
    );
  }

  void _onWebCompensationChanged(CompensationType? value) {
    if (value == selectedCompensationType) return;

    onApplyFilters(
      department: selectedDepartment,
      status: selectedStatus,
      compensationType: value,
    );
  }

  // ============================================================
  // MOBILE FILTER BOTTOM SHEET
  // ============================================================

  void _showFilterBottomSheet(BuildContext context) {
    // Temporary state.
    // Tidak mengubah state parent sebelum Terapkan ditekan.

    String tempDepartment = selectedDepartment;
    String tempStatus = selectedStatus;

    CompensationType? tempCompensationType = selectedCompensationType;

    AppBottomSheet.show(
      context: context,
      title: 'Filter',
      content: StatefulBuilder(
        builder: (context, setModalState) {
          return Column(
            children: [
              // --------------------------------------------------
              // DEPARTMENT & STATUS
              // --------------------------------------------------

              Row(
                children: [
                  Expanded(
                    child: _buildDeptDropdown(
                      value: tempDepartment,
                      useLocalValue: true,
                      onChanged: (value) {
                        setModalState(() {
                          tempDepartment = value ?? '';
                        });
                      },
                    ),
                  ),
                  const SizedBox(width: AppSpacing.gutterMd),
                  Expanded(
                    child: _buildStatusDropdown(
                      value: tempStatus,
                      useLocalValue: true,
                      onChanged: (value) {
                        setModalState(() {
                          tempStatus = value ?? '';
                        });
                      },
                    ),
                  ),
                ],
              ),

              const SizedBox(height: AppSpacing.gutterMd),

              // --------------------------------------------------
              // COMPENSATION
              // --------------------------------------------------
              _buildCompDropdown(
                value: tempCompensationType,
                useLocalValue: true,
                onChanged: (value) {
                  setModalState(() {
                    tempCompensationType = value;
                  });
                },
              ),

              const SizedBox(height: AppSpacing.pageMargin),

              // --------------------------------------------------
              // APPLY BUTTON
              // --------------------------------------------------
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        final hasChanges =
                            tempDepartment != selectedDepartment ||
                            tempStatus != selectedStatus ||
                            tempCompensationType != selectedCompensationType;

                        if (hasChanges) {
                          onApplyFilters(
                            department: tempDepartment,
                            status: tempStatus,
                            compensationType: tempCompensationType,
                          );
                        }

                        Navigator.of(context).pop();
                      },
                      child: const Text('Terapkan'),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: AppSpacing.space20),
            ],
          );
        },
      ),
    );
  }
}
