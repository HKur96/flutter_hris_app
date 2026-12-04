import 'package:flutter/material.dart';
import 'package:flutter_hris_app/core/components/app_primary_button.dart';
import 'package:flutter_hris_app/core/config/enum.dart';
import 'package:flutter_hris_app/core/shared/responsive_builder.dart';
import 'package:flutter_hris_app/core/theme/app_theme.dart';
import 'package:flutter_hris_app/core/utils/currency_formatter.dart';
import 'package:flutter_hris_app/modules/employee/domain/entity/employee.dart';
import 'package:flutter_hris_app/modules/employee/presentation/provider/employee_provider.dart';
import 'package:flutter_hris_app/modules/employee/presentation/widget/employee_pagination_footer.dart';
import 'package:flutter_hris_app/modules/employee/presentation/widget/employee_status_badges.dart';
import 'package:provider/provider.dart';

/// Panel tab "Data Karyawan" yang responsif:
/// - **Mobile**: Kartu karyawan dengan infinite scroll.
/// - **Tablet & Desktop**: DataTable dengan pagination per halaman.
class EmployeeDataTab extends StatefulWidget {
  final bool canManage;
  final TextEditingController searchController;
  final EmployeeMobileFilter mobileFilter;
  final String selectedDepartment;
  final String selectedStatus;
  final CompensationType? selectedCompensation;
  final ValueChanged<String> onSearchChanged;
  final ValueChanged<EmployeeMobileFilter> onMobileFilterChanged;
  final ValueChanged<String> onDepartmentChanged;
  final ValueChanged<String> onStatusChanged;
  final ValueChanged<CompensationType?> onCompensationChanged;
  final VoidCallback onAddEmployee;
  final ValueChanged<Employee> onViewDetail;
  final ValueChanged<Employee> onEditEmployee;
  final ValueChanged<Employee> onCreateAccount;
  final ValueChanged<Employee> onDeactivateEmployee;

  const EmployeeDataTab({
    super.key,
    required this.canManage,
    required this.searchController,
    required this.mobileFilter,
    required this.selectedDepartment,
    required this.selectedStatus,
    required this.selectedCompensation,
    required this.onSearchChanged,
    required this.onMobileFilterChanged,
    required this.onDepartmentChanged,
    required this.onStatusChanged,
    required this.onCompensationChanged,
    required this.onAddEmployee,
    required this.onViewDetail,
    required this.onEditEmployee,
    required this.onCreateAccount,
    required this.onDeactivateEmployee,
  });

  @override
  State<EmployeeDataTab> createState() => _EmployeeDataTabState();
}

class _EmployeeDataTabState extends State<EmployeeDataTab> {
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

  List<Employee> _applyLocalFilters(
    List<Employee> source, {
    required bool isMobile,
  }) {
    if (isMobile) {
      return source.where((emp) {
        switch (widget.mobileFilter) {
          case EmployeeMobileFilter.all:
            return true;
          case EmployeeMobileFilter.active:
            return emp.isActive;
          case EmployeeMobileFilter.fixed:
            return emp.compensationType == CompensationType.fixed;
          case EmployeeMobileFilter.performance:
            return emp.compensationType == CompensationType.performance;
          case EmployeeMobileFilter.hybrid:
            return emp.compensationType == CompensationType.hybrid;
        }
      }).toList();
    }

    if (widget.selectedCompensation == null) return source;
    return source
        .where((emp) => emp.compensationType == widget.selectedCompensation)
        .toList();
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
        final visibleEmployees = _applyLocalFilters(
          provider.employees,
          isMobile: true,
        );

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            EmployeeSearchField(
              controller: widget.searchController,
              hintText: 'Cari nama, NIK, atau email...',
              minHeight: 44,
              onChanged: widget.onSearchChanged,
            ),
            const SizedBox(height: AppSpacing.gutterSm),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.only(bottom: 4),
              child: Row(
                children: EmployeeMobileFilter.values.map((filter) {
                  final isSelected = widget.mobileFilter == filter;
                  final label = filter == EmployeeMobileFilter.all
                      ? '${filter.label} (${provider.totalEmployees})'
                      : filter.label;
                  return Padding(
                    padding: const EdgeInsets.only(right: AppSpacing.gutterSm),
                    child: InkWell(
                      onTap: () => widget.onMobileFilterChanged(filter),
                      borderRadius: BorderRadius.circular(
                        AppSpacing.radiusDefault,
                      ),
                      child: Container(
                        constraints: const BoxConstraints(minHeight: 36),
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.gutterMd,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? AppColors.primaryTint
                              : AppColors.surface,
                          borderRadius: BorderRadius.circular(
                            AppSpacing.radiusDefault,
                          ),
                          border: Border.all(
                            color: isSelected
                                ? AppColors.statusSuccessBorder
                                : AppColors.outlineVariant,
                          ),
                        ),
                        child: Text(
                          label,
                          style: AppTypography.labelSm.copyWith(
                            color: isSelected
                                ? AppColors.primary
                                : AppColors.onSurface,
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: AppSpacing.gutterMd),
            if (provider.isLoadingEmployees && provider.employees.isEmpty)
              const EmployeeLoadingCard()
            else if (visibleEmployees.isEmpty)
              _buildEmptyState()
            else ...[
              for (var i = 0; i < visibleEmployees.length; i++) ...[
                _EmployeeMobileCard(
                  employee: visibleEmployees[i],
                  onTap: () => widget.onViewDetail(visibleEmployees[i]),
                ),
                if (i < visibleEmployees.length - 1)
                  const SizedBox(height: AppSpacing.gutterMd),
              ],
              const SizedBox(height: AppSpacing.gutterMd),
              EmployeeMobileInfiniteFooter(
                isLoadingMore: provider.isLoadingMoreEmployees,
                hasMore: provider.hasMoreEmployees,
                visibleCount: visibleEmployees.length,
                totalCount: provider.totalEmployees,
                loadingText: 'Memuat karyawan berikutnya...',
                onLoadMore: provider.loadMoreEmployees,
              ),
            ],
          ],
        );
      },
    );
  }

  Widget _buildWebView({required bool isDesktop}) {
    return Consumer<EmployeeProvider>(
      builder: (context, provider, _) {
        final visibleEmployees = _applyLocalFilters(
          provider.employees,
          isMobile: false,
        );

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildWebFilterBar(isDesktop: isDesktop),
            const SizedBox(height: AppSpacing.gutterLg),
            if (provider.isLoadingEmployees && provider.employees.isEmpty)
              const EmployeeLoadingCard()
            else if (visibleEmployees.isEmpty)
              _buildEmptyState()
            else
              _buildWebTableCard(provider, visibleEmployees),
          ],
        );
      },
    );
  }

