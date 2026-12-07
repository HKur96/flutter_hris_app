import 'package:flutter/material.dart';
import 'package:flutter_hris_app/core/components/app_search_field.dart';
import 'package:flutter_hris_app/core/config/enum.dart';
import 'package:flutter_hris_app/core/shared/pagination_footer.dart';
import 'package:flutter_hris_app/core/shared/responsive_builder.dart';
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
  final ValueChanged<Role?> onRoleChanged;
  final ValueChanged<bool?> onAccountStatusChanged;
  final ValueChanged<EmployeeUser> onDeactivateAccount;
  final ValueChanged<EmployeeUser> onResetPassword;

  const EmployeeAccountsTab({
    super.key,
    required this.canManage,
    required this.searchController,
    required this.selectedRole,
    required this.selectedAccountActive,
    required this.onSearchChanged,
    required this.onRoleChanged,
    required this.onAccountStatusChanged,
    required this.onDeactivateAccount,
    required this.onResetPassword,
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
    final currentUser = context.select<AuthProvider, User?>((p) => p.user);

    return ResponsiveBuilder(
      mobile: _buildMobileView(currentUser),
      tablet: _buildWebView(isDesktop: false, currentUser: currentUser),
      desktop: _buildWebView(isDesktop: true, currentUser: currentUser),
    );
  }

  Widget _buildMobileView(User? currentUser) {
    return Consumer<EmployeeProvider>(
      builder: (context, provider, _) {
        final accounts = provider.accounts;
        final isAllSelected =
            widget.selectedAccountActive == null && widget.selectedRole == null;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppSearchField(
              controller: widget.searchController,
              hintText: 'Cari email, nama, atau NIK...',
              minHeight: 44,
              onChanged: widget.onSearchChanged,
            ),
            const SizedBox(height: AppSpacing.gutterSm),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.only(bottom: 4),
              child: Row(
                children: [
                  _buildMobileFilterChip(
                    label: 'Semua',
                    isSelected: isAllSelected,
                    onTap: () {
                      widget.onAccountStatusChanged(null);
                      widget.onRoleChanged(null);
                    },
                  ),
                  _buildMobileFilterChip(
                    label: 'Aktif',
                    isSelected: widget.selectedAccountActive == true,
                    onTap: () => widget.onAccountStatusChanged(
                      widget.selectedAccountActive == true ? null : true,
                    ),
                  ),
                  _buildMobileFilterChip(
                    label: 'Nonaktif',
                    isSelected: widget.selectedAccountActive == false,
                    onTap: () => widget.onAccountStatusChanged(
                      widget.selectedAccountActive == false ? null : false,
                    ),
                  ),
                  for (final role in Role.values)
                    _buildMobileFilterChip(
                      label: role.display,
                      isSelected: widget.selectedRole == role,
                      onTap: () => widget.onRoleChanged(
                        widget.selectedRole == role ? null : role,
                      ),
                    ),
                ],
              ),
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

  Widget _buildMobileFilterChip({
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.only(right: AppSpacing.gutterSm),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSpacing.radiusDefault),
        child: Container(
          constraints: const BoxConstraints(minHeight: 36),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.gutterMd,
            vertical: 8,
          ),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.primaryTint : AppColors.surface,
            borderRadius: BorderRadius.circular(AppSpacing.radiusDefault),
            border: Border.all(
              color: isSelected
                  ? AppColors.statusSuccessBorder
                  : AppColors.outlineVariant,
            ),
          ),
          child: Text(
            label,
            style: AppTypography.labelSm.copyWith(
              color: isSelected ? AppColors.primary : AppColors.onSurface,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildWebView({required bool isDesktop, required User? currentUser}) {
    final searchField = AppSearchField(
      controller: widget.searchController,
      hintText: 'Cari email, nama, atau NIK...',
      onChanged: widget.onSearchChanged,
    );

    final roleDropdown = EmployeeFilterDropdown<Role?>(
      value: widget.selectedRole,
      items: const [
        DropdownMenuItem(value: null, child: Text('Role: Semua')),
        DropdownMenuItem(value: Role.owner, child: Text('OWNER')),
        DropdownMenuItem(value: Role.admin, child: Text('ADMIN')),
        DropdownMenuItem(value: Role.manager, child: Text('MANAGER')),
        DropdownMenuItem(value: Role.employee, child: Text('EMPLOYEE')),
      ],
      onChanged: widget.onRoleChanged,
    );

    final statusDropdown = EmployeeFilterDropdown<bool?>(
      value: widget.selectedAccountActive,
      items: const [
        DropdownMenuItem(value: null, child: Text('Status: Semua')),
        DropdownMenuItem(value: true, child: Text('Aktif')),
        DropdownMenuItem(value: false, child: Text('Nonaktif')),
      ],
      onChanged: widget.onAccountStatusChanged,
    );

    return Consumer<EmployeeProvider>(
      builder: (context, provider, _) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.all(AppSpacing.gutterMd),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                border: Border.all(color: AppColors.outlineVariant),
              ),
              child: isDesktop
                  ? Row(
                      children: [
                        Expanded(flex: 6, child: searchField),
                        const SizedBox(width: AppSpacing.gutterMd),
                        Expanded(flex: 3, child: roleDropdown),
                        const SizedBox(width: AppSpacing.gutterMd),
                        Expanded(flex: 3, child: statusDropdown),
                      ],
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        searchField,
                        const SizedBox(height: AppSpacing.gutterMd),
                        Row(
                          children: [
                            Expanded(child: roleDropdown),
                            const SizedBox(width: AppSpacing.gutterMd),
                            Expanded(child: statusDropdown),
                          ],
                        ),
                      ],
                    ),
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
