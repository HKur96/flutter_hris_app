import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_hris_app/core/components/app_dialog.dart';
import 'package:flutter_hris_app/core/components/app_primary_button.dart';
import 'package:flutter_hris_app/core/config/extension.dart';
import 'package:flutter_hris_app/core/helper/date_range_helper.dart';
import 'package:flutter_hris_app/core/shared/responsive_builder.dart';
import 'package:flutter_hris_app/core/theme/app_theme.dart';
import 'package:flutter_hris_app/core/utils/debouncer.dart';
import 'package:flutter_hris_app/modules/employee/presentation/provider/employee_provider.dart';
import 'package:flutter_hris_app/modules/piece_rate/domain/entity/piece_rate_enums.dart';
import 'package:flutter_hris_app/modules/piece_rate/domain/entity/piece_rate_entry.dart';
import 'package:flutter_hris_app/modules/piece_rate/domain/entity/piece_rate_item.dart';
import 'package:flutter_hris_app/modules/piece_rate/presentation/provider/piece_rate_provider.dart';
import 'package:flutter_hris_app/modules/piece_rate/presentation/widget/bulk_input_screen.dart';
import 'package:flutter_hris_app/modules/piece_rate/presentation/widget/entries_tab.dart';
import 'package:flutter_hris_app/modules/piece_rate/presentation/widget/items_tab.dart';
import 'package:flutter_hris_app/modules/piece_rate/presentation/widget/piece_rate_delete_item_dialog.dart';
import 'package:flutter_hris_app/modules/piece_rate/presentation/widget/piece_rate_entry_form_dialog.dart';
import 'package:flutter_hris_app/modules/piece_rate/presentation/widget/piece_rate_item_form_dialog.dart';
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

  // Debouncers
  final Debouncer _entrySearchDebounce = Debouncer();
  final Debouncer _itemSearchDebounce = Debouncer();

  @override
  void initState() {
    super.initState();

    _activeTabNotifier = ValueNotifier(PieceRateTab.entries);

    _startDateNotifier.value = DateRangeHelper.startDate;
    _endDateNotifier.value = DateRangeHelper.endDate;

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
  }

  @override
  void dispose() {
    _entrySearchDebounce.dispose();
    _itemSearchDebounce.dispose();

    _entrySearchController.dispose();
    _itemSearchController.dispose();

    _activeTabNotifier.dispose();
    _itemStatusNotifier.dispose();
    _startDateNotifier.dispose();
    _endDateNotifier.dispose();

    super.dispose();
  }

  // ============================================================
  // GENERAL
  // ============================================================

  void _showSnack(String message, {bool isError = false}) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: isError ? AppColors.statusDanger : AppColors.primary,
        ),
      );
  }

  // ============================================================
  // SEARCH
  // ============================================================

  void _onEntrySearch(String value) {
    _entrySearchDebounce.run(() {
      if (!mounted) return;

      _provider.getEntries(search: value, page: 1);
    });
  }

  void _onItemSearch(String value) {
    _itemSearchDebounce.run(() {
      if (!mounted) return;

      _provider.getItems(search: value, page: 1);
    });
  }

  // ============================================================
  // ENTRY FILTER
  // ============================================================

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

    _provider.getEntries(
      page: 1,
      startDate: _startDateNotifier.value,
      endDate: _endDateNotifier.value,
      clearDates:
          _startDateNotifier.value == null && _endDateNotifier.value == null,
    );
  }

  // ============================================================
  // BULK INPUT
  // ============================================================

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
    if (!mounted || result != true) return;

    await _provider.refreshEntries();
  }

  // ============================================================
  // ENTRY CRUD
  // ============================================================

  Future<void> _onEditEntryForm({PieceRateEntry? entry}) async {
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

  // ============================================================
  // ITEM CRUD
  // ============================================================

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
  // BUILD
  // ============================================================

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

    return SingleChildScrollView(
      padding: EdgeInsets.all(horizontalPadding),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1200),
          child: ListenableBuilder(
            listenable: _activeTabNotifier,
            builder: (context, _) {
              final activeTab = _activeTabNotifier.value;

              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildHeader(activeTab: activeTab, isMobile: isMobile),

                  SizedBox(height: sectionGap),

                  _buildTabs(activeTab: activeTab, isMobile: isMobile),

                  SizedBox(height: sectionGap),

                  switch (activeTab) {
                    PieceRateTab.entries => EntriesTab(
                      entrySearchController: _entrySearchController,
                      startDateNotifier: _startDateNotifier,
                      endDateNotifier: _endDateNotifier,
                      onEntrySearch: _onEntrySearch,
                      canManage: widget.canManage,
                      confirmDeleteEntry: _confirmDeleteEntry,
                      onManualDateChanged: _onManualDateChanged,
                      onEditEntryForm: _onEditEntryForm,
                      openBulkInputDialog: _openBulkInputDialog,
                    ),

                    PieceRateTab.items => ItemsTab(
                      canManage: widget.canManage,
                      confirmDeleteItem: _confirmDeleteItem,
                      itemSearchController: _itemSearchController,
                      itemStatusNotifier: _itemStatusNotifier,
                      onItemSearch: _onItemSearch,
                      openItemForm: _openItemForm,
                      toggleItemActive: _toggleItemActive,
                    ),
                  },
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  // ============================================================
  // HEADER
  // ============================================================

  Widget _buildHeader({
    required PieceRateTab activeTab,
    required bool isMobile,
  }) {
    final subtitle = Text(
      'Kelola katalog tarif upah per unit dan catatan hasil kerja harian karyawan',
      style: isMobile
          ? AppTypography.labelSm.copyWith(color: AppColors.onSurfaceVariant)
          : AppTypography.bodyMd.copyWith(color: AppColors.onSurfaceVariant),
    );

    final ctaLabel = activeTab == PieceRateTab.entries
        ? 'Catat Hasil'
        : 'Tambah Item';

    final VoidCallback onPrimaryAction = activeTab == PieceRateTab.entries
        ? _openBulkInputRoute
        : () => _openItemForm();

    final primaryAction = widget.canManage
        ? AppPrimaryButton(
            label: ctaLabel,
            icon: Icons.add,
            onPressed: onPrimaryAction,
          )
        : null;

    if (isMobile) {
      return Column(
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
          subtitle,
        ],
      );
    }

    return Wrap(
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
        if (primaryAction != null) primaryAction,
      ],
    );
  }

  // ============================================================
  // TABS
  // ============================================================

  Widget _buildTabs({required PieceRateTab activeTab, required bool isMobile}) {
    Widget tabButton({required PieceRateTab tab, required String label}) {
      final selected = activeTab == tab;

      return InkWell(
        onTap: () {
          _activeTabNotifier.value = tab;
        },
        child: Container(
          constraints: BoxConstraints(minHeight: isMobile ? 44 : 0),
          padding: EdgeInsets.only(bottom: isMobile ? 0 : AppSpacing.gutterMd),
          alignment: isMobile ? Alignment.center : null,
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: selected ? AppColors.primary : Colors.transparent,
                width: 2,
              ),
            ),
          ),
          child: Text(
            label,
            style: (selected ? AppTypography.labelLg : AppTypography.bodyMd)
                .copyWith(
                  color: selected
                      ? AppColors.primary
                      : AppColors.onSurfaceVariant,
                ),
          ),
        ),
      );
    }

    return Container(
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.outlineVariant)),
      ),
      child: Row(
        children: [
          Padding(
            padding: EdgeInsets.only(
              right: isMobile ? AppSpacing.gutterLg : AppSpacing.gutterXl,
            ),
            child: tabButton(
              tab: PieceRateTab.entries,
              label: isMobile ? 'Catatan Hasil' : 'Catatan Hasil Kerja',
            ),
          ),
          Padding(
            padding: EdgeInsets.only(
              right: isMobile ? AppSpacing.gutterLg : AppSpacing.gutterXl,
            ),
            child: tabButton(
              tab: PieceRateTab.items,
              label: isMobile ? 'Katalog Item' : 'Katalog Item Borongan',
            ),
          ),
        ],
      ),
    );
  }
}
