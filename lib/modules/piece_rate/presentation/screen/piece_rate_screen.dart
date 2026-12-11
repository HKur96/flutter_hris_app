import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_hris_app/core/components/app_dialog.dart';
import 'package:flutter_hris_app/core/components/app_empty_card.dart';
import 'package:flutter_hris_app/core/components/app_primary_button.dart';
import 'package:flutter_hris_app/core/components/app_secondary_button.dart';
import 'package:flutter_hris_app/core/shared/responsive_builder.dart';
import 'package:flutter_hris_app/core/shared/pagination_footer.dart';
import 'package:flutter_hris_app/core/theme/app_theme.dart';
import 'package:flutter_hris_app/modules/employee/domain/entity/employee.dart';
import 'package:flutter_hris_app/modules/employee/presentation/provider/employee_provider.dart';
import 'package:flutter_hris_app/modules/piece_rate/domain/entity/piece_rate_enums.dart';
import 'package:flutter_hris_app/modules/piece_rate/domain/entity/piece_rate_entry.dart';
import 'package:flutter_hris_app/modules/piece_rate/domain/entity/piece_rate_item.dart';
import 'package:flutter_hris_app/modules/piece_rate/presentation/provider/piece_rate_provider.dart';
import 'package:flutter_hris_app/modules/piece_rate/presentation/widget/bulk_input_screen.dart';
import 'package:flutter_hris_app/modules/piece_rate/presentation/widget/piece_rate_delete_item_dialog.dart';
import 'package:flutter_hris_app/modules/piece_rate/presentation/widget/piece_rate_entry_card.dart';
import 'package:flutter_hris_app/modules/piece_rate/presentation/widget/piece_rate_entry_form_dialog.dart';
import 'package:flutter_hris_app/modules/piece_rate/presentation/widget/piece_rate_entry_table.dart';
import 'package:flutter_hris_app/modules/piece_rate/presentation/widget/piece_rate_item_card.dart';
import 'package:flutter_hris_app/modules/piece_rate/presentation/widget/piece_rate_item_form_dialog.dart';
import 'package:flutter_hris_app/modules/piece_rate/presentation/widget/piece_rate_item_table.dart';
import 'package:flutter_hris_app/modules/piece_rate/presentation/widget/piece_rate_kpi_row.dart';
import 'package:flutter_hris_app/modules/piece_rate/presentation/widget/piece_rate_toolbar.dart';
import 'package:provider/provider.dart';

/// Halaman standalone dengan [Scaffold] untuk menampilkan [PieceRateView].
class PieceRateScreen extends StatelessWidget {
  final bool canManage;

  const PieceRateScreen({super.key, this.canManage = true});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surfaceContainerLow,
      body: SafeArea(child: PieceRateView(canManage: canManage)),
    );
  }
}

/// Layar Produksi Borongan (admin): tab Catatan Hasil Kerja & Katalog Item,
/// mengikuti stitch produksi_borongan mobile/web. Tanpa `setState` —
/// seluruh state UI memakai [ValueNotifier].
class PieceRateView extends StatefulWidget {
  final bool canManage;

  const PieceRateView({super.key, this.canManage = true});

  @override
  State<PieceRateView> createState() => _PieceRateViewState();
}

class _PieceRateViewState extends State<PieceRateView> {
  final _activeTabNotifier = ValueNotifier<PieceRateTab>(PieceRateTab.entries);
  final _quickRangeNotifier = ValueNotifier<PieceRateQuickRange?>(
    PieceRateQuickRange.thisMonth,
  );
  final _itemStatusNotifier = ValueNotifier<PieceRateItemStatusFilter>(
    PieceRateItemStatusFilter.all,
  );
  final _startDateNotifier = ValueNotifier<DateTime?>(null);
  final _endDateNotifier = ValueNotifier<DateTime?>(null);

  final _entrySearchController = TextEditingController();
  final _itemSearchController = TextEditingController();

  Timer? _entrySearchDebounce;
  Timer? _itemSearchDebounce;

