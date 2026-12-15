import 'package:flutter/material.dart';
import 'package:flutter_hris_app/core/components/app_bottom_sheet.dart';
import 'package:flutter_hris_app/core/components/app_dropdown.dart';
import 'package:flutter_hris_app/core/components/app_search_field.dart';
import 'package:flutter_hris_app/core/config/enum.dart';
import 'package:flutter_hris_app/core/shared/pagination_footer.dart';
import 'package:flutter_hris_app/core/shared/builder/responsive_builder.dart';
import 'package:flutter_hris_app/core/theme/app_theme.dart';
import 'package:flutter_hris_app/modules/auth/domain/entity/user.dart';
import 'package:flutter_hris_app/modules/auth/presentation/provider/auth_provider.dart';
import 'package:flutter_hris_app/modules/employee/domain/entity/employee_user.dart';
import 'package:flutter_hris_app/modules/employee/presentation/provider/employee_provider.dart';
import 'package:flutter_hris_app/modules/employee/presentation/widget/employee_status_badges.dart';
import 'package:provider/provider.dart';

/// Panel tab "Akun Login" yang responsif:
/// - **Mobile**: Kartu akun dengan pencarian, filter chip, dan infinite scroll.
/// - **Tablet & Desktop**: DataTable dengan filter dropdown dan pagination per halaman.
class EmployeeAccountsTab extends StatefulWidget {
  final bool canManage;
  final TextEditingController searchController;
  final Role? selectedRole;
  final bool? selectedAccountActive;
  final ValueChanged<String> onSearchChanged;
  final ValueChanged<EmployeeUser> onDeactivateAccount;
  final ValueChanged<EmployeeUser> onResetPassword;
  final Function({required Role? role, required bool? isActive})
  onApplyFilter;

  const EmployeeAccountsTab({
    super.key,
    required this.canManage,
    required this.searchController,
    required this.selectedRole,
    required this.selectedAccountActive,
    required this.onSearchChanged,
    required this.onDeactivateAccount,
    required this.onResetPassword,
    required this.onApplyFilter,
  });

  @override
  State<EmployeeAccountsTab> createState() => _EmployeeAccountsTabState();
}

