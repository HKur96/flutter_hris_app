import 'package:flutter/material.dart';
import 'package:flutter_hris_app/core/components/app_empty_card.dart';
import 'package:flutter_hris_app/core/shared/builder/responsive_builder.dart';
import 'package:flutter_hris_app/core/shared/pagination_footer.dart';
import 'package:flutter_hris_app/core/theme/app_theme.dart';
import 'package:flutter_hris_app/modules/piece_rate/domain/entity/piece_rate_enums.dart';
import 'package:flutter_hris_app/modules/piece_rate/domain/entity/piece_rate_entry.dart';
import 'package:flutter_hris_app/modules/piece_rate/domain/entity/piece_rate_item.dart';
import 'package:flutter_hris_app/modules/piece_rate/presentation/provider/piece_rate_provider.dart';
import 'package:flutter_hris_app/modules/piece_rate/presentation/widget/my_piece_rate_entry_card.dart';
import 'package:flutter_hris_app/modules/piece_rate/presentation/widget/my_piece_rate_entry_row.dart';
import 'package:flutter_hris_app/modules/piece_rate/presentation/widget/my_piece_rate_filter_bar.dart';
import 'package:flutter_hris_app/modules/piece_rate/presentation/widget/my_piece_rate_rate_card.dart';
import 'package:flutter_hris_app/modules/piece_rate/presentation/widget/my_piece_rate_rate_row.dart';
import 'package:flutter_hris_app/modules/piece_rate/presentation/widget/my_piece_rate_summary_cards.dart';
import 'package:provider/provider.dart';

/// Layar Hasil Borongan Saya (self-service karyawan, read-only):
/// filter periode Bulan Ini / 7 Hari / Pilih Tanggal, dua kartu ringkasan,
/// dan tab Riwayat Pekerjaan Saya & Daftar Tarif Berlaku — mengikuti
/// stitch hasil_borongan_saya mobile/web. Tanpa `setState`; state UI
/// memakai [ValueNotifier]. Data entri dibatasi backend ke milik karyawan
/// yang sedang login.
class MyPieceRateView extends StatefulWidget {
  const MyPieceRateView({super.key});

  @override
  State<MyPieceRateView> createState() => _MyPieceRateViewState();
}

class _MyPieceRateViewState extends State<MyPieceRateView> {
  final _activeTabNotifier = ValueNotifier<PieceRateTab>(PieceRateTab.entries);
  final _quickRangeNotifier = ValueNotifier<PieceRateQuickRange?>(
    PieceRateQuickRange.thisMonth,
  );

  PieceRateProvider get _provider => context.read<PieceRateProvider>();

