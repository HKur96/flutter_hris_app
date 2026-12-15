import 'package:flutter/material.dart';
import 'package:flutter_hris_app/core/components/app_empty_card.dart';
import 'package:flutter_hris_app/core/shared/pagination_footer.dart';
import 'package:flutter_hris_app/core/theme/app_theme.dart';
import 'package:flutter_hris_app/modules/overtime/domain/entity/overtime_enums.dart';
import 'package:flutter_hris_app/modules/overtime/domain/entity/overtime_request.dart';
import 'package:flutter_hris_app/modules/overtime/presentation/provider/overtime_provider.dart';
import 'package:flutter_hris_app/modules/overtime/presentation/widget/overtime_detail_dialog.dart';
import 'package:flutter_hris_app/modules/overtime/presentation/widget/overtime_filter_bar.dart';
import 'package:flutter_hris_app/modules/overtime/presentation/widget/overtime_form_dialog.dart';
import 'package:flutter_hris_app/modules/overtime/presentation/widget/overtime_request_card.dart';
import 'package:provider/provider.dart';

/// Layar manajemen lembur admin: KPI ringkasan, filter, daftar pengajuan
/// dalam tabel dengan aksi Setujui / Tolak / Detail / Batalkan.
/// Mengikuti stitch lembur_admin_pengajuan web/mobile. Tanpa setState;
/// state UI memakai ValueNotifier + Selector pada OvertimeProvider.
class OvertimeAdminScreen extends StatefulWidget {
  const OvertimeAdminScreen({super.key});

  @override
  State<OvertimeAdminScreen> createState() => _OvertimeAdminScreenState();
}