  Widget _buildWebFilterBar({required bool isDesktop}) {
    final searchField = EmployeeSearchField(
      controller: widget.searchController,
      hintText: 'Cari nama, NIK, atau email...',
      onChanged: widget.onSearchChanged,
    );

    final deptDropdown = EmployeeFilterDropdown<String>(
      value: widget.selectedDepartment,
      items: const [
        DropdownMenuItem(value: '', child: Text('Dept: Semua')),
        DropdownMenuItem(value: 'Produksi', child: Text('Produksi')),
        DropdownMenuItem(value: 'Kasir', child: Text('Kasir')),
        DropdownMenuItem(value: 'Gudang', child: Text('Gudang')),
      ],
      onChanged: (val) => widget.onDepartmentChanged(val ?? ''),
    );

    final statusDropdown = EmployeeFilterDropdown<String>(
      value: widget.selectedStatus,
      items: const [
        DropdownMenuItem(value: '', child: Text('Status: Semua')),
        DropdownMenuItem(value: 'ACTIVE', child: Text('ACTIVE')),
        DropdownMenuItem(value: 'INACTIVE', child: Text('INACTIVE')),
      ],
      onChanged: (val) => widget.onStatusChanged(val ?? ''),
    );

    final compDropdown = EmployeeFilterDropdown<CompensationType?>(
      value: widget.selectedCompensation,
      items: const [
        DropdownMenuItem(value: null, child: Text('Penggajian: Semua')),
        DropdownMenuItem(
          value: CompensationType.fixed,
          child: Text('Tetap (fixed)'),
        ),
        DropdownMenuItem(
          value: CompensationType.performance,
          child: Text('Borongan (performance)'),
        ),
        DropdownMenuItem(
          value: CompensationType.hybrid,
          child: Text('Hybrid (hybrid)'),
        ),
      ],
      onChanged: widget.onCompensationChanged,
    );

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
                Expanded(flex: 5, child: searchField),
                const SizedBox(width: AppSpacing.gutterMd),
                Expanded(flex: 2, child: deptDropdown),
                const SizedBox(width: AppSpacing.gutterMd),
                Expanded(flex: 2, child: statusDropdown),
                const SizedBox(width: AppSpacing.gutterMd),
                Expanded(flex: 3, child: compDropdown),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                searchField,
                const SizedBox(height: AppSpacing.gutterMd),
                Row(
                  children: [
                    Expanded(child: deptDropdown),
                    const SizedBox(width: AppSpacing.gutterMd),
                    Expanded(child: statusDropdown),
                    const SizedBox(width: AppSpacing.gutterMd),
                    Expanded(child: compDropdown),
                  ],
                ),
              ],
            ),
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
                                  onPressed: () => widget.onViewDetail(emp),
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
                                    onPressed: () => widget.onEditEmployee(emp),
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
                                      onPressed: () =>
                                          widget.onCreateAccount(emp),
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
                                    onPressed: () =>
                                        widget.onDeactivateEmployee(emp),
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
          EmployeeWebPaginationFooter(
            currentPage: provider.currentPage,
            totalPages: provider.totalPages,
            visibleCount: employees.length,
            totalCount: provider.totalEmployees,
            limit: provider.limit,
            isLoading: provider.isLoadingEmployees,
            hasPreviousPage: provider.hasPreviousPage,
            hasNextPage: provider.hasNextPage,
            onPreviousPage: provider.previousPage,
            onNextPage: provider.nextPage,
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
              onPressed: widget.onAddEmployee,
            ),
          ],
        ],
      ),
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
