import 'package:flutter/material.dart';
import 'package:flutter_hris_app/core/theme/app_theme.dart';

enum WebFooterType { normal, bordered }

/// Kartu indikator loading seragam untuk tab Data Karyawan & Akun Login.
class EmployeeLoadingCard extends StatelessWidget {
  const EmployeeLoadingCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.section),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(color: AppColors.outlineVariant),
      ),
      child: const Center(
        child: CircularProgressIndicator(color: AppColors.primary),
      ),
    );
  }
}

/// Footer infinite scroll untuk tampilan mobile pada semua halaman.
class MobileInfinitePaginationFooter extends StatelessWidget {
  final bool isLoadingMore;
  final bool hasMore;
  final int visibleCount;
  final int totalCount;
  final String loadingText;
  final VoidCallback onLoadMore;

  const MobileInfinitePaginationFooter({
    super.key,
    required this.isLoadingMore,
    required this.hasMore,
    required this.visibleCount,
    required this.totalCount,
    required this.loadingText,
    required this.onLoadMore,
  });

  @override
  Widget build(BuildContext context) {
    if (isLoadingMore) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.gutterMd),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(width: AppSpacing.gutterSm),
            Text(
              loadingText,
              style: AppTypography.labelSm.copyWith(
                color: AppColors.onSurfaceVariant,
              ),
            ),
          ],
        ),
      );
    }

    if (hasMore) {
      return Center(
        child: OutlinedButton(
          onPressed: onLoadMore,
          style: OutlinedButton.styleFrom(
            minimumSize: const Size(0, 40),
            backgroundColor: AppColors.surface,
            side: const BorderSide(color: AppColors.outlineVariant),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppSpacing.radiusDefault),
            ),
          ),
          child: Text(
            'Muat Lebih Banyak ($visibleCount/$totalCount)',
            style: AppTypography.labelSm.copyWith(color: AppColors.onSurface),
          ),
        ),
      );
    }

    return SizedBox(height: AppSpacing.gutterXs);
  }
}

/// Footer pagination per halaman untuk tampilan tablet & desktop.
class WebPaginationFooter extends StatelessWidget {
  final int currentPage;
  final int totalPages;
  final int visibleCount;
  final int totalCount;
  final int limit;
  final bool isLoading;
  final bool hasPreviousPage;
  final bool hasNextPage;
  final Function(int) onPreviousPage;
  final Function(int) onNextPage;
  final ValueChanged<int> onGoToPage;
  final WebFooterType type;

  const WebPaginationFooter({
    super.key,
    required this.currentPage,
    required this.totalPages,
    required this.visibleCount,
    required this.totalCount,
    required this.limit,
    required this.isLoading,
    required this.hasPreviousPage,
    required this.hasNextPage,
    required this.onPreviousPage,
    required this.onNextPage,
    required this.onGoToPage,
    this.type = WebFooterType.normal,
  });

  String get _summary {
    if (visibleCount == 0 || totalCount == 0) {
      return 'Menampilkan 0 dari $totalCount';
    }

    final start = ((currentPage - 1) * limit) + 1;
    final end = start + visibleCount - 1;
    return 'Menampilkan $start–$end dari $totalCount';
  }

  List<int> _visiblePageNumbers() {
    const maxButtons = 5;
    if (totalPages <= maxButtons) {
      return List.generate(totalPages, (index) => index + 1);
    }
    var start = currentPage - 2;
    var end = currentPage + 2;
    if (start < 1) {
      start = 1;
      end = maxButtons;
    } else if (end > totalPages) {
      end = totalPages;
      start = totalPages - maxButtons + 1;
    }
    return [for (var p = start; p <= end; p++) p];
  }

  @override
  Widget build(BuildContext context) {
    final canPrev = hasPreviousPage && !isLoading;
    final canNext = hasNextPage && !isLoading;
    final pageNumbers = _visiblePageNumbers();

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.gutterLg,
        vertical: AppSpacing.gutterMd,
      ),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: type == WebFooterType.normal
            ? Border(top: BorderSide(color: AppColors.outlineVariant))
            : Border.all(color: AppColors.outlineVariant),
        borderRadius: type == WebFooterType.bordered
            ? BorderRadius.circular(AppSpacing.radiusDefault)
            : null,
      ),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: AppSpacing.gutterMd,
        runSpacing: AppSpacing.gutterSm,
        children: [
          Text(
            _summary,
            style: AppTypography.labelSm.copyWith(
              color: AppColors.onSurfaceVariant,
            ),
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              OutlinedButton(
                onPressed: canPrev
                    ? () => onPreviousPage(currentPage - 1)
                    : null,
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(0, 36),
                  backgroundColor: canPrev
                      ? AppColors.surface
                      : AppColors.surfaceContainerLow,
                  side: const BorderSide(color: AppColors.outlineVariant),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(
                      AppSpacing.radiusDefault,
                    ),
                  ),
                ),
                child: Text(
                  'Sebelumnya',
                  style: AppTypography.labelSm.copyWith(
                    color: canPrev
                        ? AppColors.onSurface
                        : AppColors.onSurfaceVariant,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.gutterSm),
              ...pageNumbers.map((pageNumber) {
                final isCurrent = pageNumber == currentPage;
                return Padding(
                  padding: const EdgeInsets.only(right: AppSpacing.gutterXs),
                  child: InkWell(
                    onTap: isCurrent || isLoading
                        ? null
                        : () => onGoToPage(pageNumber),
                    borderRadius: BorderRadius.circular(
                      AppSpacing.radiusDefault,
                    ),
                    child: Container(
                      constraints: const BoxConstraints(
                        minWidth: 36,
                        minHeight: 36,
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.gutterSm,
                      ),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: isCurrent
                            ? AppColors.primary
                            : AppColors.surface,
                        borderRadius: BorderRadius.circular(
                          AppSpacing.radiusDefault,
                        ),
                        border: Border.all(
                          color: isCurrent
                              ? AppColors.primary
                              : AppColors.outlineVariant,
                        ),
                      ),
                      child: Text(
                        '$pageNumber',
                        style: AppTypography.labelSm.copyWith(
                          color: isCurrent
                              ? AppColors.onPrimary
                              : AppColors.onSurface,
                        ),
                      ),
                    ),
                  ),
                );
              }),
              const SizedBox(width: AppSpacing.gutterXs),
              OutlinedButton(
                onPressed: canNext ? () => onNextPage(currentPage + 1) : null,
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(0, 36),
                  backgroundColor: canNext
                      ? AppColors.surface
                      : AppColors.surfaceContainerLow,
                  side: const BorderSide(color: AppColors.outlineVariant),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(
                      AppSpacing.radiusDefault,
                    ),
                  ),
                ),
                child: Text(
                  'Berikutnya',
                  style: AppTypography.labelSm.copyWith(
                    color: canNext
                        ? AppColors.onSurface
                        : AppColors.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