  PieceRateProvider get _provider => context.read<PieceRateProvider>();

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    final range = PieceRateQuickRange.thisMonth.rangeEndingToday(now);
    final start = range.start;
    final end = range.end;
    _startDateNotifier.value = start;
    _endDateNotifier.value = end;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _provider.getEntries(page: 1, startDate: start, endDate: end);
      _provider.getItems(page: 1);
      _provider.getItemOptions();
      context.read<EmployeeProvider>().getActiveEmployeeOptions();
    });
  }

  @override
  void dispose() {
    _activeTabNotifier.dispose();
    _quickRangeNotifier.dispose();
    _itemStatusNotifier.dispose();
    _startDateNotifier.dispose();
    _endDateNotifier.dispose();
    _entrySearchController.dispose();
    _itemSearchController.dispose();
    _entrySearchDebounce?.cancel();
    _itemSearchDebounce?.cancel();
    super.dispose();
  }

  void _showSnack(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? AppColors.statusDanger : AppColors.primary,
      ),
    );
  }

  void _onEntrySearch(String value) {
    _entrySearchDebounce?.cancel();
    _entrySearchDebounce = Timer(const Duration(milliseconds: 400), () {
      if (!mounted) return;
      _provider.getEntries(search: value, page: 1);
    });
  }

  void _onItemSearch(String value) {
    _itemSearchDebounce?.cancel();
    _itemSearchDebounce = Timer(const Duration(milliseconds: 400), () {
      if (!mounted) return;
      _provider.getItems(search: value, page: 1);
    });
  }

  void _applyQuickRange(PieceRateQuickRange range) {
    _quickRangeNotifier.value = range;
    final dateRange = range.rangeEndingToday(DateTime.now());
    final start = dateRange.start;
    final end = dateRange.end;
    _startDateNotifier.value = start;
    _endDateNotifier.value = end;
    _provider.getEntries(
      page: 1,
      startDate: start,
      endDate: end,
      clearDates: range == PieceRateQuickRange.all,
    );
  }

  void _onManualDateChanged({
    DateTime? start,
    DateTime? end,
    required bool isStart,
  }) {
    if (isStart) {
      _startDateNotifier.value = start;
    } else {
      _endDateNotifier.value = end;
    }
    _quickRangeNotifier.value = null;
    _provider.getEntries(
      page: 1,
      startDate: _startDateNotifier.value,
      endDate: _endDateNotifier.value,
      clearDates:
          _startDateNotifier.value == null && _endDateNotifier.value == null,
    );
  }

  Future<void> _openBulkInputRoute() async {
    final result = await Navigator.of(context)
        .push<bool>(MaterialPageRoute(builder: (_) => const BulkInputScreen()));
    await _handleBulkResult(result);
  }

  Future<void> _openBulkInputDialog() async {
    final result = await showDialog<bool>(
      context: context,
      barrierColor: AppColors.onSurface.withValues(alpha: 0.4),
      builder: (_) => const BulkInputScreen(),
    );
    await _handleBulkResult(result);
  }

  Future<void> _handleBulkResult(bool? result) async {
    if (!mounted) return;
    if (result == true) {
      await _provider.refreshEntries();
    }
  }

  void _resetEntryFilters() {
    _entrySearchController.clear();
    _quickRangeNotifier.value = null;
    _startDateNotifier.value = null;
    _endDateNotifier.value = null;
    _provider.getEntries(
      search: '',
      page: 1,
      clearEmployee: true,
      clearItem: true,
      clearDates: true,
    );
  }

  Future<void> _openEntryForm({PieceRateEntry? entry}) async {
    final employees = context.read<EmployeeProvider>().activeEmployeeOptions;
    final items = _provider.activeItemOptions;
    if (!mounted) return;
    final draft = await showPieceRateEntryFormDialog(
      context,
      initialEntry: entry,
      employeeOptions: employees,
      itemOptions: items,
    );
    if (draft == null || !mounted) return;
    final ok = entry == null
        ? await _provider.createEntry(draft)
        : await _provider.updateEntry(entry.id, draft);
    if (!mounted) return;
    if (ok) {
      _showSnack(
        entry == null
            ? 'Hasil kerja berhasil dicatat'
            : 'Hasil kerja berhasil diperbarui',
      );
      await _provider.refreshEntries();
    } else {
      _showSnack(
        _provider.entriesError ?? 'Gagal menyimpan hasil kerja',
        isError: true,
      );
    }
  }

  Future<void> _confirmDeleteEntry(PieceRateEntry entry) async {
    final confirmed = await AppDialog.showConfirmation(
      context: context,
      title: 'Hapus Hasil Kerja?',
      message:
          'Catatan ${entry.itemName} untuk ${entry.employeeName} pada tanggal tersebut akan dihapus permanen.',
      confirmText: 'Hapus',
      isDestructive: true,
    );
    if (confirmed != true || !mounted) return;
    final ok = await _provider.deleteEntry(entry.id);
    if (!mounted) return;
    if (ok) {
      _showSnack('Hasil kerja berhasil dihapus');
    } else {
      _showSnack(
        _provider.entriesError ?? 'Gagal menghapus hasil kerja',
        isError: true,
      );
    }
  }

  Future<void> _openItemForm({PieceRateItem? item}) async {
    final result = await showPieceRateItemFormDialog(
      context,
      initialItem: item,
    );
    if (result == null || !mounted) return;
    final ok = item == null
        ? await _provider.createItem(result)
        : await _provider.updateItem(result);
    if (!mounted) return;
    if (ok) {
      _showSnack(
        item == null ? 'Item berhasil ditambahkan' : 'Item berhasil diperbarui',
      );
    } else {
      _showSnack(_provider.itemsError ?? 'Gagal menyimpan item', isError: true);
    }
  }

  Future<void> _toggleItemActive(PieceRateItem item) async {
    final ok = await _provider.toggleItemActive(item);
    if (!mounted) return;
    if (ok) {
      _showSnack(item.isActive ? 'Item dinonaktifkan' : 'Item diaktifkan');
    } else {
      _showSnack(
        _provider.itemsError ?? 'Gagal mengubah status item',
        isError: true,
      );
    }
  }

  Future<void> _confirmDeleteItem(PieceRateItem item) async {
    final confirmed = await showPieceRateDeleteItemDialog(context, item);
    if (confirmed != true || !mounted) return;
    final ok = await _provider.deleteItem(item.id);
    if (!mounted) return;
    if (ok) {
      _showSnack('Item berhasil dihapus');
    } else {
      _showSnack(_provider.itemsError ?? 'Gagal menghapus item', isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surfaceContainerLow,
      body: ResponsiveBuilder(
        mobile: _buildPage(
          maxWidth: double.infinity,
          padding: AppSpacing.gutterLg,
          gapAfterTabs: AppSpacing.gutterLg,
        ),
        tablet: _buildPage(
          maxWidth: 1200,
          padding: AppSpacing.gutterXl,
          gapAfterTabs: AppSpacing.gutterXl,
        ),
      ),
    );
  }

  Widget _buildPage({
    required double maxWidth,
    required double padding,
    required double gapAfterTabs,
  }) {
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: SingleChildScrollView(
          padding: EdgeInsets.all(padding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildHeader(),
              const SizedBox(height: AppSpacing.gutterLg),
              _buildTabs(),
              SizedBox(height: gapAfterTabs),
              ValueListenableBuilder<PieceRateTab>(
                valueListenable: _activeTabNotifier,
                builder: (_, tab, _) {
                  return tab == PieceRateTab.entries
                      ? _buildEntriesSection()
                      : _buildItemsSection();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    final mobileSubtitle = Text(
      'Tarif unit & hasil kerja harian',
      style: AppTypography.labelSm.copyWith(color: AppColors.onSurfaceVariant),
    );
    final webSubtitle = Text(
      'Kelola katalog tarif upah per unit dan catatan hasil kerja harian karyawan',
      style: AppTypography.bodyMd.copyWith(color: AppColors.onSurfaceVariant),
    );

    if (!widget.canManage) {
      return ResponsiveBuilder(
        mobile: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Produksi Borongan', style: AppTypography.headlineLg),
            const SizedBox(height: AppSpacing.gutterXs),
            mobileSubtitle,
          ],
        ),
        tablet: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Produksi Borongan', style: AppTypography.headlineLg),
            const SizedBox(height: AppSpacing.gutterXs),
            webSubtitle,
          ],
        ),
      );
    }

    return ValueListenableBuilder<PieceRateTab>(
      valueListenable: _activeTabNotifier,
      builder: (_, tab, _) {
        final primaryAction = tab == PieceRateTab.entries
            ? AppPrimaryButton(
                label: 'Catat Hasil',
                icon: Icons.add,
                onPressed: () => _openEntryForm(),
              )
            : AppPrimaryButton(
                label: 'Tambah Item',
                icon: Icons.add,
                onPressed: () => _openItemForm(),
              );
        return ResponsiveBuilder(
          mobile: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Text(
                      'Produksi Borongan',
                      style: AppTypography.headlineLg,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.gutterSm),
                  primaryAction,
                ],
              ),
              const SizedBox(height: AppSpacing.gutterSm),
              Row(
                children: [
                  Expanded(child: mobileSubtitle),
                  if (tab == PieceRateTab.entries)
                    TextButton(
                      onPressed: _openBulkInputRoute,
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.primary,
                        textStyle: AppTypography.labelSm,
                        padding: EdgeInsets.zero,
                        minimumSize: const Size(0, 36),
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      child: const Text('Input Massal'),
                    ),
                ],
              ),
            ],
          ),
          tablet: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('Produksi Borongan', style: AppTypography.headlineLg),
                    const SizedBox(height: AppSpacing.gutterXs),
                    webSubtitle,
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.gutterMd),
              if (tab == PieceRateTab.entries) ...[
                AppSecondaryButton(
                  label: 'Input Massal',
                  onPressed: _openBulkInputDialog,
                ),
                const SizedBox(width: AppSpacing.gutterSm),
              ],
              primaryAction,
            ],
          ),
        );
      },
    );
  }

  Widget _buildTabs() {
    return ValueListenableBuilder<PieceRateTab>(
      valueListenable: _activeTabNotifier,
      builder: (_, active, _) {
        Widget tabButton(PieceRateTab tab, String label, double height) {
          final selected = active == tab;
          return InkWell(
            onTap: () => _activeTabNotifier.value = tab,
            child: Container(
              height: height,
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(
                    color: selected ? AppColors.primary : Colors.transparent,
                    width: 2,
                  ),
                ),
              ),
              alignment: Alignment.center,
              child: Text(
                label,
                style: selected
                    ? AppTypography.labelLg.copyWith(color: AppColors.primary)
                    : AppTypography.bodyMd.copyWith(
                        color: AppColors.onSurfaceVariant,
                      ),
              ),
            ),
          );
        }

        return ResponsiveBuilder(
          mobile: Container(
            decoration: const BoxDecoration(
              border: Border(
                bottom: BorderSide(color: AppColors.outlineVariant),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: tabButton(PieceRateTab.entries, 'Catatan Hasil', 44),
                ),
                Expanded(
                  child: tabButton(PieceRateTab.items, 'Katalog Item', 44),
                ),
              ],
            ),
          ),
          tablet: Container(
            height: 40,
            decoration: const BoxDecoration(
              border: Border(
                bottom: BorderSide(color: AppColors.outlineVariant),
              ),
            ),
            child: Row(
              children: [
                tabButton(PieceRateTab.entries, 'Catatan Hasil Kerja', 40),
                const SizedBox(width: AppSpacing.gutterXl),
                tabButton(PieceRateTab.items, 'Katalog Item Borongan', 40),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildEntriesSection() {
    return ResponsiveBuilder(
      mobile: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const PieceRateKpiRow(),
          const SizedBox(height: AppSpacing.gutterMd),
          _buildEntriesList(),
        ],
      ),
      tablet: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const PieceRateKpiRow(),
          const SizedBox(height: AppSpacing.gutterXl),
          _buildEntriesToolbar(),
          const SizedBox(height: AppSpacing.gutterXl),
          _buildEntriesList(),
        ],
      ),
    );
  }

  Widget _buildEntriesToolbar() {
    return ValueListenableBuilder<DateTime?>(
      valueListenable: _startDateNotifier,
      builder: (_, start, _) => ValueListenableBuilder<DateTime?>(
        valueListenable: _endDateNotifier,
        builder: (_, end, _) {
          return Selector<PieceRateProvider, (String?, String?)>(
            selector: (_, p) => (p.entryEmployeeId, p.entryItemId),
            builder: (_, filters, _) {
              return Selector<EmployeeProvider, List<Employee>>(
                selector: (_, p) => p.activeEmployeeOptions,
                builder: (_, employees, _) {
                  return Selector<PieceRateProvider, List<PieceRateItem>>(
                    selector: (_, p) => p.activeItemOptions,
                    builder: (_, items, _) {
                      return PieceRateEntriesToolbar(
                        searchController: _entrySearchController,
                        onSearchChanged: _onEntrySearch,
                        employeeOptions: employees,
                        employeeId: filters.$1,
                        onEmployeeChanged: (v) => _provider.getEntries(
                          page: 1,
                          employeeId: v,
                          clearEmployee: v == null,
                        ),
                        itemOptions: items,
                        itemId: filters.$2,
                        onItemChanged: (v) => _provider.getEntries(
                          page: 1,
                          itemId: v,
                          clearItem: v == null,
                        ),
                        startDate: start,
                        endDate: end,
                        onStartDateChanged: (v) =>
                            _onManualDateChanged(start: v, isStart: true),
                        onEndDateChanged: (v) =>
                            _onManualDateChanged(end: v, isStart: false),
                        quickRangeNotifier: _quickRangeNotifier,
                        onQuickRangeSelected: _applyQuickRange,
                        onReset: _resetEntryFilters,
                      );
                    },
                  );
                },
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildEntriesList() {
    return Selector<
      PieceRateProvider,
      (bool, bool, String?, List<PieceRateEntry>)
    >(
      selector: (_, p) =>
          (p.isLoadingEntries, p.hasLoadedEntries, p.entriesError, p.entries),
      builder: (_, state, _) {
        final (isLoading, hasLoaded, error, entries) = state;
        if (isLoading && entries.isEmpty) {
          return const EmployeeLoadingCard();
        }
        if (error != null && entries.isEmpty) {
          return AppEmptyCard(
            message: 'Gagal memuat catatan hasil kerja.\n$error',
            actionLabel: 'Coba Lagi',
            onAction: () => _provider.refreshEntries(),
          );
        }
        if (hasLoaded && entries.isEmpty) {
          return _PieceRateEmptyState(
            icon: Icons.inventory_2_outlined,
            title: 'Belum ada catatan hasil borongan',
            subtitle: 'Catat hasil produksi harian karyawan atau gunakan Input Massal untuk beberapa karyawan sekaligus.',
            actionLabel: widget.canManage ? 'Catat Hasil Pertama' : null,
            onAction: widget.canManage ? () => _openEntryForm() : null,
          );
        }
        return ResponsiveBuilder(
          mobile: _buildEntriesMobileList(entries),
          tablet: _buildEntriesWebTable(entries),
        );
      },
    );
  }

  Widget _buildEntriesMobileList(List<PieceRateEntry> entries) {
    return Selector<PieceRateProvider, (bool, bool, int, int)>(
      selector: (_, p) => (
        p.isLoadingMoreEntries,
        p.hasMoreEntries,
        p.entries.length,
        p.entryTotal,
      ),
      builder: (_, pageState, _) {
        final (loadingMore, hasMore, visibleCount, totalCount) = pageState;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ...entries.map(
              (e) => Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.gutterMd),
                child: PieceRateEntryCard(
                  entry: e,
                  canManage: widget.canManage,
                  onEdit: widget.canManage
                      ? () => _openEntryForm(entry: e)
                      : null,
                  onDelete: widget.canManage
                      ? () => _confirmDeleteEntry(e)
                      : null,
                ),
              ),
            ),
            MobileInfinitePaginationFooter(
              isLoadingMore: loadingMore,
              hasMore: hasMore,
              visibleCount: visibleCount,
              totalCount: totalCount,
              loadingText: 'Memuat catatan...',
              onLoadMore: () => _provider.loadMoreEntries(),
            ),
          ],
        );
      },
    );
  }

  Widget _buildEntriesWebTable(List<PieceRateEntry> entries) {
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
            entries: entries,
            canManage: widget.canManage,
            onEdit: widget.canManage ? (e) => _openEntryForm(entry: e) : null,
            onDelete: widget.canManage ? _confirmDeleteEntry : null,
          ),
          Selector<PieceRateProvider, (int, int, int, int, bool)>(
            selector: (_, p) => (
              p.entryCurrentPage,
              entries.length,
              p.entryTotal,
              p.entryLimit,
              p.isLoadingEntries,
            ),
            builder: (_, page, _) {
              final (currentPage, visibleCount, totalCount, limit, loading) =
                  page;
              return _PieceRatePaginationFooter(
                currentPage: currentPage,
                visibleCount: visibleCount,
                totalCount: totalCount,
                limit: limit,
                isLoading: loading,
                hasPreviousPage: _provider.hasEntryPreviousPage,
                hasNextPage: _provider.hasEntryNextPage,
                onPreviousPage: () =>
                    _provider.previousEntryPage(currentPage - 1),
                onNextPage: () => _provider.nextEntryPage(currentPage + 1),
                noun: 'catatan',
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildItemsSection() {
    return ResponsiveBuilder(
      mobile: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [_buildItemsList()],
      ),
      tablet: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildItemsToolbar(),
          const SizedBox(height: AppSpacing.gutterXl),
          _buildItemsList(),
        ],
      ),
    );
  }

  Widget _buildItemsToolbar() {
    return ValueListenableBuilder<PieceRateItemStatusFilter>(
      valueListenable: _itemStatusNotifier,
      builder: (_, status, _) {
        return PieceRateItemsToolbar(
          searchController: _itemSearchController,
          onSearchChanged: _onItemSearch,
          status: status,
          onStatusChanged: (v) {
            if (v == null) return;
            _itemStatusNotifier.value = v;
            _provider.getItems(status: v, page: 1);
          },
        );
      },
    );
  }

  Widget _buildItemsList() {
    return Selector<
      PieceRateProvider,
      (bool, bool, String?, List<PieceRateItem>)
    >(
      selector: (_, p) =>
          (p.isLoadingItems, p.hasLoadedItems, p.itemsError, p.items),
      builder: (_, state, _) {
        final (isLoading, hasLoaded, error, items) = state;
        if (isLoading && items.isEmpty) {
          return const EmployeeLoadingCard();
        }
        if (error != null && items.isEmpty) {
          return AppEmptyCard(
            message: 'Gagal memuat katalog item.\n$error',
            actionLabel: 'Coba Lagi',
            onAction: () => _provider.refreshItems(),
          );
        }
        if (hasLoaded && items.isEmpty) {
          return _PieceRateEmptyState(
            icon: Icons.sell_outlined,
            title: 'Belum ada item borongan',
            actionLabel: widget.canManage ? 'Tambah Item Borongan' : null,
            onAction: widget.canManage ? () => _openItemForm() : null,
          );
        }
        return ResponsiveBuilder(
          mobile: _buildItemsMobileList(items),
          tablet: _buildItemsWebTable(items),
        );
      },
    );
  }

  Widget _buildItemsMobileList(List<PieceRateItem> items) {
    return Selector<PieceRateProvider, (bool, bool, int, int)>(
      selector: (_, p) =>
          (p.isLoadingMoreItems, p.hasMoreItems, p.items.length, p.itemTotal),
      builder: (_, pageState, _) {
        final (loadingMore, hasMore, visibleCount, totalCount) = pageState;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ...items.map(
              (item) => Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.gutterMd),
                child: PieceRateItemCard(
                  item: item,
                  canManage: widget.canManage,
                  onEdit: widget.canManage
                      ? () => _openItemForm(item: item)
                      : null,
                  onToggleActive: widget.canManage
                      ? () => _toggleItemActive(item)
                      : null,
                ),
              ),
            ),
            MobileInfinitePaginationFooter(
              isLoadingMore: loadingMore,
              hasMore: hasMore,
              visibleCount: visibleCount,
              totalCount: totalCount,
              loadingText: 'Memuat item...',
              onLoadMore: () => _provider.loadMoreItems(),
            ),
          ],
        );
      },
    );
  }

  Widget _buildItemsWebTable(List<PieceRateItem> items) {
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
          PieceRateItemTable(
            items: items,
            canManage: widget.canManage,
            onEdit: widget.canManage
                ? (item) => _openItemForm(item: item)
                : null,
            onToggleActive: widget.canManage ? _toggleItemActive : null,
            onDelete: widget.canManage ? _confirmDeleteItem : null,
          ),
          Selector<PieceRateProvider, (int, int, int, bool)>(
            selector: (_, p) => (
              p.itemCurrentPage,
              items.length,
              p.itemTotal,
              p.isLoadingItems,
            ),
            builder: (_, page, _) {
              final (currentPage, visibleCount, totalCount, loading) = page;
              return _PieceRatePaginationFooter(
                currentPage: currentPage,
                visibleCount: visibleCount,
                totalCount: totalCount,
                limit: _provider.itemLimit,
                isLoading: loading,
                hasPreviousPage: _provider.hasItemPreviousPage,
                hasNextPage: _provider.hasItemNextPage,
                onPreviousPage: () =>
                    _provider.previousItemPage(currentPage - 1),
                onNextPage: () => _provider.nextItemPage(currentPage + 1),
                noun: 'item',
              );
            },
          ),
        ],
      ),
    );
  }
}

