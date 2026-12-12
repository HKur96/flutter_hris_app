import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_hris_app/core/components/app_dialog.dart';
import 'package:flutter_hris_app/core/components/app_primary_button.dart';
import 'package:flutter_hris_app/core/components/app_secondary_button.dart';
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

  final _itemStatusNotifier = ValueNotifier<PieceRateItemStatusFilter>(
    PieceRateItemStatusFilter.all,
  );
  final _startDateNotifier = ValueNotifier<DateTime?>(null);
  final _endDateNotifier = ValueNotifier<DateTime?>(null);

  final _entrySearchController = TextEditingController();
  final _itemSearchController = TextEditingController();

  final Debouncer _entrySearchDebounce = Debouncer();
  final Debouncer _itemSearchDebounce = Debouncer();

  PieceRateProvider get _provider => context.read<PieceRateProvider>();

  @override
  void initState() {
    super.initState();
    final start = DateRangeHelper.startDate;
    final end = DateRangeHelper.endDate;
    _startDateNotifier.value = start;
    _endDateNotifier.value = end;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      _provider.getItemOptions();
      context.read<EmployeeProvider>().getActiveEmployeeOptions();
    });
  }

  @override
  void dispose() {
    _activeTabNotifier.dispose();
    _itemStatusNotifier.dispose();
    _startDateNotifier.dispose();
    _endDateNotifier.dispose();
    _entrySearchController.dispose();
    _itemSearchController.dispose();
    _entrySearchDebounce.cancel();
    _itemSearchDebounce.cancel();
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
    return ConstrainedBox(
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
                    ? EntriesTab(
                        entrySearchController: _entrySearchController,
                        startDateNotifier: _startDateNotifier,
                        endDateNotifier: _endDateNotifier,
                        onEntrySearch: _onEntrySearch,
                        canManage: widget.canManage,
                        confirmDeleteEntry: _confirmDeleteEntry,
                        onManualDateChanged: _onManualDateChanged,
                        openEntryForm: _openEntryForm,
                      )
                    : ItemsTab(
                        canManage: widget.canManage,
                        confirmDeleteItem: _confirmDeleteItem,
                        itemSearchController: _itemSearchController,
                        itemStatusNotifier: _itemStatusNotifier,
                        onItemSearch: _onItemSearch,
                        openItemForm: _openItemForm,
                        toggleItemActive: _toggleItemActive,
                      );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    final subtitle = Text(
      'Kelola katalog tarif upah per unit dan catatan hasil kerja harian karyawan',
      style: (context.isMobile)
          ? AppTypography.labelSm.copyWith(color: AppColors.onSurfaceVariant)
          : AppTypography.bodyMd.copyWith(color: AppColors.onSurfaceVariant),
    );

    if (!widget.canManage) {
      return ResponsiveBuilder(
        mobile: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Produksi Borongan', style: AppTypography.headlineLg),
            const SizedBox(height: AppSpacing.gutterXs),
            subtitle,
          ],
        ),
        tablet: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Produksi Borongan', style: AppTypography.headlineLg),
            const SizedBox(height: AppSpacing.gutterXs),
            subtitle,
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
                  Expanded(child: subtitle),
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
                    subtitle,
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
}
