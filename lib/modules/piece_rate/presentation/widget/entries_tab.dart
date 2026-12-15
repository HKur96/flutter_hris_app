import 'package:flutter/material.dart';
import 'package:flutter_hris_app/core/components/app_bottom_sheet.dart';
import 'package:flutter_hris_app/core/components/app_date_picker_field.dart';
import 'package:flutter_hris_app/core/components/app_dropdown.dart';
import 'package:flutter_hris_app/core/components/app_empty_card.dart';
import 'package:flutter_hris_app/core/components/app_search_field.dart';
import 'package:flutter_hris_app/core/helper/date_range_helper.dart';
import 'package:flutter_hris_app/core/shared/pagination_footer.dart';
import 'package:flutter_hris_app/core/shared/builder/responsive_builder.dart';
import 'package:flutter_hris_app/core/theme/app_colors.dart';
import 'package:flutter_hris_app/core/theme/app_spacing.dart';
import 'package:flutter_hris_app/core/theme/app_typography.dart';
import 'package:flutter_hris_app/modules/employee/presentation/provider/employee_provider.dart';
import 'package:flutter_hris_app/modules/piece_rate/domain/entity/piece_rate_entry.dart';
import 'package:flutter_hris_app/modules/piece_rate/presentation/provider/piece_rate_provider.dart';
import 'package:flutter_hris_app/modules/piece_rate/presentation/widget/piece_rate_empty_state.dart';
import 'package:flutter_hris_app/modules/piece_rate/presentation/widget/piece_rate_entry_card.dart';
import 'package:flutter_hris_app/modules/piece_rate/presentation/widget/piece_rate_entry_table.dart';
import 'package:flutter_hris_app/modules/piece_rate/presentation/widget/piece_rate_kpi_row.dart';
import 'package:provider/provider.dart';

class EntriesTab extends StatefulWidget {
  final bool canManage;

  final ValueNotifier<DateTime?> startDateNotifier;
  final ValueNotifier<DateTime?> endDateNotifier;

  final TextEditingController entrySearchController;
  final Function(String) onEntrySearch;

  final Function({DateTime? start, DateTime? end, required bool isStart})
  onManualDateChanged;

  final Function() openBulkInputDialog;
  final Function({PieceRateEntry? entry}) onEditEntryForm;
  final Function(PieceRateEntry entry) confirmDeleteEntry;

  const EntriesTab({
    super.key,
    required this.canManage,
    required this.startDateNotifier,
    required this.endDateNotifier,
    required this.entrySearchController,
    required this.onEntrySearch,
    required this.onManualDateChanged,
    required this.confirmDeleteEntry,
    required this.openBulkInputDialog,
    required this.onEditEntryForm,
  });

  @override
  State<EntriesTab> createState() => _EntriesTabState();
}

class _EntriesTabState extends State<EntriesTab> {
  PieceRateProvider get _provider => context.read<PieceRateProvider>();

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      final provider = context.read<PieceRateProvider>();

      if (!provider.hasLoadedEntries && !provider.isLoadingEntries) {
        provider.getEntries(
          page: 1,
          startDate:
              widget.startDateNotifier.value ?? DateRangeHelper.startDate,
          endDate: widget.endDateNotifier.value ?? DateRangeHelper.endDate,
        );
      }

      final employeeProvider = context.read<EmployeeProvider>();

      if (!employeeProvider.hasLoadedEmployeeOptions &&
          !employeeProvider.isLoadingEmployeeOptions) {
        employeeProvider.getActiveEmployeeOptions();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return ResponsiveBuilder(
      mobile: _buildMobileView(),
      tablet: _buildWebView(isDesktop: false),
      desktop: _buildWebView(isDesktop: true),
    );
  }

  // ============================================================
  // MOBILE VIEW
  // ============================================================

