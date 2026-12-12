import 'package:flutter/material.dart';
import 'package:flutter_hris_app/core/components/app_bottom_sheet.dart';
import 'package:flutter_hris_app/core/components/app_empty_card.dart';
import 'package:flutter_hris_app/core/components/app_search_field.dart';
import 'package:flutter_hris_app/core/shared/pagination_footer.dart';
import 'package:flutter_hris_app/core/shared/responsive_builder.dart';
import 'package:flutter_hris_app/core/theme/app_colors.dart';
import 'package:flutter_hris_app/core/theme/app_spacing.dart';
import 'package:flutter_hris_app/modules/piece_rate/domain/entity/piece_rate_enums.dart';
import 'package:flutter_hris_app/modules/piece_rate/domain/entity/piece_rate_item.dart';
import 'package:flutter_hris_app/modules/piece_rate/presentation/provider/piece_rate_provider.dart';
import 'package:flutter_hris_app/modules/piece_rate/presentation/widget/piece_rate_empty_state.dart';
import 'package:flutter_hris_app/modules/piece_rate/presentation/widget/piece_rate_item_card.dart';
import 'package:flutter_hris_app/modules/piece_rate/presentation/widget/piece_rate_item_table.dart';
import 'package:flutter_hris_app/modules/piece_rate/presentation/widget/piece_rate_toolbar.dart';
import 'package:provider/provider.dart';

class ItemsTab extends StatefulWidget {
  final bool canManage;
  final ValueNotifier<PieceRateItemStatusFilter> itemStatusNotifier;
  final TextEditingController itemSearchController;
  final Function(String value) onItemSearch;
  final Function({PieceRateItem? item}) openItemForm;
  final Function(PieceRateItem item) toggleItemActive;
  final Function(PieceRateItem item) confirmDeleteItem;

  const ItemsTab({
    super.key,
    required this.canManage,
    required this.itemStatusNotifier,
    required this.itemSearchController,
    required this.onItemSearch,
    required this.openItemForm,
    required this.toggleItemActive,
    required this.confirmDeleteItem,
  });

  @override
  State<ItemsTab> createState() => _ItemsTabState();
}

class _ItemsTabState extends State<ItemsTab> {
  PieceRateProvider get _provider => context.read<PieceRateProvider>();

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      final provider = context.read<PieceRateProvider>();

