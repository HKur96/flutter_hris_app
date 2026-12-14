import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_hris_app/core/components/app_dialog.dart';
import 'package:flutter_hris_app/core/components/app_empty_card.dart';
import 'package:flutter_hris_app/core/components/app_primary_button.dart';
import 'package:flutter_hris_app/core/components/app_secondary_button.dart';
import 'package:flutter_hris_app/core/shared/pagination_footer.dart';
import 'package:flutter_hris_app/core/shared/responsive_builder.dart';
import 'package:flutter_hris_app/core/theme/app_theme.dart';
import 'package:flutter_hris_app/modules/employee/presentation/provider/employee_provider.dart';
import 'package:flutter_hris_app/modules/piece_rate/domain/entity/piece_rate_enums.dart';
import 'package:flutter_hris_app/modules/piece_rate/domain/entity/piece_rate_entry.dart';
import 'package:flutter_hris_app/modules/piece_rate/domain/entity/piece_rate_item.dart';
import 'package:flutter_hris_app/modules/piece_rate/presentation/provider/piece_rate_provider.dart';
import 'package:flutter_hris_app/modules/piece_rate/presentation/widget/piece_rate_delete_item_dialog.dart';
import 'package:flutter_hris_app/modules/piece_rate/presentation/widget/piece_rate_entry_card.dart';
import 'package:flutter_hris_app/modules/piece_rate/presentation/widget/piece_rate_entry_form_dialog.dart';
import 'package:flutter_hris_app/modules/piece_rate/presentation/widget/piece_rate_entry_table.dart';
import 'package:flutter_hris_app/modules/piece_rate/presentation/widget/piece_rate_item_card.dart';
import 'package:flutter_hris_app/modules/piece_rate/presentation/widget/piece_rate_item_form_dialog.dart';
import 'package:flutter_hris_app/modules/piece_rate/presentation/widget/piece_rate_item_table.dart';
import 'package:flutter_hris_app/modules/piece_rate/presentation/widget/piece_rate_kpi_row.dart';
import 'package:flutter_hris_app/modules/piece_rate/presentation/widget/piece_rate_toolbar.dart';
import 'package:flutter_hris_app/modules/piece_rate/presentation/widget/bulk_input_screen.dart';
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

/// Konten Produksi Borongan yang responsif.
///
/// Seluruh state UI dikelola menggunakan [ValueNotifier]
/// tanpa menggunakan setState.
class PieceRateView extends StatefulWidget {
  final bool canManage;

  const PieceRateView({super.key, this.canManage = true});

  @override
  State<PieceRateView> createState() => _PieceRateViewState();
}

class _PieceRateViewState extends State<PieceRateView> {
  late final PieceRateProvider _provider = context.read<PieceRateProvider>();

  late final ValueNotifier<PieceRateTab> _activeTabNotifier;

  // Filter Katalog Item
  final ValueNotifier<PieceRateItemStatusFilter> _itemStatusNotifier =
      ValueNotifier(PieceRateItemStatusFilter.all);

  // Filter Catatan Hasil Kerja
  final ValueNotifier<DateTime?> _startDateNotifier = ValueNotifier(null);

  final ValueNotifier<DateTime?> _endDateNotifier = ValueNotifier(null);

  // Search controllers
  final TextEditingController _entrySearchController = TextEditingController();

  final TextEditingController _itemSearchController = TextEditingController();

  // Quick range notifier for entries
  final ValueNotifier<PieceRateQuickRange?> _quickRangeNotifier = ValueNotifier(null);