  Widget _buildMobileView() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _EntriesFilterBar(
          isMobile: true,
          startDateNotifier: widget.startDateNotifier,
          endDateNotifier: widget.endDateNotifier,
          searchController: widget.entrySearchController,
          onSearchChanged: widget.onEntrySearch,
          onApply: _applyFilters,
        ),
        const SizedBox(height: AppSpacing.gutterLg),
        const PieceRateKpiRow(),
        const SizedBox(height: AppSpacing.gutterLg),
        _buildEntriesList(isMobile: true),
      ],
    );
  }

  // ============================================================
  // TABLET / DESKTOP VIEW
  // ============================================================

  Widget _buildWebView({required bool isDesktop}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _EntriesFilterBar(
          isDesktop: isDesktop,
          startDateNotifier: widget.startDateNotifier,
          endDateNotifier: widget.endDateNotifier,
          searchController: widget.entrySearchController,
          onSearchChanged: widget.onEntrySearch,
          onApply: _applyFilters,
        ),
        const SizedBox(height: AppSpacing.gutterXl),
        const PieceRateKpiRow(),
        const SizedBox(height: AppSpacing.gutterXl),
        _buildEntriesList(isMobile: false),
      ],
    );
  }

  // ============================================================
  // APPLY FILTERS
  // ============================================================

  void _applyFilters({
    required DateTime startDate,
    required DateTime endDate,
    required String employeeId,
    required String itemId,
  }) {
    widget.startDateNotifier.value = startDate;
    widget.endDateNotifier.value = endDate;

    _provider.getEntries(
      page: 1,
      startDate: startDate,
      endDate: endDate,
      employeeId: employeeId.isEmpty ? null : employeeId,
      itemId: itemId.isEmpty ? null : itemId,
      clearEmployee: employeeId.isEmpty,
      clearItem: itemId.isEmpty,
    );
  }

  // ============================================================
  // CONTENT STATE
  // ============================================================

  Widget _buildEntriesList({required bool isMobile}) {
    return Consumer<PieceRateProvider>(
      builder: (_, provider, _) {
        final entries = provider.entries;

        if (provider.isLoadingEntries && entries.isEmpty) {
          return const EmployeeLoadingCard();
        }

        if (provider.entriesError != null && entries.isEmpty) {
          return AppEmptyCard(
            message: provider.entriesError!,
            actionLabel: 'Coba Lagi',
            onAction: () => provider.refreshEntries(),
          );
        }

        if (provider.hasLoadedEntries && entries.isEmpty) {
          return PieceRateEmptyState(
            icon: Icons.inventory_2_outlined,
            title: 'Belum ada catatan hasil borongan',
            subtitle: 'Catat hasil produksi harian karyawan atau gunakan Input Massal untuk beberapa karyawan sekaligus.',
            actionLabel: widget.canManage ? 'Catat Hasil Pertama' : null,
            onAction: widget.canManage
                ? () => widget.openBulkInputDialog()
                : null,
          );
        }

        if (isMobile) {
          return _buildEntriesMobileList(provider);
        }

        return _buildEntriesWebTable(provider);
      },
    );
  }

  // ============================================================
  // MOBILE LIST
  // ============================================================

  Widget _buildEntriesMobileList(PieceRateProvider provider) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ...provider.entries.map(
          (entry) => Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.gutterMd),
            child: PieceRateEntryCard(
              entry: entry,
              canManage: widget.canManage,
              onEdit: widget.canManage
                  ? () => widget.onEditEntryForm(entry: entry)
                  : null,
              onDelete: widget.canManage
                  ? () => widget.confirmDeleteEntry(entry)
                  : null,
            ),
          ),
        ),
        MobileInfinitePaginationFooter(
          isLoadingMore: provider.isLoadingMoreEntries,
          hasMore: provider.hasMoreEntries,
          visibleCount: provider.entries.length,
          totalCount: provider.entryTotal,
          loadingText: 'Memuat catatan...',
          onLoadMore: provider.loadMoreEntries,
        ),
      ],
    );
  }

  // ============================================================
  // TABLET / DESKTOP TABLE
  // ============================================================

  Widget _buildEntriesWebTable(PieceRateProvider provider) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusDefault),
        border: Border.all(color: AppColors.outlineVariant),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PieceRateEntryTable(
            entries: provider.entries,
            canManage: widget.canManage,
            onEdit: widget.canManage
                ? (entry) => widget.onEditEntryForm(entry: entry)
                : null,
            onDelete: widget.canManage ? widget.confirmDeleteEntry : null,
          ),
          WebPaginationFooter(
            currentPage: provider.entryCurrentPage,
            totalPages: provider.entryTotalPages,
            visibleCount: provider.entries.length,
            totalCount: provider.entryTotal,
            limit: provider.entryLimit,
            isLoading: provider.isLoadingEntries,
            hasPreviousPage: provider.hasEntryPreviousPage,
            hasNextPage: provider.hasEntryNextPage,
            onPreviousPage: provider.previousEntryPage,
            onNextPage: provider.nextEntryPage,
            onGoToPage: provider.goToEntryPage,
          ),
        ],
      ),
    );
  }
}

// ============================================================
// ENTRIES FILTER BAR
// Mengikuti pola _RosterFilterBar
// ============================================================