/// Empty state ala stitch: ikon, judul, subjudul opsional, tombol primer.
class _PieceRateEmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;

  const _PieceRateEmptyState({
    required this.icon,
    required this.title,
    this.subtitle,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(40),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusDefault),
        border: Border.all(color: AppColors.outlineVariant),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 28, color: AppColors.onSurfaceVariant),
          const SizedBox(height: AppSpacing.gutterMd),
          Text(
            title,
            textAlign: TextAlign.center,
            style: AppTypography.titleMd,
          ),
          if (subtitle != null) ...[
            const SizedBox(height: AppSpacing.gutterXs),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 400),
              child: Text(
                subtitle!,
                textAlign: TextAlign.center,
                style: AppTypography.bodyMd.copyWith(
                  color: AppColors.onSurfaceVariant,
                ),
              ),
            ),
          ],
          if (actionLabel != null && onAction != null) ...[
            const SizedBox(height: AppSpacing.gutterMd),
            AppPrimaryButton(
              label: actionLabel!,
              icon: Icons.add,
              onPressed: onAction,
            ),
          ],
        ],
      ),
    );
  }
}

/// Footer pagination ala stitch: ringkasan "Menampilkan X–Y dari Z noun"
/// dan tombol bordered Sebelumnya/Berikutnya tanpa nomor halaman.
class _PieceRatePaginationFooter extends StatelessWidget {
  final int currentPage;
  final int visibleCount;
  final int totalCount;
  final int limit;
  final bool isLoading;
  final bool hasPreviousPage;
  final bool hasNextPage;
  final VoidCallback onPreviousPage;
  final VoidCallback onNextPage;
  final String noun;

