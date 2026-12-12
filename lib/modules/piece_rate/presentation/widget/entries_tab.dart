import 'package:flutter/material.dart';
import 'package:flutter_hris_app/core/components/app_bottom_sheet.dart';
import 'package:flutter_hris_app/core/components/app_date_picker_field.dart';
import 'package:flutter_hris_app/core/components/app_dropdown.dart';
import 'package:flutter_hris_app/core/components/app_empty_card.dart';
import 'package:flutter_hris_app/core/components/app_search_field.dart';
import 'package:flutter_hris_app/core/helper/date_range_helper.dart';
import 'package:flutter_hris_app/core/shared/pagination_footer.dart';
import 'package:flutter_hris_app/core/shared/responsive_builder.dart';
import 'package:flutter_hris_app/core/theme/app_colors.dart';
import 'package:flutter_hris_app/core/theme/app_spacing.dart';
import 'package:flutter_hris_app/modules/employee/domain/entity/employee.dart';
import 'package:flutter_hris_app/modules/employee/presentation/provider/employee_provider.dart';
import 'package:flutter_hris_app/modules/piece_rate/domain/entity/piece_rate_entry.dart';
import 'package:flutter_hris_app/modules/piece_rate/domain/entity/piece_rate_item.dart';
import 'package:flutter_hris_app/modules/piece_rate/presentation/provider/piece_rate_provider.dart';
import 'package:flutter_hris_app/modules/piece_rate/presentation/widget/piece_rate_empty_state.dart';
import 'package:flutter_hris_app/modules/piece_rate/presentation/widget/piece_rate_entry_card.dart';
import 'package:flutter_hris_app/modules/piece_rate/presentation/widget/piece_rate_entry_table.dart';
import 'package:flutter_hris_app/modules/piece_rate/presentation/widget/piece_rate_kpi_row.dart';
import 'package:flutter_hris_app/modules/piece_rate/presentation/widget/piece_rate_toolbar.dart';
import 'package:provider/provider.dart';

class EntriesTab extends StatefulWidget {
  final bool canManage;

  final ValueNotifier<DateTime?> startDateNotifier;
  final ValueNotifier<DateTime?> endDateNotifier;

  final TextEditingController entrySearchController;
  final Function(String) onEntrySearch;

  final Function({DateTime? start, DateTime? end, required bool isStart})
  onManualDateChanged;

  final Function({PieceRateEntry? entry}) openEntryForm;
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
    required this.openEntryForm,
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
        const PieceRateKpiRow(),
        const SizedBox(height: AppSpacing.gutterMd),
        _buildMobileToolbar(),
        const SizedBox(height: AppSpacing.gutterLg),
        _buildEntriesList(isMobile: true),
      ],
    );
  }

  Widget _buildMobileToolbar() {
    return Row(
      children: [
        Expanded(
          child: AppSearchField(
            controller: widget.entrySearchController,
            hintText: 'Cari catatan borongan...',
            onChanged: widget.onEntrySearch,
          ),
        ),
        const SizedBox(width: AppSpacing.gutterMd),
        Material(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppSpacing.radiusDefault),
          child: InkWell(
            onTap: _showFilterBottomSheet,
            borderRadius: BorderRadius.circular(AppSpacing.radiusDefault),
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.gutterMd,
              ),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(AppSpacing.radiusDefault),
                border: Border.all(color: AppColors.outlineVariant, width: 1.1),
              ),
              child: const Center(
                child: Icon(Icons.filter_alt_outlined, size: 18),
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ============================================================
  // MOBILE FILTER BOTTOM SHEET
  // ============================================================

  void _showFilterBottomSheet() {
    final employees = context.read<EmployeeProvider>().activeEmployeeOptions;

    final items = _provider.activeItemOptions;

    // Ambil nilai filter yang sedang aktif.
    DateTime tempStartDate =
        widget.startDateNotifier.value ?? DateRangeHelper.startDate;

    DateTime tempEndDate =
        widget.endDateNotifier.value ?? DateRangeHelper.endDate;

    String tempEmployeeId = _provider.entryEmployeeId ?? '';
    String tempItemId = _provider.entryItemId ?? '';

    AppBottomSheet.show(
      context: context,
      title: 'Filter Catatan Borongan',
      content: StatefulBuilder(
        builder: (context, setModalState) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              // Tanggal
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
                      style: Theme.of(context).textTheme.bodyMedium,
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

              // Karyawan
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

              // Item borongan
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

              // Tombol Reset dan Terapkan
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
                        _applyMobileFilters(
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

  void _applyMobileFilters({
    required DateTime startDate,
    required DateTime endDate,
    required String employeeId,
    required String itemId,
  }) {
    // Perbarui notifier utama setelah tombol Terapkan ditekan.
    widget.startDateNotifier.value = startDate;
    widget.endDateNotifier.value = endDate;

    // Satu request untuk seluruh perubahan filter.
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
  // TABLET / DESKTOP VIEW
  // ============================================================

  Widget _buildWebView({required bool isDesktop}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const PieceRateKpiRow(),
        const SizedBox(height: AppSpacing.gutterXl),
        _buildEntriesToolbar(),
        const SizedBox(height: AppSpacing.gutterXl),
        _buildEntriesList(isMobile: false),
      ],
    );
  }

  Widget _buildEntriesToolbar() {
    return ListenableBuilder(
      listenable: Listenable.merge([
        widget.startDateNotifier,
        widget.endDateNotifier,
      ]),
      builder: (context, child) {
        return Selector<PieceRateProvider, (String?, String?)>(
          selector: (_, provider) =>
              (provider.entryEmployeeId, provider.entryItemId),
          builder: (_, filters, _) {
            return Selector<EmployeeProvider, List<Employee>>(
              selector: (_, provider) => provider.activeEmployeeOptions,
              builder: (_, employees, _) {
                return Selector<PieceRateProvider, List<PieceRateItem>>(
                  selector: (_, provider) => provider.activeItemOptions,
                  builder: (_, items, _) {
                    return PieceRateEntriesToolbar(
                      searchController: widget.entrySearchController,
                      onSearchChanged: widget.onEntrySearch,

                      // Employee filter
                      employeeOptions: employees,
                      employeeId: filters.$1,
                      onEmployeeChanged: (value) {
                        _provider.getEntries(
                          page: 1,
                          employeeId: value,
                          clearEmployee: value == null,
                        );
                      },

                      // Item filter
                      itemOptions: items,
                      itemId: filters.$2,
                      onItemChanged: (value) {
                        _provider.getEntries(
                          page: 1,
                          itemId: value,
                          clearItem: value == null,
                        );
                      },

                      // Date filter
                      startDate: widget.startDateNotifier.value,
                      endDate: widget.endDateNotifier.value,
                      onStartDateChanged: (value) {
                        widget.onManualDateChanged(start: value, isStart: true);
                      },
                      onEndDateChanged: (value) {
                        widget.onManualDateChanged(end: value, isStart: false);
                      },
                    );
                  },
                );
              },
            );
          },
        );
      },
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
            onAction: widget.canManage ? () => widget.openEntryForm() : null,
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
                  ? () => widget.openEntryForm(entry: entry)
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
                ? (entry) => widget.openEntryForm(entry: entry)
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