  @override
  void initState() {
    super.initState();
    final range = PieceRateQuickRange.thisMonth.rangeEndingToday(
      DateTime.now(),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _provider.getEntries(
        search: '',
        page: 1,
        startDate: range.start,
        endDate: range.end,
        clearEmployee: true,
        clearItem: true,
        limit: 50,
      );
      _provider.getItemOptions();
    });
  }

  @override
  void dispose() {
    _activeTabNotifier.dispose();
    _quickRangeNotifier.dispose();
    super.dispose();
  }

  void _applyQuickRange(PieceRateQuickRange range) {
    _quickRangeNotifier.value = range;
    final picked = range.rangeEndingToday(DateTime.now());
    _provider.getEntries(page: 1, startDate: picked.start, endDate: picked.end);
  }

  Future<void> _pickCustomDate() async {
    final now = DateTime.now();
    final monthRange = PieceRateQuickRange.thisMonth.rangeEndingToday(now);
    final initialStart = _provider.entryStartDate ?? monthRange.start ?? now;
    final initialEnd = _provider.entryEndDate ?? monthRange.end ?? now;
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020, 1, 1),
      lastDate: DateTime(now.year + 2, 12, 31),
      initialDateRange: DateTimeRange(start: initialStart, end: initialEnd),
      locale: const Locale('id', 'ID'),
    );
    if (picked == null || !mounted) return;
    _quickRangeNotifier.value = null;
    _provider.getEntries(page: 1, startDate: picked.start, endDate: picked.end);
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surfaceContainerLow,
      child: ResponsiveBuilder(
        mobile: _buildPage(
          maxWidth: double.infinity,
          padding: AppSpacing.gutterLg,
          sectionGap: AppSpacing.gutterLg,
        ),
        tablet: _buildPage(
          maxWidth: 1040,
          padding: AppSpacing.gutterXl,
          sectionGap: AppSpacing.gutterXl,
        ),
      ),
    );
  }

  Widget _buildPage({
    required double maxWidth,
    required double padding,
    required double sectionGap,
  }) {
    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxWidth),
      child: SingleChildScrollView(
        padding: EdgeInsets.all(padding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildHeader(),
            SizedBox(height: sectionGap),
            const MyPieceRateSummaryCards(),
            SizedBox(height: sectionGap),
            _buildTabs(),
            const SizedBox(height: AppSpacing.gutterLg),
            ValueListenableBuilder<PieceRateTab>(
              valueListenable: _activeTabNotifier,
              builder: (_, tab, _) {
                return tab == PieceRateTab.entries
                    ? _buildHistorySection()
                    : _buildRatesSection();
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    final filterBar = MyPieceRateFilterBar(
      quickRangeNotifier: _quickRangeNotifier,
      onQuickRangeSelected: _applyQuickRange,
      onPickCustomDate: _pickCustomDate,
    );
    return ResponsiveBuilder(
      mobile: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('Hasil Borongan Saya', style: AppTypography.headlineLg),
          const SizedBox(height: AppSpacing.gutterSm),
          filterBar,
        ],
      ),
      tablet: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Text('Hasil Borongan Saya', style: AppTypography.headlineLg),
          ),
          const SizedBox(width: AppSpacing.gutterMd),
          filterBar,
        ],
      ),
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
                  child: tabButton(PieceRateTab.entries, 'Riwayat Saya', 44),
                ),
                Expanded(
                  child: tabButton(PieceRateTab.items, 'Daftar Tarif', 44),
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
                tabButton(PieceRateTab.entries, 'Riwayat Pekerjaan Saya', 40),
                const SizedBox(width: AppSpacing.gutterXl),
                tabButton(PieceRateTab.items, 'Daftar Tarif Berlaku', 40),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildHistorySection() {
    return Selector<
      PieceRateProvider,
      (bool, bool, String?, List<PieceRateEntry>)
    >(
      selector: (_, p) =>
          (p.isLoadingEntries, p.hasLoadedEntries, p.entriesError, p.entries),
      builder: (_, state, _) {
        final (isLoading, hasLoaded, error, entries) = state;
        if (entries.isEmpty && (isLoading || !hasLoaded)) {
          return const EmployeeLoadingCard();
        }
        if (error != null && entries.isEmpty) {
          return AppEmptyCard(
            message: 'Gagal memuat hasil borongan.\n$error',
            actionLabel: 'Coba Lagi',
            onAction: () => _provider.refreshEntries(),
          );
        }
        if (entries.isEmpty) {
          return const AppEmptyCard(
            message: 'Belum ada hasil borongan pada periode ini.',
          );
        }
        return ResponsiveBuilder(
          mobile: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < entries.length; i++) ...[
                if (i > 0) const SizedBox(height: AppSpacing.gutterSm),
                MyPieceRateEntryCard(entry: entries[i]),
              ],
            ],
          ),
          tablet: Container(
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(AppSpacing.radiusDefault),
              border: Border.all(color: AppColors.outlineVariant),
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var i = 0; i < entries.length; i++) ...[
                  if (i > 0)
                    const Divider(
                      height: 1,
                      thickness: 1,
                      color: AppColors.outlineVariant,
                    ),
                  MyPieceRateEntryRow(entry: entries[i]),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildRatesSection() {
    return Selector<PieceRateProvider, (bool, bool, List<PieceRateItem>)>(
      selector: (_, p) =>
          (p.isLoadingItemOptions, p.hasLoadedItemOptions, p.activeItemOptions),
      builder: (_, state, _) {
        final (isLoading, hasLoaded, items) = state;
        if (items.isEmpty && (isLoading || !hasLoaded)) {
          return const EmployeeLoadingCard();
        }
        if (items.isEmpty) {
          return const AppEmptyCard(
            message: 'Belum ada tarif borongan yang berlaku.',
          );
        }
        return ResponsiveBuilder(
          mobile: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < items.length; i++) ...[
                if (i > 0) const SizedBox(height: AppSpacing.gutterSm),
                MyPieceRateRateCard(item: items[i]),
              ],
            ],
          ),
          tablet: Container(
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(AppSpacing.radiusDefault),
              border: Border.all(color: AppColors.outlineVariant),
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var i = 0; i < items.length; i++) ...[
                  if (i > 0)
                    const Divider(
                      height: 1,
                      thickness: 1,
                      color: AppColors.outlineVariant,
                    ),
                  MyPieceRateRateRow(item: items[i]),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}