class _EntriesFilterBar extends StatelessWidget {
  final ValueNotifier<DateTime?> startDateNotifier;
  final ValueNotifier<DateTime?> endDateNotifier;

  final TextEditingController searchController;
  final ValueChanged<String> onSearchChanged;

  final bool isDesktop;
  final bool isMobile;

  final Function({
    required DateTime startDate,
    required DateTime endDate,
    required String employeeId,
    required String itemId,
  })
  onApply;

  const _EntriesFilterBar({
    required this.startDateNotifier,
    required this.endDateNotifier,
    required this.searchController,
    required this.onSearchChanged,
    required this.onApply,
    this.isDesktop = false,
    this.isMobile = false,
  });

  @override
  Widget build(BuildContext context) {
    if (isMobile) {
      return IntrinsicHeight(
        child: Row(
          children: [
            Expanded(child: _buildSearchBar()),
            const SizedBox(width: AppSpacing.gutterMd),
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

    return Container(
      padding: const EdgeInsets.all(AppSpacing.gutterMd),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(color: AppColors.outlineVariant),
      ),
      child: isDesktop
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildSearchBar(),
                const SizedBox(height: AppSpacing.gutterMd),
                Row(
                  children: [
                    Expanded(flex: 5, child: _buildDateRangePicker()),
                    const SizedBox(width: AppSpacing.gutterMd),
                    Expanded(flex: 4, child: _buildEmployeePicker(context)),
                    const SizedBox(width: AppSpacing.gutterMd),
                    Expanded(flex: 3, child: _buildItemPicker(context)),
                  ],
                ),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildSearchBar(),
                const SizedBox(height: AppSpacing.gutterMd),
                _buildDateRangePicker(),
                const SizedBox(height: AppSpacing.gutterMd),
                Row(
                  children: [
                    Expanded(flex: 5, child: _buildEmployeePicker(context)),
                    const SizedBox(width: AppSpacing.gutterMd),
                    Expanded(flex: 4, child: _buildItemPicker(context)),
                  ],
                ),
              ],
            ),
    );
  }

  // ============================================================
  // SEARCH
  // ============================================================

  Widget _buildSearchBar() {
    return AppSearchField(
      controller: searchController,
      hintText: 'Cari catatan borongan...',
      onChanged: onSearchChanged,
    );
  }

  // ============================================================
  // DATE RANGE
  // Tablet/Desktop: perubahan langsung diterapkan.
  // ============================================================

  Widget _buildDateRangePicker() {
    return Row(
      children: [
        Expanded(
          child: AppDatePickerField(
            date: startDateNotifier.value ?? DateRangeHelper.startDate,
            semanticsLabel: 'Tanggal mulai',
            onDateSelected: (picked) {
              _applyCurrentFilters(startDate: picked);
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.gutterSm),
          child: Text(
            '–',
            style: AppTypography.bodyMd.copyWith(
              color: AppColors.onSurfaceVariant,
            ),
          ),
        ),
        Expanded(
          child: AppDatePickerField(
            date: endDateNotifier.value ?? DateRangeHelper.endDate,
            semanticsLabel: 'Tanggal akhir',
            onDateSelected: (picked) {
              _applyCurrentFilters(endDate: picked);
            },
          ),
        ),
      ],
    );
  }

  // ============================================================
  // EMPLOYEE PICKER
  // ============================================================

  Widget _buildEmployeePicker(BuildContext context) {
    final employees = context.watch<EmployeeProvider>().activeEmployeeOptions;

    final provider = context.read<PieceRateProvider>();
    final selectedEmployeeId = provider.entryEmployeeId;

    final value = employees.any((employee) => employee.id == selectedEmployeeId)
        ? selectedEmployeeId ?? ''
        : '';

    return AppFilterDropdown<String>(
      value: value,
      items: [
        const DropdownMenuItem(value: '', child: Text('Karyawan: Semua')),
        ...employees.map(
          (employee) => DropdownMenuItem(
            value: employee.id,
            child: Text(employee.displayWithNIK),
          ),
        ),
      ],
      onChanged: (value) {
        _applyCurrentFilters(employeeId: value ?? '');
      },
    );
  }

  // ============================================================
  // ITEM PICKER
  // ============================================================

  Widget _buildItemPicker(BuildContext context) {
    final items = context.watch<PieceRateProvider>().activeItemOptions;

    final provider = context.read<PieceRateProvider>();
    final selectedItemId = provider.entryItemId;

    final value = items.any((item) => item.id == selectedItemId)
        ? selectedItemId ?? ''
        : '';

    return AppFilterDropdown<String>(
      value: value,
      items: [
        const DropdownMenuItem(value: '', child: Text('Item: Semua')),
        ...items.map(
          (item) => DropdownMenuItem(value: item.id, child: Text(item.name)),
        ),
      ],
      onChanged: (value) {
        _applyCurrentFilters(itemId: value ?? '');
      },
    );
  }

  // ============================================================
  // APPLY CURRENT FILTERS
  // ============================================================

  void _applyCurrentFilters({
    DateTime? startDate,
    DateTime? endDate,
    String? employeeId,
    String? itemId,
  }) {
    final provider = _currentProvider;

    onApply(
      startDate:
          startDate ?? startDateNotifier.value ?? DateRangeHelper.startDate,
      endDate: endDate ?? endDateNotifier.value ?? DateRangeHelper.endDate,
      employeeId: employeeId ?? provider.entryEmployeeId ?? '',
      itemId: itemId ?? provider.entryItemId ?? '',
    );
  }

  PieceRateProvider get _currentProvider {
    throw UnimplementedError('Provider harus diambil melalui BuildContext.');
  }

  // ============================================================
  // MOBILE FILTER BOTTOM SHEET
  // ============================================================

  void _showFilterBottomSheet(BuildContext context) {
    final employees = context.read<EmployeeProvider>().activeEmployeeOptions;

    final items = context.read<PieceRateProvider>().activeItemOptions;

    final provider = context.read<PieceRateProvider>();

    // Temporary filter values.
    DateTime tempStartDate =
        startDateNotifier.value ?? DateRangeHelper.startDate;

    DateTime tempEndDate = endDateNotifier.value ?? DateRangeHelper.endDate;

    String tempEmployeeId = provider.entryEmployeeId ?? '';
    String tempItemId = provider.entryItemId ?? '';

    AppBottomSheet.show(
      context: context,
      title: 'Filter Catatan Borongan',
      content: StatefulBuilder(
        builder: (context, setModalState) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Expanded(
                    child: AppDatePickerField(
                      date: tempStartDate,
                      semanticsLabel: 'Tanggal mulai',
                      onDateSelected: (picked) {
                        setModalState(() {
                          tempStartDate = picked;
                        });
                      },
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.gutterSm,
                    ),
                    child: Text(
                      '–',
                      style: AppTypography.bodyMd.copyWith(
                        color: AppColors.onSurfaceVariant,
                      ),
                    ),
                  ),
                  Expanded(
                    child: AppDatePickerField(
                      date: tempEndDate,
                      semanticsLabel: 'Tanggal akhir',
                      onDateSelected: (picked) {
                        setModalState(() {
                          tempEndDate = picked;
                        });
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.gutterMd),

              // Employee filter.
              AppFilterDropdown<String>(
                value:
                    employees.any((employee) => employee.id == tempEmployeeId)
                    ? tempEmployeeId
                    : '',
                items: [
                  DropdownMenuItem(
                    value: '',
                    child: Text('Semua Karyawan (${employees.length})'),
                  ),
                  ...employees.map(
                    (employee) => DropdownMenuItem(
                      value: employee.id,
                      child: Text(employee.displayWithNIK),
                    ),
                  ),
                ],
                onChanged: (value) {
                  setModalState(() {
                    tempEmployeeId = value ?? '';
                  });
                },
              ),
              const SizedBox(height: AppSpacing.gutterMd),

              // Item filter.
              AppFilterDropdown<String>(
                value: items.any((item) => item.id == tempItemId)
                    ? tempItemId
                    : '',
                items: [
                  DropdownMenuItem(
                    value: '',
                    child: Text('Semua Item (${items.length})'),
                  ),
                  ...items.map(
                    (item) => DropdownMenuItem(
                      value: item.id,
                      child: Text(item.name),
                    ),
                  ),
                ],
                onChanged: (value) {
                  setModalState(() {
                    tempItemId = value ?? '';
                  });
                },
              ),
              const SizedBox(height: AppSpacing.gutterLg),

              // Reset dan Terapkan.
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        setModalState(() {
                          tempStartDate = DateRangeHelper.startDate;
                          tempEndDate = DateRangeHelper.endDate;
                          tempEmployeeId = '';
                          tempItemId = '';
                        });
                      },
                      child: const Text('Reset'),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.gutterMd),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        onApply(
                          startDate: tempStartDate,
                          endDate: tempEndDate,
                          employeeId: tempEmployeeId,
                          itemId: tempItemId,
                        );

                        Navigator.pop(context);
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
