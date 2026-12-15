import 'package:flutter/material.dart';
import 'package:flutter_hris_app/core/components/app_empty_card.dart';
import 'package:flutter_hris_app/core/shared/pagination_footer.dart';
import 'package:flutter_hris_app/core/theme/app_theme.dart';
import 'package:flutter_hris_app/modules/overtime/domain/entity/overtime_enums.dart';
import 'package:flutter_hris_app/modules/overtime/domain/entity/overtime_request.dart';
import 'package:flutter_hris_app/modules/overtime/presentation/provider/overtime_provider.dart';
import 'package:flutter_hris_app/modules/overtime/presentation/widget/overtime_detail_dialog.dart';
import 'package:flutter_hris_app/modules/overtime/presentation/widget/overtime_filter_bar.dart';
import 'package:flutter_hris_app/modules/overtime/presentation/widget/overtime_status_pill.dart';
import 'package:provider/provider.dart';

/// Layar riwayat lembur admin: daftar historis pengajuan lembur karyawan
/// dengan filter karyawan, status, dan rentang tanggal.
/// Mengikuti stitch riwayat_lembur_admin mobile/web. Tanpa setState.
class OvertimeHistoryScreen extends StatefulWidget {
  const OvertimeHistoryScreen({super.key});

  @override
  State<OvertimeHistoryScreen> createState() => _OvertimeHistoryScreenState();
}

class _OvertimeHistoryScreenState extends State<OvertimeHistoryScreen> {
  final _searchController = TextEditingController();
  final _employeeIdNotifier = ValueNotifier<String?>(null);
  final _statusNotifier = ValueNotifier<OvertimeStatus?>(null);
  final _startDateNotifier = ValueNotifier<DateTime?>(null);
  final _endDateNotifier = ValueNotifier<DateTime?>(null);

