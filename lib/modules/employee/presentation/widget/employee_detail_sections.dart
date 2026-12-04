import 'package:flutter/material.dart';
import 'package:flutter_hris_app/core/config/enum.dart';
import 'package:flutter_hris_app/core/theme/app_theme.dart';
import 'package:flutter_hris_app/core/utils/currency_formatter.dart';
import 'package:flutter_hris_app/core/utils/date_formatter.dart';
import 'package:flutter_hris_app/modules/employee/domain/entity/employee.dart';
import 'package:flutter_hris_app/modules/employee/domain/entity/employee_user.dart';
import 'package:flutter_hris_app/modules/employee/presentation/widget/employee_status_badges.dart';

/// Card 1: Profil & Kepegawaian untuk tampilan Detail Karyawan (Mobile & Web).
class EmployeeProfileDetailCard extends StatelessWidget {
  final Employee employee;
  final bool isMobile;

  const EmployeeProfileDetailCard({
    super.key,
    required this.employee,
    required this.isMobile,
  });

  @override
  Widget build(BuildContext context) {
    final joinDateText = DateFormatter.dateTimeToString(
      employee.joinDate,
      'dd MMMM yyyy',
    );
    final items = <(String, String)>[
      if (isMobile) ...[
        ('Jabatan', employee.position),
        ('Departemen', employee.department),
        ('Email', employee.email),
        ('No. Telepon', employee.phone.isEmpty ? '-' : employee.phone),
        ('Bergabung', joinDateText),
      ] else ...[
        ('Email', employee.email),
        ('No. Telepon', employee.phone.isEmpty ? '-' : employee.phone),
        ('Departemen', employee.department),
        ('Jabatan', employee.position),
        ('Tanggal Bergabung', joinDateText),
      ],
    ];

    return Container(
      padding: EdgeInsets.all(
        isMobile ? AppSpacing.gutterLg : AppSpacing.gutterXl,
      ),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(color: AppColors.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildHeader(),
          SizedBox(
            height: isMobile ? AppSpacing.gutterMd : AppSpacing.gutterLg,
          ),
          if (isMobile)
            _buildMobileKeyValueList(items)
          else
            _buildWebGridList(items),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: EdgeInsets.only(
        bottom: isMobile ? AppSpacing.gutterMd : AppSpacing.gutterLg,
      ),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.outlineVariant)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(employee.name, style: AppTypography.titleMd),
                const SizedBox(height: 2),
                Text(
                  'NIK: ${employee.nik}',
                  style: AppTypography.monoSm.copyWith(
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

  Widget _buildMobileKeyValueList(List<(String, String)> items) {
    return Column(
      children: [
        for (var i = 0; i < items.length; i++) ...[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                items[i].$1,
                style: AppTypography.labelSm.copyWith(
                  color: AppColors.onSurfaceVariant,
                ),
              ),
              const SizedBox(width: AppSpacing.gutterMd),
              Flexible(
                child: Text(
                  items[i].$2,
                  textAlign: TextAlign.right,
                  style: AppTypography.bodyMd.copyWith(
                    color: AppColors.onSurface,
                  ),
                ),
              ),
            ],
          ),
          if (i < items.length - 1) const SizedBox(height: AppSpacing.gutterMd),
        ],
      ],
    );
  }

  Widget _buildWebGridList(List<(String, String)> items) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final useTwoCols = constraints.maxWidth >= 420;
        final itemWidth = useTwoCols
            ? (constraints.maxWidth - AppSpacing.gutterLg) / 2
            : constraints.maxWidth;

        return Wrap(
          spacing: AppSpacing.gutterLg,
          runSpacing: AppSpacing.gutterLg,
          children: items.map((item) {
            return SizedBox(
              width: itemWidth,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.$1,
                    style: AppTypography.labelSm.copyWith(
                      color: AppColors.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.gutterXs),
                  Text(
                    item.$2,
                    style: AppTypography.bodyMd.copyWith(
                      color: AppColors.onSurface,
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
        );
      },
    );
  }
}

/// Card 2: Skema Penggajian untuk tampilan Detail Karyawan (Mobile & Web).
class EmployeeCompensationDetailCard extends StatelessWidget {
  final Employee employee;
  final bool isMobile;

  const EmployeeCompensationDetailCard({
    super.key,
    required this.employee,
    required this.isMobile,
  });

  String get _additionalNote {
    return switch (employee.compensationType) {
      CompensationType.fixed => 'Gaji pokok tetap setiap periode penggajian.',
      CompensationType.performance =>
        'Dihitung otomatis dari catatan produksi borongan yang disetujui.',
      CompensationType.hybrid =>
        isMobile ? 'Ditambah upah hasil produksi borongan yang disetujui.' : 'Dihitung otomatis dari catatan produksi borongan yang disetujui.',
    };
  }

  @override
  Widget build(BuildContext context) {
    final isPerformance =
        employee.compensationType == CompensationType.performance;
    final salaryText = isPerformance
        ? 'Berdasarkan Hasil'
        : CurrencyFormatter.format(employee.baseSalary.toDouble());

    return Container(
      padding: EdgeInsets.all(
        isMobile ? AppSpacing.gutterLg : AppSpacing.gutterXl,
      ),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(color: AppColors.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: EdgeInsets.only(
              bottom: isMobile ? AppSpacing.gutterSm : AppSpacing.gutterMd,
            ),
            decoration: const BoxDecoration(
              border: Border(
                bottom: BorderSide(color: AppColors.outlineVariant),
              ),
            ),
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: AppSpacing.gutterSm,
              runSpacing: AppSpacing.gutterXs,
              children: [
                Text('Skema Penggajian', style: AppTypography.titleMd),
                EmployeePillBadge.compensation(
                  employee.compensationType,
                  detailed: !isMobile,
                ),
              ],
            ),
          ),
          SizedBox(
            height: isMobile ? AppSpacing.gutterMd : AppSpacing.gutterLg,
          ),
          if (isMobile) ...[
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: AppSpacing.gutterSm,
              runSpacing: AppSpacing.gutterXs,
              children: [
                Text(
                  isPerformance ? 'Upah Borongan' : 'Gaji Pokok Bulanan',
                  style: AppTypography.labelSm.copyWith(
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
                Text(
                  salaryText,
                  style: AppTypography.titleMd.copyWith(
                    color: AppColors.onSurface,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.gutterMd),
            Text(
              _additionalNote,
              style: AppTypography.labelSm.copyWith(
                color: AppColors.onSurfaceVariant,
              ),
            ),
          ] else
            LayoutBuilder(
              builder: (context, constraints) {
                final useTwoCols = constraints.maxWidth >= 420;
                final colWidth = useTwoCols
                    ? (constraints.maxWidth - AppSpacing.gutterLg) / 2
                    : constraints.maxWidth;

                return Wrap(
                  spacing: AppSpacing.gutterLg,
                  runSpacing: AppSpacing.gutterLg,
                  children: [
                    SizedBox(
                      width: colWidth,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isPerformance
                                ? 'Upah Borongan'
                                : 'Gaji Pokok Bulanan',
                            style: AppTypography.labelSm.copyWith(
                              color: AppColors.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.gutterXs),
                          Text(
                            salaryText,
                            style: AppTypography.titleMd.copyWith(
                              fontSize: 20,
                              height: 28 / 20,
                              color: AppColors.onSurface,
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(
                      width: colWidth,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Upah Tambahan',
                            style: AppTypography.labelSm.copyWith(
                              color: AppColors.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.gutterXs),
                          Text(
                            _additionalNote,
                            style: AppTypography.bodyMd.copyWith(
                              color: AppColors.onSurface,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),
        ],
      ),
    );
  }
}

/// Card 3: Akun Akses Aplikasi (State A belum ada akun / State B sudah ada akun).
class EmployeeAccessAccountCard extends StatelessWidget {
  final Employee employee;
  final EmployeeUser? linkedUser;
  final bool isSelf;
  final bool canManage;
  final bool isMobile;
  final VoidCallback? onCreateAccount;
  final VoidCallback? onEditOrResetAccount;
  final VoidCallback? onToggleAccountStatus;

  const EmployeeAccessAccountCard({
    super.key,
    required this.employee,
    this.linkedUser,
    this.isSelf = false,
    this.canManage = true,
    required this.isMobile,
    this.onCreateAccount,
    this.onEditOrResetAccount,
    this.onToggleAccountStatus,
  });

  @override
  Widget build(BuildContext context) {
    final hasAccount = employee.hasUser || linkedUser != null;
    final accountEmail = linkedUser?.email ?? employee.email;
    final accountRole = linkedUser?.role ?? Role.employee;
    final accountActive = linkedUser?.isActive ?? employee.isActive;

    return Container(
      padding: EdgeInsets.all(
        isMobile ? AppSpacing.gutterLg : AppSpacing.gutterXl,
      ),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(color: AppColors.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: EdgeInsets.only(
              bottom: isMobile ? AppSpacing.gutterSm : AppSpacing.gutterMd,
            ),
            decoration: const BoxDecoration(
              border: Border(
                bottom: BorderSide(color: AppColors.outlineVariant),
              ),
            ),
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: AppSpacing.gutterSm,
              runSpacing: AppSpacing.gutterXs,
              children: [
                Text('Akun Akses Aplikasi', style: AppTypography.titleMd),
                if (hasAccount && !isMobile)
                  EmployeePillBadge.accountStatus(isActive: accountActive),
              ],
            ),
          ),
          SizedBox(
            height: isMobile ? AppSpacing.gutterMd : AppSpacing.gutterLg,
          ),
          if (!hasAccount) ...[
            Text(
              'Karyawan ini belum memiliki akun untuk login ke aplikasi.',
              style: AppTypography.bodyMd.copyWith(
                color: AppColors.onSurfaceVariant,
              ),
            ),
            if (canManage) ...[
              SizedBox(
                height: isMobile ? AppSpacing.gutterMd : AppSpacing.gutterLg,
              ),
              OutlinedButton(
                onPressed: onCreateAccount,
                style: OutlinedButton.styleFrom(
                  minimumSize: Size(double.infinity, isMobile ? 44 : 40),
                  backgroundColor: AppColors.surface,
                  foregroundColor: AppColors.primary,
                  side: const BorderSide(color: AppColors.primary),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(
                      AppSpacing.radiusDefault,
                    ),
                  ),
                ),
                child: Text(
                  '+ Buatkan Akun Login',
                  style: AppTypography.labelLg.copyWith(
                    color: AppColors.primary,
                  ),
                ),
              ),
            ],
          ] else if (isMobile) ...[
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Text(
                    accountEmail,
                    style: AppTypography.bodyMd.copyWith(
                      color: AppColors.onSurface,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.gutterSm),
                EmployeePillBadge.accountStatus(isActive: accountActive),
              ],
            ),
            const SizedBox(height: AppSpacing.gutterMd),
            Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: AppSpacing.gutterSm,
              runSpacing: AppSpacing.gutterXs,
              children: [
                Text(
                  'Role:',
                  style: AppTypography.labelSm.copyWith(
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
                EmployeePillBadge.role(accountRole),
                if (isSelf)
                  const EmployeePillBadge(
                    label: 'Akun Anda',
                    tone: EmployeePillTone.neutral,
                  ),
              ],
            ),
            if (canManage) ...[
              const SizedBox(height: AppSpacing.gutterMd),
              Container(
                padding: const EdgeInsets.only(top: AppSpacing.gutterSm),
                decoration: const BoxDecoration(
                  border: Border(
                    top: BorderSide(color: AppColors.outlineVariant),
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: onEditOrResetAccount,
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(0, 44),
                          backgroundColor: AppColors.surface,
                          side: const BorderSide(
                            color: AppColors.outlineVariant,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(
                              AppSpacing.radiusDefault,
                            ),
                          ),
                        ),
                        child: Text(
                          'Edit',
                          style: AppTypography.labelSm.copyWith(
                            color: AppColors.onSurface,
                          ),
                        ),
                      ),
                    ),
                    if (!isSelf) ...[
                      const SizedBox(width: AppSpacing.gutterSm),
                      Expanded(
                        child: OutlinedButton(
                          onPressed: onToggleAccountStatus,
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size(0, 44),
                            backgroundColor: AppColors.surface,
                            side: BorderSide(
                              color: accountActive
                                  ? AppColors.statusDangerBorder
                                  : AppColors.statusSuccessBorder,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(
                                AppSpacing.radiusDefault,
                              ),
                            ),
                          ),
                          child: Text(
                            accountActive
                                ? 'Nonaktifkan Akun'
                                : 'Aktifkan Akun',
                            style: AppTypography.labelSm.copyWith(
                              color: accountActive
                                  ? AppColors.error
                                  : AppColors.primary,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ] else ...[
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Email Login',
                  style: AppTypography.labelSm.copyWith(
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: AppSpacing.gutterXs),
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        accountEmail,
                        style: AppTypography.bodyMd.copyWith(
                          color: AppColors.onSurface,
                        ),
                      ),
                    ),
                    if (isSelf) ...[
                      const SizedBox(width: AppSpacing.gutterSm),
                      const EmployeePillBadge(
                        label: 'Akun Anda',
                        tone: EmployeePillTone.neutral,
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: AppSpacing.gutterMd),
                Text(
                  'Role Akses',
                  style: AppTypography.labelSm.copyWith(
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: AppSpacing.gutterXs),
                EmployeePillBadge.role(accountRole),
              ],
            ),
            if (canManage) ...[
              const SizedBox(height: AppSpacing.gutterLg),
              Container(
                padding: const EdgeInsets.only(top: AppSpacing.gutterMd),
                decoration: const BoxDecoration(
                  border: Border(
                    top: BorderSide(color: AppColors.outlineVariant),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    OutlinedButton(
                      onPressed: onEditOrResetAccount,
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(double.infinity, 40),
                        backgroundColor: AppColors.surface,
                        side: const BorderSide(color: AppColors.outlineVariant),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(
                            AppSpacing.radiusDefault,
                          ),
                        ),
                      ),
                      child: Text(
                        'Edit',
                        style: AppTypography.labelLg.copyWith(
                          color: AppColors.onSurface,
                        ),
                      ),
                    ),
                    if (!isSelf) ...[
                      const SizedBox(height: AppSpacing.gutterSm),
                      OutlinedButton(
                        onPressed: onToggleAccountStatus,
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(double.infinity, 40),
                          backgroundColor: AppColors.surface,
                          side: BorderSide(
                            color: accountActive
                                ? AppColors.statusDangerBorder
                                : AppColors.statusSuccessBorder,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(
                              AppSpacing.radiusDefault,
                            ),
                          ),
                        ),
                        child: Text(
                          accountActive ? 'Nonaktifkan Akun' : 'Aktifkan Akun',
                          style: AppTypography.labelLg.copyWith(
                            color: accountActive
                                ? AppColors.error
                                : AppColors.primary,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ],
        ],
      ),
    );
  }
}

/// Dialog konfirmasi Nonaktifkan / Aktifkan Karyawan sesuai desain Stitch Web.
Future<bool> showEmployeeDeactivateConfirmationDialog(
  BuildContext context, {
  required Employee employee,
}) async {
  final isActivating = !employee.isActive;
  final confirmed = await showDialog<bool>(
    context: context,
    barrierDismissible: true,
    builder: (dialogContext) {
      return Dialog(
        backgroundColor: AppColors.surface,
        insetPadding: const EdgeInsets.all(AppSpacing.gutterLg),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
          side: const BorderSide(color: AppColors.outlineVariant),
        ),
        clipBehavior: Clip.antiAlias,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 440),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.all(AppSpacing.gutterXl),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isActivating
                          ? 'Aktifkan Karyawan?'
                          : 'Nonaktifkan Karyawan?',
                      style: AppTypography.titleMd.copyWith(
                        fontSize: 20,
                        height: 28 / 20,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.gutterMd),
                    Text.rich(
                      TextSpan(
                        style: AppTypography.bodyMd.copyWith(
                          color: AppColors.onSurfaceVariant,
                        ),
                        children: isActivating
                            ? [
                                const TextSpan(text: 'Status kepegawaian '),
                                TextSpan(
                                  text: employee.name,
                                  style: AppTypography.labelLg.copyWith(
                                    color: AppColors.onSurface,
                                  ),
                                ),
                                const TextSpan(
                                  text: ' akan diubah menjadi aktif kembali sehingga tampil pada daftar karyawan aktif.',
                                ),
                              ]
                            : [
                                const TextSpan(
                                  text: 'Data riwayat presensi dan penggajian ',
                                ),
                                TextSpan(
                                  text: employee.name,
                                  style: AppTypography.labelLg.copyWith(
                                    color: AppColors.onSurface,
                                  ),
                                ),
                                const TextSpan(
                                  text: ' tetap tersimpan, namun karyawan ini tidak akan muncul di daftar aktif dan akun login terkait akan otomatis dinonaktifkan.',
                                ),
                              ],
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.gutterXl,
                  vertical: AppSpacing.gutterMd,
                ),
                decoration: const BoxDecoration(
                  color: AppColors.surfaceContainerLow,
                  border: Border(
                    top: BorderSide(color: AppColors.outlineVariant),
                  ),
                ),
                child: Wrap(
                  alignment: WrapAlignment.end,
                  spacing: AppSpacing.gutterSm,
                  runSpacing: AppSpacing.gutterSm,
                  children: [
                    OutlinedButton(
                      onPressed: () => Navigator.of(dialogContext).pop(false),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(0, 40),
                        backgroundColor: AppColors.surface,
                        side: const BorderSide(color: AppColors.outlineVariant),
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.gutterLg,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(
                            AppSpacing.radiusDefault,
                          ),
                        ),
                      ),
                      child: Text(
                        'Batal',
                        style: AppTypography.labelLg.copyWith(
                          color: AppColors.onSurface,
                        ),
                      ),
                    ),
                    ElevatedButton(
                      onPressed: () => Navigator.of(dialogContext).pop(true),
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size(0, 40),
                        elevation: 0,
                        backgroundColor: isActivating
                            ? AppColors.primary
                            : AppColors.error,
                        foregroundColor: AppColors.onPrimary,
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.gutterLg,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(
                            AppSpacing.radiusDefault,
                          ),
                        ),
                      ),
                      child: Text(
                        isActivating ? 'Ya, Aktifkan' : 'Ya, Nonaktifkan',
                        style: AppTypography.labelLg.copyWith(
                          color: AppColors.onPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
  return confirmed ?? false;
}