class _EmployeeAccountsTabState extends State<EmployeeAccountsTab> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final provider = context.read<EmployeeProvider>();
      if (!provider.hasLoadedAccounts && !provider.isLoadingAccounts) {
        final status = widget.selectedAccountActive == null
            ? null
            : (widget.selectedAccountActive! ? 'active' : 'inactive');
        provider.getUsers(
          keyword: widget.searchController.text,
          role: widget.selectedRole,
          clearRole: widget.selectedRole == null,
          status: status,
          clearStatus: status == null,
          page: 1,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Selector<AuthProvider, User?>(
      selector: (_, p) => p.user,
      builder: (context, currentUser, _) {
        return ResponsiveBuilder(
          mobile: _buildMobileView(currentUser),
          tablet: _buildWebView(isDesktop: false, currentUser: currentUser),
          desktop: _buildWebView(isDesktop: true, currentUser: currentUser),
        );
      },
    );
  }

  Widget _buildMobileView(User? currentUser) {
    return Consumer<EmployeeProvider>(
      builder: (context, provider, _) {
        final accounts = provider.accounts;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _EmployeeFilterBar(
              isMobile: true,
              searchController: widget.searchController,
              onSearchChanged: widget.onSearchChanged,
              selectedRole: widget.selectedRole,
              selectedAccountActive: widget.selectedAccountActive,
              onApplyFilter: widget.onApplyFilter,
            ),
            const SizedBox(height: AppSpacing.gutterMd),
            if (provider.isLoadingAccounts && accounts.isEmpty)
              const EmployeeLoadingCard()
            else if (accounts.isEmpty)
              _buildEmptyState()
            else ...[
              for (var i = 0; i < accounts.length; i++) ...[
                _AccountMobileCard(
                  currentUser: currentUser,
                  account: accounts[i],
                  isSelf: currentUser?.isCurrentUser(accounts[i]) == true,
                  canManage: widget.canManage,
                  onToggleStatus: () => widget.onDeactivateAccount(accounts[i]),
                  onResetPassword: widget.onResetPassword,
                ),
                if (i < accounts.length - 1)
                  const SizedBox(height: AppSpacing.gutterMd),
              ],
              const SizedBox(height: AppSpacing.gutterMd),
              MobileInfinitePaginationFooter(
                isLoadingMore: provider.isLoadingMoreAccounts,
                hasMore: provider.hasMoreAccounts,
                visibleCount: accounts.length,
                totalCount: provider.totalAccounts,
                loadingText: 'Memuat akun berikutnya...',
                onLoadMore: provider.loadMoreUsers,
              ),
            ],
          ],
        );
      },
    );
  }

  Widget _buildWebView({required bool isDesktop, required User? currentUser}) {
    return Consumer<EmployeeProvider>(
      builder: (context, provider, _) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _EmployeeFilterBar(
              isDesktop: isDesktop,
              searchController: widget.searchController,
              onSearchChanged: widget.onSearchChanged,
              selectedRole: widget.selectedRole,
              selectedAccountActive: widget.selectedAccountActive,
              onApplyFilter: widget.onApplyFilter,
            ),
            const SizedBox(height: AppSpacing.gutterLg),
            if (provider.isLoadingAccounts && provider.accounts.isEmpty)
              const EmployeeLoadingCard()
            else if (provider.accounts.isEmpty)
              _buildEmptyState()
            else
              _buildWebTableCard(provider, currentUser),
          ],
        );
      },
    );
  }

  Widget _buildWebTableCard(EmployeeProvider provider, User? currentUser) {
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
          if (provider.isLoadingAccounts)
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
                    dataRowMinHeight: 60,
                    dataRowMaxHeight: 68,
                    dividerThickness: 1,
                    horizontalMargin: AppSpacing.gutterLg,
                    columnSpacing: AppSpacing.gutterXl,
                    columns: [
                      DataColumn(
                        label: Text('Email Akun', style: AppTypography.labelSm),
                      ),
                      DataColumn(
                        label: Text('Role', style: AppTypography.labelSm),
                      ),
                      DataColumn(
                        label: Text('Status', style: AppTypography.labelSm),
                      ),
                      DataColumn(
                        numeric: true,
                        label: Text('Aksi', style: AppTypography.labelSm),
                      ),
                    ],
                    rows: provider.accounts.map((acc) {
                      return DataRow(
                        cells: [
                          DataCell(
                            Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      acc.email,
                                      style: AppTypography.labelLg,
                                    ),
                                    if (currentUser?.isCurrentUser(acc) ==
                                        true) ...[
                                      const SizedBox(
                                        width: AppSpacing.gutterSm,
                                      ),
                                      const EmployeePillBadge(
                                        label: 'Akun Anda',
                                        tone: EmployeePillTone.neutral,
                                      ),
                                    ],
                                  ],
                                ),
                                if ((acc.name != null &&
                                        acc.name!.isNotEmpty) ||
                                    (acc.nik != null && acc.nik!.isNotEmpty))
                                  Text.rich(
                                    TextSpan(
                                      style: AppTypography.labelSm.copyWith(
                                        color: AppColors.onSurfaceVariant,
                                      ),
                                      children: [
                                        if (acc.name != null &&
                                            acc.name!.isNotEmpty)
                                          TextSpan(text: acc.name),
                                        if (acc.name != null &&
                                            acc.name!.isNotEmpty &&
                                            acc.nik != null &&
                                            acc.nik!.isNotEmpty)
                                          const TextSpan(text: ' · '),
                                        if (acc.nik!.isNotEmpty)
                                          TextSpan(
                                            text: acc.nik,
                                            style: AppTypography.monoSm
                                                .copyWith(
                                                  color: AppColors.onSurface,
                                                ),
                                          ),
                                      ],
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          DataCell(EmployeePillBadge.role(acc.role)),
                          DataCell(
                            EmployeePillBadge.accountStatus(
                              isActive: acc.isActive,
                            ),
                          ),
                          DataCell(
                            currentUser?.canManageAccount(acc) != true
                                ? Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      TextButton(
                                        onPressed: () =>
                                            widget.onResetPassword(acc),
                                        style: TextButton.styleFrom(
                                          foregroundColor: AppColors.onSurface,
                                          minimumSize: const Size(0, 32),
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: AppSpacing.gutterSm,
                                          ),
                                        ),
                                        child: Text(
                                          'Reset Password',
                                          style: AppTypography.labelSm.copyWith(
                                            color: AppColors.onSurface,
                                          ),
                                        ),
                                      ),
                                      TextButton(
                                        onPressed: () =>
                                            widget.onDeactivateAccount(acc),
                                        style: TextButton.styleFrom(
                                          foregroundColor: AppColors.error,
                                          minimumSize: const Size(0, 32),
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: AppSpacing.gutterSm,
                                          ),
                                        ),
                                        child: Text(
                                          acc.isActive
                                              ? 'Nonaktifkan'
                                              : 'Aktifkan',
                                          style: AppTypography.labelSm.copyWith(
                                            color: AppColors.error,
                                          ),
                                        ),
                                      ),
                                    ],
                                  )
                                : const SizedBox.shrink(),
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
            currentPage: provider.accountsCurrentPage,
            totalPages: provider.totalAccountsPages,
            visibleCount: provider.accounts.length,
            totalCount: provider.totalAccounts,
            limit: provider.accountsLimit,
            isLoading: provider.isLoadingAccounts,
            hasPreviousPage: provider.hasPreviousAccountsPage,
            hasNextPage: provider.hasNextAccountsPage,
            onPreviousPage: (p) => provider.previousUsersPage(),
            onNextPage: (p) => provider.nextUsersPage(),
            onGoToPage: provider.goToUsersPage,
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
          Text(
            'Tidak ada akun login ditemukan',
            textAlign: TextAlign.center,
            style: AppTypography.titleMd,
          ),
          const SizedBox(height: AppSpacing.gutterXs),
          Text(
            'Ubah kata kunci pencarian atau filter role dan status akun.',
            textAlign: TextAlign.center,
            style: AppTypography.bodyMd.copyWith(
              color: AppColors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _AccountMobileCard extends StatelessWidget {
  final User? currentUser;
  final EmployeeUser account;
  final bool isSelf;
  final bool canManage;
  final VoidCallback onToggleStatus;
  final ValueChanged<EmployeeUser> onResetPassword;

  const _AccountMobileCard({
    required this.currentUser,
    required this.account,
    required this.isSelf,
    required this.canManage,
    required this.onToggleStatus,
    required this.onResetPassword,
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
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Wrap(
                  spacing: AppSpacing.gutterSm,
                  runSpacing: AppSpacing.gutterXs,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(account.email, style: AppTypography.labelLg),
                    if (isSelf)
                      const EmployeePillBadge(
                        label: 'Akun Anda',
                        tone: EmployeePillTone.neutral,
                      ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.gutterSm),
              EmployeePillBadge.role(account.role),
            ],
          ),
          if ((account.name != null && account.name!.isNotEmpty) ||
              (account.nik != null && account.nik!.isNotEmpty)) ...[
            const SizedBox(height: AppSpacing.gutterSm),
            Text.rich(
              TextSpan(
                style: AppTypography.labelSm.copyWith(
                  color: AppColors.onSurfaceVariant,
                ),
                children: [
                  if (account.name!.isNotEmpty) TextSpan(text: account.name),
                  if (account.name!.isNotEmpty && account.nik!.isNotEmpty)
                    const TextSpan(text: ' · '),
                  if (account.nik!.isNotEmpty)
                    TextSpan(
                      text: account.nik,
                      style: AppTypography.monoSm.copyWith(
                        color: AppColors.onSurface,
                      ),
                    ),
                ],
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.gutterMd),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              EmployeePillBadge.accountStatus(isActive: account.isActive),
              if (currentUser?.canManageAccount(account) != true) ...[
                const SizedBox(width: AppSpacing.gutterSm),
                Expanded(
                  child: Wrap(
                    alignment: WrapAlignment.end,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: AppSpacing.gutterXs,
                    runSpacing: AppSpacing.gutterXs,
                    children: [
                      TextButton(
                        onPressed: () => onResetPassword(account),
                        style: TextButton.styleFrom(
                          foregroundColor: AppColors.onSurface,
                          minimumSize: const Size(0, 32),
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.gutterSm,
                          ),
                        ),
                        child: Text(
                          'Reset Password',
                          style: AppTypography.labelSm.copyWith(
                            color: AppColors.onSurface,
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: onToggleStatus,
                        style: TextButton.styleFrom(
                          foregroundColor: AppColors.error,
                          minimumSize: const Size(0, 32),
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.gutterSm,
                          ),
                        ),
                        child: Text(
                          account.isActive ? 'Nonaktifkan' : 'Aktifkan',
                          style: AppTypography.labelSm.copyWith(
                            color: AppColors.error,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _EmployeeFilterBar extends StatefulWidget {
  final TextEditingController searchController;
  final ValueChanged<String> onSearchChanged;

  final Role? selectedRole;
  final bool? selectedAccountActive;

  final Function({required Role? role, required bool? isActive})
  onApplyFilter;

  final bool isDesktop;
  final bool isMobile;

  const _EmployeeFilterBar({
    required this.searchController,
    required this.onSearchChanged,
    required this.selectedRole,
    required this.selectedAccountActive,
    required this.onApplyFilter,
    this.isDesktop = false,
    this.isMobile = false,
  });

  @override
  State<_EmployeeFilterBar> createState() => _EmployeeFilterBarState();
}

class _EmployeeFilterBarState extends State<_EmployeeFilterBar> {
  @override
  Widget build(BuildContext context) {
    if (widget.isMobile) {
      return IntrinsicHeight(
        child: Row(
          spacing: AppSpacing.gutterMd,
          children: [
            Expanded(child: _buildSearchBar()),
            Material(
              borderRadius: BorderRadius.circular(AppSpacing.radiusDefault),
              child: InkWell(
                onTap: _showFilterBottomSheet,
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

    return Container(
      padding: const EdgeInsets.all(AppSpacing.gutterMd),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(color: AppColors.outlineVariant),
      ),
      child: widget.isDesktop
          ? Row(
              children: [
                Expanded(flex: 6, child: _buildSearchBar()),
                const SizedBox(width: AppSpacing.gutterMd),
                Expanded(
                  flex: 3,
                  child: _buildRoleDropdown(value: widget.selectedRole),
                ),
                const SizedBox(width: AppSpacing.gutterMd),
                Expanded(
                  flex: 3,
                  child: _buildStatusDropdown(
                    value: widget.selectedAccountActive,
                  ),
                ),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildSearchBar(),
                const SizedBox(height: AppSpacing.gutterMd),
                Row(
                  children: [
                    Expanded(
                      child: _buildRoleDropdown(value: widget.selectedRole),
                    ),
                    const SizedBox(width: AppSpacing.gutterMd),
                    Expanded(
                      child: _buildStatusDropdown(
                        value: widget.selectedAccountActive,
                      ),
                    ),
                  ],
                ),
              ],
            ),
    );
  }

  // ============================================================
  // FILTER BOTTOM SHEET
  // ============================================================

  void _showFilterBottomSheet() {
    Role? tempSelectedRole = widget.selectedRole;
    bool? tempSelectedAccountActive = widget.selectedAccountActive;

    AppBottomSheet.show(
      context: context,
      title: 'Filter',
      content: StatefulBuilder(
        builder: (context, setModalState) {
          return Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: _buildRoleDropdown(
                      value: tempSelectedRole,
                      onChanged: (value) {
                        setModalState(() {
                          tempSelectedRole = value;
                        });
                      },
                    ),
                  ),
                  const SizedBox(width: AppSpacing.gutterMd),
                  Expanded(
                    child: _buildStatusDropdown(
                      value: tempSelectedAccountActive,
                      onChanged: (value) {
                        setModalState(() {
                          tempSelectedAccountActive = value;
                        });
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.pageMargin),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        widget.onApplyFilter(
                          role: tempSelectedRole,
                          isActive: tempSelectedAccountActive,
                        );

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

  // ============================================================
  // SEARCH BAR
  // ============================================================

  Widget _buildSearchBar() {
    return AppSearchField(
      controller: widget.searchController,
      hintText: 'Cari email, nama, atau NIK...',
      onChanged: widget.onSearchChanged,
    );
  }

  // ============================================================
  // ROLE DROPDOWN
  // ============================================================

  Widget _buildRoleDropdown({
    required Role? value,
    ValueChanged<Role?>? onChanged,
  }) {
    return AppFilterDropdown<Role?>(
      value: value,
      items: [
        const DropdownMenuItem(value: null, child: Text('Role: Semua')),
        DropdownMenuItem(value: Role.owner, child: Text(Role.owner.display)),
        DropdownMenuItem(value: Role.admin, child: Text(Role.admin.display)),
        DropdownMenuItem(
          value: Role.manager,
          child: Text(Role.manager.display),
        ),
        DropdownMenuItem(
          value: Role.employee,
          child: Text(Role.employee.display),
        ),
      ],
      onChanged: (value) {
        widget.onApplyFilter(
          role: value,
          isActive: widget.selectedAccountActive,
        );
      },
    );
  }

  // ============================================================
  // ACCOUNT STATUS DROPDOWN
  // ============================================================

  Widget _buildStatusDropdown({
    required bool? value,
    ValueChanged<bool?>? onChanged,
  }) {
    return AppFilterDropdown<bool?>(
      value: value,
      items: const [
        DropdownMenuItem(value: null, child: Text('Status: Semua')),
        DropdownMenuItem(value: true, child: Text('Aktif')),
        DropdownMenuItem(value: false, child: Text('Nonaktif')),
      ],
      onChanged: (value) {
        widget.onApplyFilter(role: widget.selectedRole, isActive: value);
      },
    );
  }
}