  @override
  void initState() {
    super.initState();

    _activeTabNotifier = ValueNotifier(PieceRateTab.entries);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      _loadInitialData();
    });
  }

  void _loadInitialData() {
    final employeeProvider = context.read<EmployeeProvider>();

    if (!employeeProvider.hasLoadedEmployeeOptions &&
        !employeeProvider.isLoadingEmployeeOptions) {
      employeeProvider.getActiveEmployeeOptions();
    }

    if (!_provider.hasLoadedItemOptions && !_provider.isLoadingItemOptions) {
      _provider.getItemOptions();
    }

    final range = PieceRateQuickRange.thisMonth.rangeEndingToday(DateTime.now());
    _provider.getEntries(
      search: '',
      page: 1,
      startDate: range.start,
      endDate: range.end,
      clearEmployee: true,
      clearItem: true,
    );
  }

  @override
  void dispose() {
    _activeTabNotifier.dispose();
    _itemStatusNotifier.dispose();
    _startDateNotifier.dispose();
    _endDateNotifier.dispose();
    _entrySearchController.dispose();
    _itemSearchController.dispose();
    _quickRangeNotifier.dispose();
    super.dispose();
  }

  // ============================================================
  // HELPERS
  // ============================================================

  void _showSnack(String message, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? AppColors.statusDanger : AppColors.primary,
      ),
    );
  }

  // ============================================================
  // CRUD OPERATIONS
  // ============================================================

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

  // ============================================================
  // BULK INPUT
  // ============================================================

  Future<void> _openBulkInputRoute() async {
    final result = await Navigator.of(
      context,
    ).push<bool>(MaterialPageRoute(builder: (_) => BulkInputScreen()));
    await _handleBulkResult(result);
  }

  Future<void> _openBulkInputDialog() async {
    final result = await showDialog<bool>(
      context: context,
      barrierColor: AppColors.onSurface.withValues(alpha: 0.4),
      builder: (_) => BulkInputScreen(),
    );
    await _handleBulkResult(result);
  }

  Future<void> _handleBulkResult(bool? result) async {
    if (!mounted) return;
    if (result == true) {
      await _provider.refreshEntries();
    }
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    return ResponsiveBuilder(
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

  // ============================================================
  // HEADER
  // ============================================================

  Widget _buildHeader() {
    return ValueListenableBuilder<PieceRateTab>(
      valueListenable: _activeTabNotifier,
      builder: (_, tab, _) {
        final subtitle = Text(
          'Kelola katalog tarif upah per unit dan catatan hasil kerja harian karyawan',
          style: AppTypography.bodyMd.copyWith(
            color: AppColors.onSurfaceVariant,
          ),
        );

        final ctaLabel = tab == PieceRateTab.entries
            ? 'Catat Hasil'
            : 'Tambah Item';

        final primaryAction = widget.canManage
            ? AppPrimaryButton(
                label: ctaLabel,
                icon: Icons.add,
                onPressed: tab == PieceRateTab.entries
                    ? _openEntryForm
                    : _openItemForm,
              )
            : null;

        // Secondary "Input Massal" button (web only on Entries tab)
        final secondaryAction = widget.canManage && tab == PieceRateTab.entries
            ? AppSecondaryButton(
                label: 'Input Massal',
                onPressed: _openBulkInputDialog,
              )
            : null;

        return ResponsiveBuilder(
          mobile: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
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
                  if (primaryAction != null) ...[
                    const SizedBox(width: AppSpacing.gutterSm),
                    primaryAction,
                  ],
                ],
              ),
              const SizedBox(height: AppSpacing.gutterSm),
              Row(
                children: [
                  Expanded(child: subtitle),
                  if (tab == PieceRateTab.entries && widget.canManage)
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
          tablet: Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: AppSpacing.gutterMd,
            runSpacing: AppSpacing.gutterMd,
            children: [
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 700),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('Produksi Borongan', style: AppTypography.headlineLg),
                    const SizedBox(height: AppSpacing.gutterXs),
                    subtitle,
                  ],
                ),
              ),
              if (secondaryAction != null) secondaryAction,
              if (primaryAction != null) primaryAction,
            ],
          ),
        );
      },
    );
  }

  // ============================================================
  // TABS
  // ============================================================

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
                tabButton(
                  PieceRateTab.entries,
                  'Catatan Hasil Kerja',
                  40,
                ),
                const SizedBox(width: AppSpacing.gutterXl),
                tabButton(
                  PieceRateTab.items,
                  'Katalog Item Borongan',
                  40,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // ============================================================
  // ENTRIES SECTION
  // ============================================================

  Widget _buildEntriesSection() {
    return ResponsiveBuilder(
      mobile: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PieceRateKpiRow(),
          const SizedBox(height: AppSpacing.gutterMd),
          _buildEntriesList(),
        ],
      ),
      tablet: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PieceRateKpiRow(),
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
      builder: (_, startDate, _) {
        return ValueListenableBuilder<DateTime?>(
          valueListenable: _endDateNotifier,
          builder: (_, endDate, _) {
            return PieceRateEntriesToolbar(
              searchController: _entrySearchController,
              onSearchChanged: (v) {
                _entrySearchController.text = v;
                _provider.getEntries(search: v, page: 1);
              },
              employeeOptions: context.watch<EmployeeProvider>().activeEmployeeOptions,
              employeeId: _provider.entryEmployeeId,
              onEmployeeChanged: (v) => _provider.getEntries(
                page: 1,
                employeeId: v,
              ),
              itemOptions: _provider.activeItemOptions,
              itemId: _provider.entryItemId,
              onItemChanged: (v) => _provider.getEntries(
                page: 1,
                itemId: v,
              ),
              startDate: startDate,
              endDate: endDate,
              onStartDateChanged: (v) {
                _startDateNotifier.value = v;
                _provider.getEntries(page: 1, startDate: v);
              },
              onEndDateChanged: (v) {
                _endDateNotifier.value = v;
                _provider.getEntries(page: 1, endDate: v);
              },
            );
          },
        );
      },
    );
  }

  Widget _buildEntriesList() {
    return Selector<
      PieceRateProvider,
      (bool, bool, String?, List<PieceRateEntry>)
    >(
      selector: (_, p) => (
        p.isLoadingEntries,
        p.hasLoadedEntries,
        p.entriesError,
        p.entries,
      ),
      builder: (_, state, _) {
        final (isLoading, hasLoaded, error, entries) = state;
        if (entries.isEmpty && (isLoading || !hasLoaded)) {
          return const EmployeeLoadingCard();
        }
        if (error != null && entries.isEmpty) {
          return AppEmptyCard(
            message: 'Gagal memuat catatan hasil kerja.\n$error',
            actionLabel: 'Coba Lagi',
            onAction: () => _provider.refreshEntries(),
          );
        }
        if (entries.isEmpty) {
          return const AppEmptyCard(
            message: 'Belum ada catatan hasil kerja pada periode ini.',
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
            onEdit: widget.canManage
                ? (e) => _openEntryForm(entry: e)
                : null,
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
                onNextPage: () =>
                    _provider.nextEntryPage(currentPage + 1),
                noun: 'catatan',
              );
            },
          ),
        ],
      ),
    );
  }

  // ============================================================
  // ITEMS SECTION
  // ============================================================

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
          onSearchChanged: (v) {
            _itemSearchController.text = v;
            _provider.getItemOptions(forceRefresh: true);
          },
          status: status,
          onStatusChanged: (v) {
            if (v != null) _itemStatusNotifier.value = v;
            _provider.getItemOptions(forceRefresh: true);
          },
        );
      },
    );
  }

  Widget _buildItemsList() {
    return Selector<PieceRateProvider, (bool, bool, String?, List<PieceRateItem>)>(
      selector: (_, p) => (
        p.isLoadingItemOptions,
        p.hasLoadedItemOptions,
        p.itemsError,
        p.activeItemOptions,
      ),
      builder: (_, state, _) {
        final (isLoading, hasLoaded, error, items) = state;
        if (items.isEmpty && (isLoading || !hasLoaded)) {
          return const EmployeeLoadingCard();
        }
        if (error != null && items.isEmpty) {
          return AppEmptyCard(
            message: 'Gagal memuat item borongan.\n$error',
            actionLabel: 'Coba Lagi',
            onAction: () => _provider.getItemOptions(),
          );
        }
        if (items.isEmpty) {
          return const AppEmptyCard(
            message: 'Belum ada item borongan.',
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
      selector: (_, p) => (
        p.isLoadingMoreItems,
        p.hasMoreItems,
        p.items.length,
        p.itemTotal,
      ),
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
                onNextPage: () =>
                    _provider.nextItemPage(currentPage + 1),
                noun: 'item',
              );
            },
          ),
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