  OvertimeProvider get _provider => context.read<OvertimeProvider>();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _provider.getOvertimeRequests(
        employeeId: null,
        status: null,
        startDate: null,
        endDate: null,
        limit: 20,
        page: 1,
      );
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _employeeIdNotifier.dispose();
    _statusNotifier.dispose();
    _startDateNotifier.dispose();
    _endDateNotifier.dispose();
    super.dispose();
  }

  void _handleApplyFilters() {
    _provider.applyFilters(
      search: _searchController.text.trim().isEmpty
          ? null
          : _searchController.text.trim(),
      employeeId: _employeeIdNotifier.value,
      status: _statusNotifier.value,
      startDate: _startDateNotifier.value,
      endDate: _endDateNotifier.value,
    );
  }

  void _handleClearFilters() {
    _searchController.clear();
    _employeeIdNotifier.value = null;
    _statusNotifier.value = null;
    _startDateNotifier.value = null;
    _endDateNotifier.value = null;
    _provider.applyFilters(
      search: '',
      clearEmployee: true,
      clearStatus: true,
      clearStartDate: true,
      clearEndDate: true,
    );
  }

  void _handleViewDetail(OvertimeRequest request) {
    showOvertimeDetailDialog(
      context: context,
      request: request,
      canManage: false,
    );
  }

  String _formatCurrency(double value) {
    final intValue = value.round();
    final intPart = intValue.toString();
    final result = StringBuffer();
    for (int i = 0; i < intPart.length; i++) {
      if (i > 0 && (intPart.length - i) % 3 == 0) {
        result.write('.');
      }
      result.write(intPart[i]);
    }
    return result.toString();
  }

  @override
  Widget build(BuildContext context) {
    return Selector<OvertimeProvider, (
      int,
      List<OvertimeRequest>,
      bool,
      bool,
      String?,
      int,
      int,
      int,
      bool,
      bool,
    )>(
      selector: (_, p) => (
        p.total,
        p.requests,
        p.isLoadingRequests,
        p.hasLoadedRequests,
        p.requestsError,
        p.currentPage,
        p.totalPages,
        p.limit,
        p.hasNextPage,
        p.hasPreviousPage,
      ),
      builder: (context, state, _) {
        final (
          totalRequests,
          requests,
          isLoading,
          hasLoaded,
          error,
          currentPage,
          totalPages,
          limit,
          hasNextPage,
          hasPreviousPage,
        ) = state;

        return Scaffold(
          backgroundColor: AppColors.surfaceContainerLow,
          body: SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildHeader(context),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(AppSpacing.gutterLg),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _buildPageHeader(),
                        const SizedBox(height: AppSpacing.gutterLg),
                        _buildFilterBar(),
                        const SizedBox(height: AppSpacing.gutterLg),
                        _buildDataSection(
                          requests,
                          isLoading,
                          hasLoaded,
                          error,
                          totalRequests,
                          currentPage,
                          totalPages,
                          limit,
                          hasNextPage,
                          hasPreviousPage,
                        ),
                        const SizedBox(height: AppSpacing.gutterLg),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.gutterLg,
        vertical: AppSpacing.gutterMd,
      ),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border(
          bottom: BorderSide(color: AppColors.outlineVariant),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Sixbox Tailor Studio',
                  style: AppTypography.titleMd.copyWith(
                    color: AppColors.onSurface,
                  ),
                ),
                const SizedBox(height: AppSpacing.gutterXs),
                Text(
                  'Approval · Lembur',
                  style: AppTypography.labelSm.copyWith(
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPageHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Text(
              'Riwayat Lembur',
              style: AppTypography.headlineLg,
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.gutterXs),
        Text(
          'Riwayat seluruh pengajuan lembur karyawan.',
          style: AppTypography.bodyMd.copyWith(
            color: AppColors.onSurfaceVariant,
          ),
        ),
      ],
    );
  }

  Widget _buildFilterBar() {
    return OvertimeFilterBar(
      employeeId: _employeeIdNotifier.value,
      employeeLabel: 'Pilih karyawan',
      onEmployeeChanged: (value) {
        _employeeIdNotifier.value = value;
      },
      status: _statusNotifier.value,
      onStatusChanged: (value) {
        _statusNotifier.value = value;
      },
      startDate: _startDateNotifier.value,
      endDate: _endDateNotifier.value,
      onStartDateChanged: (value) {
        _startDateNotifier.value = value;
      },
      onEndDateChanged: (value) {
        _endDateNotifier.value = value;
      },
      searchQuery: _searchController.text,
      onSearchChanged: (value) {
        _searchController.text = value;
      },
      onClearFilters: _handleClearFilters,
      showSearch: true,
    );
  }

  Widget _buildDataSection(
    List<OvertimeRequest> requests,
    bool isLoading,
    bool hasLoaded,
    String? error,
    int totalCount,
    int currentPage,
    int totalPages,
    int limit,
    bool hasNextPage,
    bool hasPreviousPage,
  ) {
    if (requests.isEmpty && (isLoading || !hasLoaded)) {
      return const SizedBox(
        height: 300,
        child: Center(
          child: CircularProgressIndicator(color: AppColors.primary),
        ),
      );
    }

    if (error != null && requests.isEmpty) {
      return AppEmptyCard(
        message: 'Gagal memuat riwayat lembur.\n$error',
        actionLabel: 'Coba Lagi',
        onAction: _handleApplyFilters,
      );
    }

    if (requests.isEmpty) {
      return AppEmptyCard(
        message: 'Belum ada riwayat lembur',
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildTable(requests),
        const SizedBox(height: AppSpacing.gutterMd),
        WebPaginationFooter(
          currentPage: currentPage,
          totalPages: totalPages,
          visibleCount: requests.length,
          totalCount: totalCount,
          limit: limit,
          isLoading: isLoading,
          hasPreviousPage: hasPreviousPage,
          hasNextPage: hasNextPage,
          onPreviousPage: (_) => _provider.previousPage(),
          onNextPage: (_) => _provider.nextPage(),
          onGoToPage: _provider.goToPage,
          type: WebFooterType.normal,
        ),
      ],
    );
  }

  Widget _buildTable(List<OvertimeRequest> requests) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusDefault),
        border: Border.all(color: AppColors.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            decoration: BoxDecoration(
              color: AppColors.surfaceContainerLow,
              border: Border(
                bottom: BorderSide(color: AppColors.outlineVariant),
              ),
            ),
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.gutterLg,
              vertical: AppSpacing.gutterMd,
            ),
            child: Row(
              children: [
                _buildTableHeaderCell('Karyawan', flex: 3),
                _buildTableHeaderCell('Tanggal Lembur', flex: 2),
                _buildTableHeaderCell('Jam Mulai', flex: 1),
                _buildTableHeaderCell('Jam Selesai', flex: 1),
                _buildTableHeaderCell('Durasi', flex: 1),
                _buildTableHeaderCell('Estimasi Upah', flex: 1),
                _buildTableHeaderCell('Alasan', flex: 2),
                _buildTableHeaderCell('Status', flex: 1),
                _buildTableHeaderCell('Detail', flex: 1, isAction: true),
              ],
            ),
          ),
          ...requests.map(
            (request) => Container(
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(color: AppColors.outlineVariant),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.gutterLg,
                        vertical: AppSpacing.gutterMd,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            request.employeeName.isNotEmpty
                                ? request.employeeName
                                : request.employeeId,
                            style: AppTypography.labelLg,
                          ),
                          const SizedBox(height: AppSpacing.gutterXs),
                          Text(
                            request.employeeNik,
                            style: AppTypography.monoSm.copyWith(
                              color: AppColors.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 2,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.gutterMd,
                        vertical: AppSpacing.gutterMd,
                      ),
                      child: Text(
                        _formatDate(request.overtimeDate),
                        style: AppTypography.bodyMd,
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 1,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.gutterMd,
                        vertical: AppSpacing.gutterMd,
                      ),
                      child: Text(
                        _formatTime(request.startTime),
                        style: AppTypography.bodyMd,
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 1,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.gutterMd,
                        vertical: AppSpacing.gutterMd,
                      ),
                      child: Text(
                        _formatTime(request.endTime),
                        style: AppTypography.bodyMd,
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 1,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.gutterMd,
                        vertical: AppSpacing.gutterMd,
                      ),
                      child: Text(
                        request.durationLabel,
                        style: AppTypography.labelLg.copyWith(
                          color: AppColors.onSurface,
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 1,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.gutterMd,
                        vertical: AppSpacing.gutterMd,
                      ),
                      child: Text(
                        'Rp ${_formatCurrency(request.estimatedOvertimePay ?? 0)}',
                        style: AppTypography.labelLg.copyWith(
                          color: AppColors.onSurface,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 2,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.gutterMd,
                        vertical: AppSpacing.gutterMd,
                      ),
                      child: Text(
                        request.reason,
                        style: AppTypography.bodyMd.copyWith(
                          color: AppColors.onSurfaceVariant,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 1,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.gutterMd,
                        vertical: AppSpacing.gutterMd,
                      ),
                      child: OvertimeStatusPill.fromStatus(request.status),
                    ),
                  ),
                  Expanded(
                    flex: 1,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.gutterLg,
                        vertical: AppSpacing.gutterMd,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          InkWell(
                            onTap: () => _handleViewDetail(request),
                            borderRadius: BorderRadius.circular(
                              AppSpacing.radiusDefault,
                            ),
                            child: Container(
                              height: 32,
                              alignment: Alignment.center,
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.gutterSm,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.surface,
                                borderRadius: BorderRadius.circular(
                                  AppSpacing.radiusDefault,
                                ),
                                border: Border.all(
                                  color: AppColors.outlineVariant,
                                ),
                              ),
                              child: Text(
                                'Detail',
                                style: AppTypography.labelSm.copyWith(
                                  color: AppColors.onSurface,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTableHeaderCell(
    String label, {
    required int flex,
    bool isAction = false,
  }) {
    return Expanded(
      flex: flex,
      child: Text(
        label,
        style: AppTypography.labelSm.copyWith(
          color: AppColors.onSurfaceVariant,
          fontWeight: FontWeight.w600,
        ),
        textAlign: isAction ? TextAlign.right : TextAlign.left,
      ),
    );
  }

  String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    final year = date.year;
    return '$day $month $year';
  }

  String _formatTime(DateTime time) {
    final hour = time.hour.toString().padLeft(2, '0');
    final minute = time.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }
}