class _OvertimeAdminScreenState extends State<OvertimeAdminScreen> {
  final _activeTabNotifier = ValueNotifier<String>('pengajuan');
  final _searchController = TextEditingController();
  final _employeeIdNotifier = ValueNotifier<String?>(null);
  final _statusNotifier = ValueNotifier<OvertimeStatus?>(null);
  final _startDateNotifier = ValueNotifier<DateTime?>(null);
  final _endDateNotifier = ValueNotifier<DateTime?>(null);
  final _feedbackNotifier = ValueNotifier<String?>('');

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
    _activeTabNotifier.dispose();
    _searchController.dispose();
    _employeeIdNotifier.dispose();
    _statusNotifier.dispose();
    _startDateNotifier.dispose();
    _endDateNotifier.dispose();
    _feedbackNotifier.dispose();
    super.dispose();
  }

  void _setFeedback(String? message) {
    _feedbackNotifier.value = message;
    if (message != null) {
      Future.delayed(const Duration(seconds: 4), () {
        if (mounted) _feedbackNotifier.value = null;
      });
    }
  }

  Future<void> _handleCreateRequest() async {
    if (!mounted) return;
    final employees = await _loadEmployeeOptions();
    if (!mounted) return;
    final draft = await showOvertimeFormDialog(
      context: context,
      isAdmin: true,
      employees: employees,
    );
    if (draft == null) return;
    if (!context.mounted) return;
    final ok = await _provider.createOvertimeRequest(draft);
    if (!ok || !context.mounted) return;
    _setFeedback('Pengajuan lembur berhasil dikirim');
  }

  Future<List<Map<String, String>>> _loadEmployeeOptions() async {
    // TODO: fetch from employee provider; static fallback for now
    return const [
      {'id': 'emp-1', 'name': 'Rudi Hartono', 'nik': '3201010101010001'},
      {'id': 'emp-2', 'name': 'Budi Santoso', 'nik': '3201123456780001'},
      {'id': 'emp-3', 'name': 'Siti Aminah', 'nik': '3201123456780002'},
      {'id': 'emp-4', 'name': 'Ahmad Fauzi', 'nik': '3201123456780003'},
    ];
  }

  void _handleApprove(OvertimeRequest request) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Setujui Lembur?'),
        content: Text(
          'Anda akan menyetujui pengajuan lembur ${request.employeeName}.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Kembali'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: AppColors.onPrimary,
            ),
            child: const Text('Ya, Setujui'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    if (!context.mounted) return;
    final ok = await _provider.approveOvertimeRequest(request.id);
    if (!ok || !context.mounted) return;
    _setFeedback('Pengajuan lembur ${request.employeeName} disetujui');
  }

  void _handleReject(OvertimeRequest request) async {
    final reasonController = TextEditingController();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Tolak Pengajuan Lembur?'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Pengajuan lembur ini akan ditolak.'),
            const SizedBox(height: 12),
            TextField(
              controller: reasonController,
              maxLines: 3,
              decoration: InputDecoration(
                hintText: 'Tuliskan alasan penolakan...',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppSpacing.radiusDefault),
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Kembali'),
          ),
          FilledButton(
            onPressed: reasonController.text.trim().isEmpty
                ? null
                : () => Navigator.pop(dialogContext, true),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.statusDanger,
              foregroundColor: AppColors.onError,
            ),
            child: const Text('Tolak Pengajuan'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    if (!context.mounted) return;
    final ok = await _provider.rejectOvertimeRequest(
      id: request.id,
      reason: reasonController.text.trim(),
    );
    if (!ok || !context.mounted) return;
    _setFeedback('Pengajuan lembur ${request.employeeName} ditolak');
  }

  void _handleCancel(OvertimeRequest request) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Batalkan Pengajuan Lembur?'),
        content: const Text(
          'Pengajuan lembur ini akan dibatalkan dan tidak dapat diproses lebih lanjut.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Kembali'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.statusDanger,
              foregroundColor: AppColors.onError,
            ),
            child: const Text('Ya, Batalkan'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    if (!context.mounted) return;
    final ok = await _provider.cancelOvertimeRequest(request.id);
    if (!ok || !context.mounted) return;
    _setFeedback('Pengajuan lembur ${request.employeeName} dibatalkan');
  }

  void _handleViewDetail(OvertimeRequest request) {
    showOvertimeDetailDialog(
      context: context,
      request: request,
      canManage: true,
    );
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

  void _handlePreviousPage() {
    _provider.previousPage();
  }

  void _handleNextPage() {
    _provider.nextPage();
  }

  void _handleGoToPage(int page) {
    _provider.goToPage(page);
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
      int,
      int,
      double,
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
        p.pendingCount,
        p.approvedCount,
        p.estimatedTotalPay,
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
          pendingCount,
          approvedCount,
          estimatedPay,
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
                        _buildSummaryCards(
                          totalRequests,
                          pendingCount,
                          approvedCount,
                          estimatedPay,
                        ),
                        const SizedBox(height: AppSpacing.gutterLg),
                        _buildFilterBar(),
                        const SizedBox(height: AppSpacing.gutterLg),
                        if (_feedbackNotifier.value != null)
                          _buildFeedbackBanner(),
                        if (_feedbackNotifier.value != null)
                          const SizedBox(height: AppSpacing.gutterLg),
                        _buildDataSection(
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
                  'Konveksi & Garment',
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
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Lembur',
                    style: AppTypography.headlineLg,
                  ),
                  const SizedBox(height: AppSpacing.gutterXs),
                  Text(
                    'Pantau dan kelola pengajuan lembur karyawan.',
                    style: AppTypography.bodyMd.copyWith(
                      color: AppColors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.gutterMd),
            Expanded(
              child: SizedBox(
                height: 40,
                child: ElevatedButton.icon(
                  onPressed: _handleCreateRequest,
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('Ajukan Lembur'),
                  style: ElevatedButton.styleFrom(
                    elevation: 0,
                    backgroundColor: AppColors.primary,
                    foregroundColor: AppColors.onPrimary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(
                        AppSpacing.radiusDefault,
                      ),
                    ),
                    textStyle: AppTypography.labelLg,
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSummaryCards(
    int totalRequests,
    int pendingCount,
    int approvedCount,
    double estimatedPay,
  ) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _buildSummaryCard(
                label: 'Total Pengajuan',
                value: totalRequests.toString(),
                subLabel: 'Periode ini',
              ),
            ),
            const SizedBox(width: AppSpacing.gutterLg),
            Expanded(
              child: _buildSummaryCard(
                label: 'Menunggu Persetujuan',
                value: pendingCount.toString(),
                subLabel: 'Perlu ditinjau',
                valueColor: AppColors.statusWarning,
              ),
            ),
            const SizedBox(width: AppSpacing.gutterLg),
            Expanded(
              child: _buildSummaryCard(
                label: 'Disetujui',
                value: approvedCount.toString(),
                subLabel: 'Pengajuan disetujui',
                valueColor: AppColors.statusSuccess,
              ),
            ),
            const SizedBox(width: AppSpacing.gutterLg),
            Expanded(
              child: _buildSummaryCard(
                label: 'Estimasi Upah Lembur',
                value: 'Rp ${_formatCurrency(estimatedPay)}',
                subLabel: 'Berdasarkan data pengajuan',
                valueColor: AppColors.primary,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSummaryCard({
    required String label,
    required String value,
    required String subLabel,
    Color? valueColor,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusDefault),
        border: Border.all(color: AppColors.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.gutterLg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: AppTypography.labelSm.copyWith(
                color: AppColors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: AppSpacing.gutterXs),
            Text(
              value,
              style: AppTypography.headlineLg.copyWith(
                color: valueColor ?? AppColors.onSurface,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: AppSpacing.gutterXs),
            Text(
              subLabel,
              style: AppTypography.labelSm.copyWith(
                color: AppColors.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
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

  Widget _buildFeedbackBanner() {
    return ValueListenableBuilder<String?>(
      valueListenable: _feedbackNotifier,
      builder: (_, message, _) {
        if (message == null) return const SizedBox.shrink();
        return Container(
          padding: const EdgeInsets.all(AppSpacing.gutterMd),
          decoration: BoxDecoration(
            color: AppColors.statusSuccessBg,
            borderRadius: BorderRadius.circular(AppSpacing.radiusDefault),
            border: Border.all(color: AppColors.statusSuccessBorder),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  message,
                  style: AppTypography.bodyMd.copyWith(
                    color: AppColors.statusSuccess,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.gutterSm),
              InkWell(
                onTap: () => _setFeedback(null),
                child: Text(
                  'Tutup',
                  style: AppTypography.labelSm.copyWith(
                    color: AppColors.statusSuccess,
                    decoration: TextDecoration.underline,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDataSection(
    int totalRequests,
    List<OvertimeRequest> requests,
    bool isLoading,
    bool hasLoaded,
    String? error,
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
        message: 'Gagal memuat data pengajuan.\n$error',
        actionLabel: 'Coba Lagi',
        onAction: () => _handleApplyFilters(),
      );
    }

    if (requests.isEmpty) {
      return AppEmptyCard(
        message: 'Belum ada pengajuan lembur',
        actionLabel: 'Ajukan Lembur',
        onAction: _handleCreateRequest,
      );
    }

    final visibleCount = requests.length;
    final totalCount = totalRequests;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildTable(requests),
        const SizedBox(height: AppSpacing.gutterMd),
        WebPaginationFooter(
          currentPage: currentPage,
          totalPages: totalPages,
          visibleCount: visibleCount,
          totalCount: totalCount,
          limit: limit,
          isLoading: isLoading,
          hasPreviousPage: hasPreviousPage,
          hasNextPage: hasNextPage,
          onPreviousPage: (_) => _handlePreviousPage(),
          onNextPage: (_) => _handleNextPage(),
          onGoToPage: _handleGoToPage,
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
                _buildTableHeaderCell('Jam Lembur', flex: 2),
                _buildTableHeaderCell('Durasi', flex: 1),
                _buildTableHeaderCell('Estimasi Upah', flex: 1),
                _buildTableHeaderCell('Alasan', flex: 2),
                _buildTableHeaderCell('Status', flex: 1),
                _buildTableHeaderCell('Aksi', flex: 2, isAction: true),
              ],
            ),
          ),
          ...requests.map(
            (request) => OvertimeRequestTableRow(
              request: request,
              onDetail: () => _handleViewDetail(request),
              onApprove:
                  request.status == OvertimeStatus.pending
                      ? () => _handleApprove(request)
                      : null,
              onReject:
                  request.status == OvertimeStatus.pending
                      ? () => _handleReject(request)
                      : null,
              onCancel:
                  request.status == OvertimeStatus.approved
                      ? () => _handleCancel(request)
                      : null,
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
}
