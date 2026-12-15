import 'package:flutter/material.dart';
import 'package:flutter_hris_app/core/components/app_empty_card.dart';
import 'package:flutter_hris_app/core/theme/app_theme.dart';
import 'package:flutter_hris_app/modules/overtime/domain/entity/overtime_request.dart';
import 'package:flutter_hris_app/modules/overtime/presentation/provider/overtime_provider.dart';
import 'package:flutter_hris_app/modules/overtime/presentation/widget/overtime_detail_dialog.dart';
import 'package:flutter_hris_app/modules/overtime/presentation/widget/overtime_form_dialog.dart';
import 'package:flutter_hris_app/modules/overtime/presentation/widget/overtime_request_card.dart';
import 'package:provider/provider.dart';

/// Layar lembur karyawan (self-service): ringkasan lembur pribadi,
/// riwayat pengajuan terbaru, dan tombol Ajukan Lembur.
/// Mengikuti stitch lembur_karyawan mobile/web. Tanpa setState;
/// state UI memakai ValueNotifier + Selector pada OvertimeProvider.
class OvertimeEmployeeScreen extends StatelessWidget {
  const OvertimeEmployeeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Selector<OvertimeProvider, (
      int,
      int,
      int,
      double,
      bool,
      bool,
      String?,
      List<OvertimeRequest>,
    )>(
      selector: (_, p) => (
        p.total,
        p.pendingCount,
        p.approvedCount,
        p.estimatedTotalPay,
        p.isLoadingRequests,
        p.hasLoadedRequests,
        p.requestsError,
        p.requests,
      ),
      builder: (context, state, _) {
        final (
          totalRequests,
          pendingCount,
          approvedCount,
          estimatedPay,
          isLoading,
          hasLoaded,
          error,
          requests,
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
                        _buildQuickActionButton(context),
                        const SizedBox(height: AppSpacing.gutterLg),
                        _buildSummaryCards(
                          totalRequests,
                          pendingCount,
                          approvedCount,
                          estimatedPay,
                        ),
                        const SizedBox(height: AppSpacing.gutterLg),
                        _buildHistorySection(
                          requests,
                          isLoading,
                          hasLoaded,
                          error,
                          context,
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
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.gutterSm,
              vertical: 4,
            ),
            decoration: BoxDecoration(
              color: AppColors.surfaceContainerLow,
              borderRadius: BorderRadius.circular(AppSpacing.radiusDefault),
              border: Border.all(color: AppColors.outlineVariant),
            ),
            child: Text(
              'KARYAWAN',
              style: AppTypography.labelSm.copyWith(
                color: AppColors.onSurface,
              ),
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
        Text(
          'Lembur',
          style: AppTypography.headlineLg,
        ),
        const SizedBox(height: AppSpacing.gutterXs),
        Text(
          'Ajukan lembur dan pantau status pengajuan Anda.',
          style: AppTypography.bodyMd.copyWith(
            color: AppColors.onSurfaceVariant,
          ),
        ),
      ],
    );
  }

  Widget _buildQuickActionButton(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 44,
      child: ElevatedButton.icon(
        onPressed: () => _handleAddRequest(context),
        icon: const Icon(Icons.add, size: 18),
        label: const Text('Ajukan Lembur'),
        style: ElevatedButton.styleFrom(
          elevation: 0,
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.onPrimary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSpacing.radiusDefault),
          ),
          textStyle: AppTypography.labelLg,
        ),
      ),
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
                label: 'Lembur Disetujui',
                value: '${_formatHours(approvedCount * 2)} Jam',
                valueColor: AppColors.onSurface,
              ),
            ),
            const SizedBox(width: AppSpacing.gutterSm),
            Expanded(
              child: _buildSummaryCard(
                label: 'Menunggu',
                value: pendingCount.toString(),
                valueColor: AppColors.statusWarning,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.gutterSm),
        Row(
          children: [
            Expanded(
              flex: 2,
              child: _buildSummaryCard(
                label: 'Estimasi Upah Lembur',
                value: 'Rp ${_formatCurrency(estimatedPay)}',
                valueColor: AppColors.primary,
                subLabel: 'Berdasarkan data pengajuan',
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
    required Color valueColor,
    String? subLabel,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusDefault),
        border: Border.all(color: AppColors.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.gutterMd),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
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
                color: valueColor,
                fontWeight: FontWeight.w700,
              ),
            ),
            if (subLabel != null) ...[
              const SizedBox(height: AppSpacing.gutterXs),
              Text(
                subLabel,
                style: AppTypography.labelSm.copyWith(
                  color: AppColors.onSurfaceVariant,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildHistorySection(
    List<OvertimeRequest> requests,
    bool isLoading,
    bool hasLoaded,
    String? error,
    BuildContext context,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Pengajuan Terakhir',
              style: AppTypography.titleMd,
            ),
            TextButton(
              onPressed: () => _handleViewAll(context, requests),
              child: const Text('Lihat Semua Pengajuan'),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.gutterMd),
        if (requests.isEmpty && (isLoading || !hasLoaded))
          const SizedBox(
            height: 200,
            child: Center(
              child: CircularProgressIndicator(
                color: AppColors.primary,
              ),
            ),
          )
        else if (error != null && requests.isEmpty)
          AppEmptyCard(
            message: 'Gagal memuat riwayat lembur.\n$error',
            actionLabel: 'Coba Lagi',
            onAction: () =>
                context.read<OvertimeProvider>().refreshRequests(),
          )
        else if (requests.isEmpty)
          const AppEmptyCard(
            message: 'Belum ada pengajuan lembur.',
          )
        else ...[
          for (var i = 0; i < requests.length; i++) ...[
            if (i > 0) const SizedBox(height: AppSpacing.gutterSm),
            OvertimeRequestCard(
              request: requests[i],
              showActions: true,
              onDetail: () => _handleViewDetail(context, requests[i]),
              onApprove: null,
              onReject: null,
              onCancel: () => _handleCancelRequest(context, requests[i]),
            ),
          ],
        ],
      ],
    );
  }

  int _formatHours(int approvedCount) {
    return approvedCount * 2;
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

  void _handleAddRequest(BuildContext context) async {
    final draft = await showOvertimeFormDialog(
      context: context,
      isAdmin: false,
    );
    if (draft == null) return;
    if (!context.mounted) return;
    final ok = await context.read<OvertimeProvider>().createOvertimeRequest(
      draft,
    );
    if (!ok || !context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(content: Text('Pengajuan lembur berhasil dikirim')),
      );
  }

  void _handleViewDetail(BuildContext context, OvertimeRequest request) async {
    if (!context.mounted) return;
    await showOvertimeDetailDialog(
      context: context,
      request: request,
      canManage: false,
    );
  }

  void _handleViewAll(BuildContext context, List<OvertimeRequest> requests) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text('${requests.length} pengajuan ditampilkan')),
      );
  }

  void _handleCancelRequest(
    BuildContext context,
    OvertimeRequest request,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Batalkan Pengajuan Lembur?'),
        content: const Text(
          'Pengajuan ini akan dibatalkan dan tidak dapat diproses lebih lanjut.',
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
    final ok = await context
        .read<OvertimeProvider>()
        .cancelOvertimeRequest(request.id);
    if (!ok || !context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(content: Text('Pengajuan lembur berhasil dibatalkan')),
      );
  }
}
