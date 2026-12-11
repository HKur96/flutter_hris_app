import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_hris_app/core/components/app_dropdown.dart';
import 'package:flutter_hris_app/core/components/app_text_field.dart';
import 'package:flutter_hris_app/core/config/enum.dart';
import 'package:flutter_hris_app/core/theme/app_theme.dart';
import 'package:flutter_hris_app/core/utils/currency_input_formatter.dart';
import 'package:flutter_hris_app/modules/employee/domain/entity/employee_record.dart';

/// Section Sistem Penggajian: 3 pilihan skema + field gaji pokok / catatan borongan kondisional.
class EmployeeCompensationSection extends StatelessWidget {
  final CompensationType selectedType;
  final TextEditingController salaryController;
  final ValueChanged<CompensationType> onTypeChanged;
  final bool isMobile;

  const EmployeeCompensationSection({
    super.key,
    required this.selectedType,
    required this.salaryController,
    required this.onTypeChanged,
    required this.isMobile,
  });

  static const _options = [
    (
      CompensationType.fixed,
      'Gaji Tetap (Fixed)',
      'Gaji pokok tetap setiap periode penggajian.',
    ),
    (
      CompensationType.performance,
      'Borongan (Performance)',
      'Upah dihitung 100% dari jumlah hasil produksi barang.',
    ),
    (
      CompensationType.hybrid,
      'Hybrid (Tetap + Borongan)',
      'Kombinasi gaji pokok tetap ditambah upah hasil produksi.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Sistem Penggajian', style: AppTypography.titleMd),
        if (!isMobile) ...[
          const SizedBox(height: AppSpacing.gutterXs),
          Text(
            'Pilih skema perhitungan upah yang berlaku untuk karyawan ini.',
            style: AppTypography.bodyMd.copyWith(
              color: AppColors.onSurfaceVariant,
            ),
          ),
        ],
        SizedBox(height: isMobile ? AppSpacing.gutterMd : AppSpacing.gutterLg),
        ..._options.map((option) {
          final (type, title, subtitle) = option;
          final isSelected = selectedType == type;
          return Padding(
            padding: EdgeInsets.only(
              bottom: isMobile ? AppSpacing.gutterSm : AppSpacing.gutterMd,
            ),
            child: InkWell(
              onTap: () => onTypeChanged(type),
              borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
              child: Container(
                padding: EdgeInsets.all(
                  isMobile ? AppSpacing.gutterMd : AppSpacing.gutterLg,
                ),
                decoration: BoxDecoration(
                  color: isSelected ? AppColors.primaryTint : AppColors.surface,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                  border: Border.all(
                    color: isSelected
                        ? AppColors.primary
                        : AppColors.outlineVariant,
                    width: isSelected ? 1.5 : 1,
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Icon(
                        isSelected
                            ? Icons.radio_button_checked
                            : Icons.radio_button_unchecked,
                        size: 20,
                        color: isSelected
                            ? AppColors.primary
                            : AppColors.outlineVariant,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.gutterMd),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(title, style: AppTypography.labelLg),
                          const SizedBox(height: 2),
                          Text(
                            subtitle,
                            style:
                                (isMobile
                                        ? AppTypography.labelSm
                                        : AppTypography.bodyMd)
                                    .copyWith(
                                      color: AppColors.onSurfaceVariant,
                                    ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
        const SizedBox(height: AppSpacing.gutterXs),
        if (selectedType == CompensationType.performance)
          Container(
            padding: const EdgeInsets.all(AppSpacing.gutterMd),
            decoration: BoxDecoration(
              color: AppColors.surfaceContainerLow,
              borderRadius: BorderRadius.circular(AppSpacing.radiusDefault),
              border: Border.all(color: AppColors.outlineVariant),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.info_outline,
                  size: 18,
                  color: AppColors.onSurfaceVariant,
                ),
                const SizedBox(width: AppSpacing.gutterSm),
                Expanded(
                  child: Text(
                    'Mode Borongan tidak menggunakan gaji pokok (Rp 0). Upah dihitung otomatis dari catatan produksi.',
                    style:
                        (isMobile
                                ? AppTypography.labelSm
                                : AppTypography.bodyMd)
                            .copyWith(color: AppColors.onSurfaceVariant),
                  ),
                ),
              ],
            ),
          )
        else
          AppTextField(
            label: 'Gaji Pokok (Rp)',
            isRequired: true,
            controller: salaryController,
            hintText: '3.000.000',
            keyboardType: TextInputType.number,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              CurrencyInputFormatter(),
            ],
            prefixIcon: Padding(
              padding: const EdgeInsets.only(
                left: AppSpacing.gutterMd,
                right: AppSpacing.gutterXs,
                top: AppSpacing.gutterSm,
              ),
              child: Text(
                'Rp',
                style: AppTypography.labelLg.copyWith(
                  color: AppColors.onSurfaceVariant,
                ),
              ),
            ),
            validator: (val) {
              final clean = (val ?? '').replaceAll(RegExp(r'[^0-9]'), '');
              final parsed = int.tryParse(clean);
              if (parsed == null || parsed <= 0) {
                return 'Gaji pokok wajib diisi lebih dari 0';
              }
              return null;
            },
          ),
      ],
    );
  }
}

/// Membuka dialog form untuk membuat akun login karyawan.
Future<CreateUserFormResult?> showCreateUserForm(BuildContext context) {
  return showDialog<CreateUserFormResult?>(
    context: context,
    barrierDismissible: false,
    builder: (_) => const _CreateUserDialog(),
  );
}

class _CreateUserDialog extends StatefulWidget {
  const _CreateUserDialog();

  @override
  State<_CreateUserDialog> createState() => _CreateUserDialogState();
}

class _CreateUserDialogState extends State<_CreateUserDialog> {
  final _formKey = GlobalKey<FormState>();
  final _passwordController = TextEditingController();
  Role _selectedRole = Role.employee;

  @override
  void dispose() {
    _passwordController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    Navigator.of(context).pop(
      CreateUserFormResult(
        accountRole: _selectedRole,
        initialPassword: _passwordController.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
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
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.gutterXl,
                vertical: AppSpacing.gutterLg,
              ),
              decoration: const BoxDecoration(
                border: Border(
                  bottom: BorderSide(color: AppColors.outlineVariant),
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Buat Akun Login', style: AppTypography.titleMd),
                        const SizedBox(height: AppSpacing.gutterXs),
                        Text(
                          'Tentukan role akses dan kata sandi awal karyawan.',
                          style: AppTypography.bodyMd.copyWith(
                            color: AppColors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, size: 20),
                    tooltip: 'Tutup',
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppSpacing.gutterXl),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      AppLabeledDropdown<Role>(
                        label: 'Role',
                        value: _selectedRole,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 12,
                        ),
                        items: const [
                          DropdownMenuItem(
                            value: Role.employee,
                            child: Text('KARYAWAN'),
                          ),
                          DropdownMenuItem(
                            value: Role.admin,
                            child: Text('ADMIN'),
                          ),
                          DropdownMenuItem(
                            value: Role.manager,
                            child: Text('MANAGER'),
                          ),
                        ],
                        onChanged: (val) {
                          if (val != null) {
                            setState(() => _selectedRole = val);
                          }
                        },
                      ),
                      const SizedBox(height: AppSpacing.gutterMd),
                      AppTextField(
                        label: 'Kata Sandi Awal',
                        controller: _passwordController,
                        hintText: 'Min. 6 karakter',
                        isRequired: true,
                        isPassword: true,
                        textInputAction: TextInputAction.done,
                        onSubmitted: (_) => _submit(),
                        validator: (val) {
                          if (val == null || val.trim().length < 6) {
                            return 'Kata sandi minimal 6 karakter';
                          }
                          return null;
                        },
                      ),
                    ],
                  ),
                ),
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
                    onPressed: () => Navigator.of(context).pop(),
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
                    onPressed: _submit,
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(0, 40),
                      elevation: 0,
                      backgroundColor: AppColors.primary,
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
                      'Buat Akun',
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
  }
}

/// Section Quick Account Provisioning (khusus mode Tambah Karyawan).
class EmployeeQuickAccountSection extends StatelessWidget {
  final bool enabled;
  final Role selectedRole;
  final TextEditingController passwordController;
  final bool obscurePassword;
  final bool isMobile;
  final ValueChanged<bool> onToggleChanged;
  final ValueChanged<Role> onRoleChanged;
  final VoidCallback onTogglePasswordVisibility;
  final bool isEditMode;

  const EmployeeQuickAccountSection({
    super.key,
    required this.enabled,
    required this.selectedRole,
    required this.passwordController,
    required this.obscurePassword,
    required this.isMobile,
    required this.onToggleChanged,
    required this.onRoleChanged,
    required this.onTogglePasswordVisibility,
    required this.isEditMode,
  });

  @override
  Widget build(BuildContext context) {
    final roleField = AppLabeledDropdown<Role>(
      label: 'Role',
      value: selectedRole,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      items: const [
        DropdownMenuItem(value: Role.employee, child: Text('KARYAWAN')),
        DropdownMenuItem(value: Role.admin, child: Text('ADMIN')),
        DropdownMenuItem(value: Role.manager, child: Text('MANAGER')),
      ],
      onChanged: (val) {
        if (val != null) onRoleChanged(val);
      },
    );

    final passwordField = AppTextField(
      label: 'Kata Sandi Awal',
      controller: passwordController,
      hintText: 'Min. 6 karakter',
      isRequired: true,
      isPassword: true,
      textInputAction: TextInputAction.done,
      validator: (val) {
        if (!enabled) return null;
        if (val == null || val.trim().length < 6) {
          return 'Kata sandi minimal 6 karakter';
        }
        return null;
      },
    );

    if (isEditMode) {
      return roleField;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        InkWell(
          onTap: () => onToggleChanged(!enabled),
          borderRadius: BorderRadius.circular(AppSpacing.radiusDefault),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.gutterXs),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    isMobile
                        ? 'Sekaligus buat akun login'
                        : 'Sekaligus buat akun login untuk karyawan ini',
                    style: AppTypography.labelLg,
                  ),
                ),
                Checkbox(
                  value: enabled,
                  activeColor: AppColors.primary,
                  onChanged: (val) => onToggleChanged(val ?? false),
                ),
              ],
            ),
          ),
        ),
        if (enabled) ...[
          Container(
            padding: isMobile
                ? const EdgeInsets.only(top: AppSpacing.gutterMd)
                : const EdgeInsets.all(AppSpacing.gutterLg),
            decoration: isMobile
                ? const BoxDecoration(
                    border: Border(
                      top: BorderSide(color: AppColors.outlineVariant),
                    ),
                  )
                : BoxDecoration(
                    color: AppColors.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                    border: Border.all(color: AppColors.outlineVariant),
                  ),
            child: isMobile
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      roleField,
                      const SizedBox(height: AppSpacing.gutterMd),
                      passwordField,
                    ],
                  )
                : Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: roleField),
                      const SizedBox(width: AppSpacing.gutterLg),
                      Expanded(child: passwordField),
                    ],
                  ),
          ),
        ],
      ],
    );
  }
}