      if (!provider.hasLoadedItems && !provider.isLoadingItems) {
        provider.getItems(status: widget.itemStatusNotifier.value, page: 1);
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
  // MOBILE
  // ============================================================

  Widget _buildMobileView() {
    return Consumer<PieceRateProvider>(
      builder: (context, provider, _) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildMobileToolbar(),
            const SizedBox(height: AppSpacing.gutterLg),
            _buildItemsContent(provider, isMobile: true),
          ],
        );
      },
    );
  }

  Widget _buildMobileToolbar() {
    return Row(
      children: [
        Expanded(
          child: AppSearchField(
            controller: widget.itemSearchController,
            hintText: 'Cari item borongan...',
            onChanged: widget.onItemSearch,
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

  void _showFilterBottomSheet() {
    // Nilai sementara. Filter utama belum berubah.
    var tempStatus = widget.itemStatusNotifier.value;

    AppBottomSheet.show(
      context: context,
      title: 'Filter Item Borongan',
      content: StatefulBuilder(
        builder: (context, setModalState) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<PieceRateItemStatusFilter>(
                value: tempStatus,
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: 'Status Item',
                  border: OutlineInputBorder(),
                ),
                items: PieceRateItemStatusFilter.values.map((status) {
                  return DropdownMenuItem(
                    value: status,
                    child: Text(_statusLabel(status)),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value == null) return;

                  setModalState(() {
                    tempStatus = value;
                  });
                },
              ),
              const SizedBox(height: AppSpacing.gutterLg),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        // Reset hanya mengubah nilai sementara.
                        setModalState(() {
                          tempStatus = PieceRateItemStatusFilter.all;
                        });
                      },
                      child: const Text('Reset'),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.gutterMd),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        _applyStatusFilter(tempStatus);
                        Navigator.pop(context);
                      },
                      child: const Text('Terapkan'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.gutterMd),
            ],
          );
        },
      ),
    );
  }

  String _statusLabel(PieceRateItemStatusFilter status) {
    switch (status) {
      case PieceRateItemStatusFilter.all:
        return 'Semua Status';
      default:
        return status.name;
    }
  }

  void _applyStatusFilter(PieceRateItemStatusFilter status) {
    widget.itemStatusNotifier.value = status;

    _provider.getItems(status: status, page: 1);
  }

  // ============================================================
  // TABLET / DESKTOP
  // ============================================================

  Widget _buildWebView({required bool isDesktop}) {
    return ListenableBuilder(
      listenable: widget.itemStatusNotifier,
      builder: (context, _) {
        return Consumer<PieceRateProvider>(
          builder: (context, provider, _) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildItemsToolbar(),
                const SizedBox(height: AppSpacing.gutterXl),
                _buildItemsContent(provider, isMobile: false),
              ],
            );
          },
        );
      },
    );
  }

  Widget _buildItemsToolbar() {
    return ValueListenableBuilder<PieceRateItemStatusFilter>(
      valueListenable: widget.itemStatusNotifier,
      builder: (_, status, _) {
        return PieceRateItemsToolbar(
          searchController: widget.itemSearchController,
          onSearchChanged: widget.onItemSearch,
          status: status,
          onStatusChanged: (value) {
            if (value == null) return;

            // Tablet/Desktop: filter langsung diterapkan.
            _applyStatusFilter(value);
          },
        );
      },
    );
  }

  // ============================================================
  // CONTENT STATE
  // ============================================================

  Widget _buildItemsContent(
    PieceRateProvider provider, {
    required bool isMobile,
  }) {
    final items = provider.items;

    if (provider.isLoadingItems && items.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(AppSpacing.gutterXl),
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (provider.itemsError != null && items.isEmpty) {
      return AppEmptyCard(
        message: 'Gagal memuat katalog item.\n${provider.itemsError}',
        actionLabel: 'Coba Lagi',
        onAction: () => provider.getItems(page: 1),
      );
    }

    if (provider.hasLoadedItems && items.isEmpty) {
      return PieceRateEmptyState(
        icon: Icons.sell_outlined,
        title: 'Belum ada item borongan',
        actionLabel: widget.canManage ? 'Tambah Item Borongan' : null,
        onAction: widget.canManage ? () => widget.openItemForm() : null,
      );
    }

    if (isMobile) {
      return _buildItemsMobileList(provider);
    }

    return _buildItemsWebTable(provider);
  }

  // ============================================================
  // MOBILE LIST
  // ============================================================

  Widget _buildItemsMobileList(PieceRateProvider provider) {
    final items = provider.items;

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
                  ? () => widget.openItemForm(item: item)
                  : null,
              onToggleActive: widget.canManage
                  ? () => widget.toggleItemActive(item)
                  : null,
            ),
          ),
        ),
        MobileInfinitePaginationFooter(
          isLoadingMore: provider.isLoadingMoreItems,
          hasMore: provider.hasMoreItems,
          visibleCount: items.length,
          totalCount: provider.itemTotal,
          loadingText: 'Memuat item...',
          onLoadMore: provider.loadMoreItems,
        ),
      ],
    );
  }

  // ============================================================
  // TABLET / DESKTOP TABLE
  // ============================================================

  Widget _buildItemsWebTable(PieceRateProvider provider) {
    final items = provider.items;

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
                ? (item) => widget.openItemForm(item: item)
                : null,
            onToggleActive: widget.canManage ? widget.toggleItemActive : null,
            onDelete: widget.canManage ? widget.confirmDeleteItem : null,
          ),
          WebPaginationFooter(
            currentPage: provider.itemCurrentPage,
            totalPages: provider.itemTotalPages,
            visibleCount: items.length,
            totalCount: provider.itemTotal,
            limit: provider.itemLimit,
            isLoading: provider.isLoadingItems,
            hasPreviousPage: provider.hasItemPreviousPage,
            hasNextPage: provider.hasItemNextPage,
            onNextPage: provider.nextEntryPage,
            onPreviousPage: provider.previousEntryPage,
            onGoToPage: provider.goToItemPage,
          ),
        ],
      ),
    );
  }
}