  const _PieceRatePaginationFooter({
    required this.currentPage,
    required this.visibleCount,
    required this.totalCount,
    required this.limit,
    required this.isLoading,
    required this.hasPreviousPage,
    required this.hasNextPage,
    required this.onPreviousPage,
    required this.onNextPage,
    required this.noun,
  });

  String get _summary {
    if (visibleCount == 0 || totalCount == 0) {
      return 'Menampilkan 0 dari $totalCount $noun';
    }
    final start = ((currentPage - 1) * limit) + 1;
    final end = start + visibleCount - 1;
    return 'Menampilkan $start–$end dari $totalCount $noun';
  }

  @override
  Widget build(BuildContext context) {
    final canPrev = hasPreviousPage && !isLoading;
    final canNext = hasNextPage && !isLoading;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.gutterLg,
        vertical: AppSpacing.gutterMd,
      ),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.outlineVariant)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              _summary,
              style: AppTypography.labelSm.copyWith(
                color: AppColors.onSurfaceVariant,
              ),
            ),
          ),
          _footerButton(
            'Sebelumnya',
            canPrev ? onPreviousPage : null,
            enabled: canPrev,
          ),
          const SizedBox(width: AppSpacing.gutterSm),
          _footerButton(
            'Berikutnya',
            canNext ? onNextPage : null,
            enabled: canNext,
          ),
        ],
      ),
    );
  }

  Widget _footerButton(
    String label,
    VoidCallback? onPressed, {
    required bool enabled,
  }) {
    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(0, 36),
        backgroundColor: enabled
            ? AppColors.surface
            : AppColors.surfaceContainerLow,
        side: const BorderSide(color: AppColors.outlineVariant),
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.gutterMd),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusDefault),
        ),
        textStyle: AppTypography.labelSm,
      ),
      child: Text(
        label,
        style: AppTypography.labelSm.copyWith(
          color: enabled ? AppColors.onSurface : AppColors.onSurfaceVariant,
        ),
      ),
    );
  }
}
