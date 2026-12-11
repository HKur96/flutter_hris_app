import 'package:flutter/material.dart';
import 'package:flutter_hris_app/core/components/components.dart';
import 'package:flutter_hris_app/core/config/enum.dart';
import 'package:flutter_hris_app/core/config/extension.dart';
import 'package:flutter_hris_app/core/helper/validator.dart';
import 'package:flutter_hris_app/core/utils/date_formatter.dart';
import 'package:flutter_hris_app/modules/employee/domain/entity/employee_record.dart';
import 'package:flutter_hris_app/modules/employee/presentation/provider/employee_provider.dart';
import 'package:flutter_hris_app/modules/employee/presentation/widget/employee_form_sections.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

/// Membuka Form Tambah/Edit Karyawan secara adaptif:
/// - **Mobile (`width < 600`)**: membuka halaman baru ([EmployeeFormScreen]).
/// - **Web / Tablet & Desktop (`width >= 600`)**: membuka modal dialog ([EmployeeFormDialog]).
Future<EmployeeFormResult?> showEmployeeForm(
  BuildContext context, {
  EmployeeRecord? initialEmployee,
  Set<String> existingNiks = const {},
}) {
  if (context.isMobile) {
    return Navigator.of(context).push<EmployeeFormResult>(
      MaterialPageRoute(
        builder: (_) => EmployeeFormScreen(
          initialEmployee: initialEmployee,
          existingNiks: existingNiks,
        ),
      ),
    );
  }

  return showDialog<EmployeeFormResult>(
    context: context,
    barrierDismissible: false,
    builder: (_) => EmployeeFormDialog(
      initialEmployee: initialEmployee,
      existingNiks: existingNiks,
    ),
  );
}

/// Halaman penuh Form Tambah/Edit Karyawan untuk tampilan Mobile (`< 600px`).
class EmployeeFormScreen extends StatefulWidget {
  final EmployeeRecord? initialEmployee;
  final Set<String> existingNiks;

  const EmployeeFormScreen({
    super.key,
    this.initialEmployee,
    this.existingNiks = const {},
  });

  @override
  State<EmployeeFormScreen> createState() => _EmployeeFormScreenState();
}

class _EmployeeFormScreenState extends State<EmployeeFormScreen> {
  final _formStateKey = GlobalKey<_EmployeeFormBodyState>();

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.initialEmployee != null;

    return Scaffold(
      backgroundColor: AppColors.surfaceContainerLow,
      body: SafeArea(
        child: Column(
          children: [
            // Contextual Task-Flow Top Bar
            Container(
              height: 56,
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.gutterLg,
              ),
              decoration: const BoxDecoration(
                color: AppColors.surface,
                border: Border(
                  bottom: BorderSide(color: AppColors.outlineVariant),
                ),
              ),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back, size: 20),
                    tooltip: 'Kembali ke daftar karyawan',
                    onPressed: () => Navigator.of(context).pop(),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(
                      minWidth: 44,
                      minHeight: 44,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.gutterXs),
                  Expanded(
                    child: Text(
                      isEdit ? 'Edit Data Karyawan' : 'Tambah Karyawan',
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.titleMd,
                    ),
                  ),
                ],
              ),
            ),

            // Scrollable Form Sections
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppSpacing.gutterLg),
                child: _EmployeeFormBody(
                  key: _formStateKey,
                  initialEmployee: widget.initialEmployee,
                  existingNiks: widget.existingNiks,
                  isMobile: true,
                ),
              ),
            ),

            // Bottom Sticky CTA Bar
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.gutterLg,
                vertical: AppSpacing.gutterMd,
              ),
              decoration: const BoxDecoration(
                color: AppColors.surface,
                border: Border(
                  top: BorderSide(color: AppColors.outlineVariant),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.of(context).pop(),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(0, 44),
                        backgroundColor: AppColors.surface,
                        side: const BorderSide(color: AppColors.outlineVariant),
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
                  ),
                  const SizedBox(width: AppSpacing.gutterMd),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () async {
                        final navigator = Navigator.of(context);
                        final result = await _formStateKey.currentState
                            ?.submit();
                        if (result != null && mounted) {
                          navigator.pop(result);
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size(0, 44),
                        backgroundColor: AppColors.primary,
                        foregroundColor: AppColors.onPrimary,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(
                            AppSpacing.radiusDefault,
                          ),
                        ),
                      ),
                      child: Text(
                        'Simpan Karyawan',
                        style: AppTypography.labelLg.copyWith(
                          color: AppColors.onPrimary,
                        ),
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

/// Modal Dialog Form Tambah/Edit Karyawan untuk tampilan Web / Tablet & Desktop (`>= 600px`).
class EmployeeFormDialog extends StatefulWidget {
  final EmployeeRecord? initialEmployee;
  final Set<String> existingNiks;

  const EmployeeFormDialog({
    super.key,
    this.initialEmployee,
    this.existingNiks = const {},
  });

  @override
  State<EmployeeFormDialog> createState() => _EmployeeFormDialogState();
}

class _EmployeeFormDialogState extends State<EmployeeFormDialog> {
  final _formStateKey = GlobalKey<_EmployeeFormBodyState>();

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.initialEmployee != null;

    return Dialog(
      backgroundColor: AppColors.surface,
      insetPadding: const EdgeInsets.all(AppSpacing.gutterXl),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        side: const BorderSide(color: AppColors.outlineVariant),
      ),
      clipBehavior: Clip.antiAlias,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: 640,
          maxHeight: MediaQuery.sizeOf(context).height * 0.9,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Card Header
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.gutterXl,
                vertical: AppSpacing.gutterLg,
              ),
              decoration: const BoxDecoration(
                color: AppColors.surface,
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
                        Text(
                          isEdit
                              ? 'Edit Data Karyawan'
                              : 'Tambah Karyawan Baru',
                          style: AppTypography.headlineLg,
                        ),
                        const SizedBox(height: AppSpacing.gutterXs),
                        Text(
                          isEdit
                              ? 'Perbarui data kepegawaian dan skema penggajian karyawan.'
                              : 'Lengkapi data kepegawaian dan skema penggajian karyawan.',
                          style: AppTypography.bodyMd.copyWith(
                            color: AppColors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    tooltip: 'Tutup',
                    icon: const Icon(
                      Icons.close,
                      size: 20,
                      color: AppColors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),

            // Scrollable Body
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppSpacing.gutterXl),
                child: _EmployeeFormBody(
                  key: _formStateKey,
                  initialEmployee: widget.initialEmployee,
                  existingNiks: widget.existingNiks,
                  isMobile: false,
                ),
              ),
            ),

            // Footer CTAs
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.gutterXl,
                vertical: AppSpacing.gutterLg,
              ),
              decoration: const BoxDecoration(
                color: AppColors.surfaceContainerLow,
                border: Border(
                  top: BorderSide(color: AppColors.outlineVariant),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  OutlinedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(0, 40),
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.gutterLg,
                      ),
                      backgroundColor: AppColors.surface,
                      side: const BorderSide(color: AppColors.outlineVariant),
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
                  const SizedBox(width: AppSpacing.gutterMd),
                  ElevatedButton(
                    onPressed: () async {
                      final navigator = Navigator.of(context);
                      final result = await _formStateKey.currentState?.submit();
                      if (result != null && mounted) {
                        navigator.pop(result);
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(0, 40),
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.gutterLg,
                      ),
                      backgroundColor: AppColors.primary,
                      foregroundColor: AppColors.onPrimary,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(
                          AppSpacing.radiusDefault,
                        ),
                      ),
                    ),
                    child: Text(
                      'Simpan Karyawan',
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

class _EmployeeFormBody extends StatefulWidget {
  final EmployeeRecord? initialEmployee;
  final Set<String> existingNiks;
  final bool isMobile;

  const _EmployeeFormBody({
    super.key,
    this.initialEmployee,
    this.existingNiks = const {},
    required this.isMobile,
  });

  @override
  State<_EmployeeFormBody> createState() => _EmployeeFormBodyState();
}

class _EmployeeFormBodyState extends State<_EmployeeFormBody> {
  static const _departments = ['Produksi', 'Kasir', 'Gudang'];

  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nikController;
  late final TextEditingController _nameController;
  late final TextEditingController _emailController;
  late final TextEditingController _phoneController;
  late final TextEditingController _positionController;
  late final TextEditingController _joinDateController;
  late final TextEditingController _salaryController;
  late final TextEditingController _passwordController;

  late String _department;
  late bool _isActive;
  late CompensationType _compensationType;
  bool _createQuickAccount = true;
  late Role _quickRole;
  bool _obscurePassword = true;

  bool get _isEditMode => widget.initialEmployee != null;

  @override
  void initState() {
    super.initState();
    final emp = widget.initialEmployee;
    final salaryFormatter = NumberFormat('#,###', 'id_ID');

    _nikController = TextEditingController(text: emp?.nik ?? '');
    _nameController = TextEditingController(text: emp?.name ?? '');
    _emailController = TextEditingController(text: emp?.email ?? '');
    _phoneController = TextEditingController(text: emp?.phone ?? '');
    _positionController = TextEditingController(text: emp?.position ?? '');
    _joinDateController = TextEditingController(
      text:
          emp?.joinDate ??
          DateFormatter.dateTimeToString(DateTime.now(), 'dd MMMM yyyy'),
    );
    _salaryController = TextEditingController(
      text: emp?.baseSalary != null
          ? salaryFormatter.format(emp!.baseSalary!.toInt())
          : null,
    );
    _passwordController = TextEditingController();

    _department = _departments.contains(emp?.department)
        ? emp!.department
        : _departments.first;
    _isActive = emp?.isActive ?? true;
    _compensationType = emp?.compensationType ?? CompensationType.fixed;
    _quickRole = emp?.role ?? Role.employee;
  }

  @override
  void dispose() {
    _nikController.dispose();
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _positionController.dispose();
    _joinDateController.dispose();
    _salaryController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _pickJoinDate() async {
    final parsed = DateTime.tryParse(_joinDateController.text);
    final initial = parsed ?? DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );
    if (picked != null && mounted) {
      _joinDateController.text = DateFormatter.dateTimeToString(
        picked,
        'dd MMMM yyyy',
      );
    }
  }

  /// Memvalidasi seluruh field dan mengembalikan [EmployeeFormResult] jika valid.
  Future<EmployeeFormResult?> submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return null;
    }

    final cleanSalary = _salaryController.text.replaceAll(
      RegExp(r'[^0-9]'),
      '',
    );
    final salaryValue = _compensationType == CompensationType.performance
        ? null
        : double.tryParse(cleanSalary);

    final previous = widget.initialEmployee;
    var record = EmployeeRecord(
      id: previous?.id ?? 'emp-${DateTime.now().microsecondsSinceEpoch}',
      nik: _nikController.text.trim(),
      name: _nameController.text.trim(),
      email: _emailController.text.trim(),
      phone: _phoneController.text.trim(),
      department: _department,
      position: _positionController.text.trim(),
      joinDate: _joinDateController.text.trim(),
      compensationType: _compensationType,
      baseSalary: salaryValue,
      isActive: _isEditMode ? _isActive : true,
      hasLoginAccount: _isEditMode
          ? (previous?.hasLoginAccount ?? false)
          : _createQuickAccount,
      accountActive: _isEditMode
          ? (_isActive && (previous?.accountActive ?? false))
          : _createQuickAccount,
      userId: previous?.userId,
      role: _quickRole,
    );

    final provider = context.read<EmployeeProvider>();
    if (!_isEditMode) {
      final resCreateEmployee = await provider.createEmployee(record);
      if (resCreateEmployee == null) {
        return null;
      }
      record = record.copyWith(id: resCreateEmployee);

      if (_createQuickAccount && mounted) {
        await provider.createUser(
          email: record.email,
          password: _passwordController.text,
          role: _quickRole,
          employeeId: resCreateEmployee,
        );
      }
    }

    if (_isEditMode) {
      await provider.updateEmployeeById(record);
    }
    
    if (record.userId != null) {
      await provider.updateUserRole(record.userId!, _quickRole);
    }

    return EmployeeFormResult(
      employee: record,
      createLoginAccount: !_isEditMode && _createQuickAccount,
      accountRole: _quickRole,
      initialPassword: (!_isEditMode && _createQuickAccount)
          ? _passwordController.text
          : null,
    );
  }

  Widget _wrapMobileCard(Widget child) {
    if (!widget.isMobile) return child;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.gutterLg),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(color: AppColors.outlineVariant),
      ),
      child: child,
    );
  }

  @override
  Widget build(BuildContext context) {
    final currentNikLower = widget.initialEmployee?.nik.trim().toLowerCase();

    final nikField = AppTextField(
      label: 'NIK',
      isRequired: true,
      controller: _nikController,
      hintText: 'Contoh: SBX-0029',
      validator: (val) {
        final trimmed = (val ?? '').trim();
        if (trimmed.isEmpty) return 'NIK wajib diisi';
        final lower = trimmed.toLowerCase();
        if (lower != currentNikLower &&
            widget.existingNiks.any((n) => n.toLowerCase() == lower)) {
          return 'NIK sudah digunakan karyawan lain.';
        }
        return null;
      },
    );

    final nameField = AppTextField(
      label: 'Nama Lengkap',
      isRequired: true,
      controller: _nameController,
      hintText: 'Nama lengkap sesuai KTP',
      validator: (val) => Validators.regularValidator('Nama lengkap', val),
    );

    final emailField = AppTextField(
      label: 'Email',
      isRequired: true,
      controller: _emailController,
      hintText: 'nama@perusahaan.id',
      keyboardType: TextInputType.emailAddress,
      validator: Validators.emailValidator,
    );

    final phoneField = AppTextField(
      label: 'No. Telepon',
      isRequired: true,
      controller: _phoneController,
      hintText: '08xx-xxxx-xxxx',
      keyboardType: TextInputType.phone,
      validator: (val) => Validators.regularValidator('No. Telepon', val),
    );

    final deptField = AppLabeledDropdown<String>(
      label: 'Departemen',
      isRequired: !widget.isMobile,
      value: _department,
      items: _departments
          .map((d) => DropdownMenuItem(value: d, child: Text(d)))
          .toList(),
      onChanged: (val) {
        if (val != null) setState(() => _department = val);
      },
    );

    final posField = AppTextField(
      label: 'Jabatan',
      isRequired: !widget.isMobile,
      controller: _positionController,
      hintText: 'Contoh: Penjahit Senior',
      validator: (val) => Validators.regularValidator('Jabatan', val),
    );

    final joinDateField = AppTextField(
      label: 'Tanggal Bergabung',
      controller: _joinDateController,
      readOnly: true,
      onTap: _pickJoinDate,
      suffixIcon: GestureDetector(
        onTap: _pickJoinDate,
        child: const Icon(
          Icons.calendar_today_outlined,
          size: 16,
          color: AppColors.onSurfaceVariant,
        ),
      ),
    );

    final statusField = AppLabeledDropdown<bool>(
      label: 'Status Kepegawaian',
      value: _isActive,
      items: const [
        DropdownMenuItem(value: true, child: Text('ACTIVE')),
        DropdownMenuItem(value: false, child: Text('INACTIVE')),
      ],
      onChanged: (val) {
        if (val != null) setState(() => _isActive = val);
      },
    );

    final inactiveWarning = Container(
      padding: const EdgeInsets.all(AppSpacing.gutterMd),
      decoration: BoxDecoration(
        color: AppColors.statusWarningBg,
        borderRadius: BorderRadius.circular(AppSpacing.radiusDefault),
        border: Border.all(color: AppColors.statusWarningBorder),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.warning_amber_rounded,
            size: 18,
            color: AppColors.statusWarning,
          ),
          const SizedBox(width: AppSpacing.gutterSm),
          Expanded(
            child: Text(
              'Menonaktifkan karyawan juga akan menonaktifkan akun login terkait.',
              style: AppTypography.bodyMd.copyWith(
                color: AppColors.statusWarning,
              ),
            ),
          ),
        ],
      ),
    );

    final basicInfoContent = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Informasi Dasar & Kepegawaian', style: AppTypography.titleMd),
        SizedBox(
          height: widget.isMobile ? AppSpacing.gutterMd : AppSpacing.gutterLg,
        ),
        if (widget.isMobile) ...[
          nikField,
          const SizedBox(height: AppSpacing.gutterMd),
          nameField,
          const SizedBox(height: AppSpacing.gutterMd),
          emailField,
          const SizedBox(height: AppSpacing.gutterMd),
          phoneField,
          const SizedBox(height: AppSpacing.gutterMd),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: deptField),
              const SizedBox(width: AppSpacing.gutterMd),
              Expanded(child: posField),
            ],
          ),
          const SizedBox(height: AppSpacing.gutterMd),
          joinDateField,
          if (_isEditMode) ...[
            const SizedBox(height: AppSpacing.gutterMd),
            statusField,
          ],
        ] else ...[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: nikField),
              const SizedBox(width: AppSpacing.gutterLg),
              Expanded(child: nameField),
            ],
          ),
          const SizedBox(height: AppSpacing.gutterLg),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: emailField),
              const SizedBox(width: AppSpacing.gutterLg),
              Expanded(child: phoneField),
            ],
          ),
          const SizedBox(height: AppSpacing.gutterLg),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: deptField),
              const SizedBox(width: AppSpacing.gutterLg),
              Expanded(child: posField),
            ],
          ),
          const SizedBox(height: AppSpacing.gutterLg),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: joinDateField),
              if (_isEditMode) ...[
                const SizedBox(width: AppSpacing.gutterLg),
                Expanded(child: statusField),
              ] else
                const Spacer(),
            ],
          ),
        ],
        if (_isEditMode && !_isActive) ...[
          const SizedBox(height: AppSpacing.gutterMd),
          inactiveWarning,
        ],
      ],
    );

    final compensationSection = EmployeeCompensationSection(
      selectedType: _compensationType,
      salaryController: _salaryController,
      isMobile: widget.isMobile,
      onTypeChanged: (type) => setState(() => _compensationType = type),
    );

    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _wrapMobileCard(basicInfoContent),
          if (widget.isMobile)
            const SizedBox(height: AppSpacing.gutterLg)
          else
            const Padding(
              padding: EdgeInsets.symmetric(vertical: AppSpacing.gutterXl),
              child: Divider(height: 1, color: AppColors.outlineVariant),
            ),
          _wrapMobileCard(compensationSection),
          if (widget.isMobile)
            const SizedBox(height: AppSpacing.gutterLg)
          else
            const Padding(
              padding: EdgeInsets.symmetric(vertical: AppSpacing.gutterXl),
              child: Divider(height: 1, color: AppColors.outlineVariant),
            ),
          _wrapMobileCard(
            EmployeeQuickAccountSection(
              isEditMode: _isEditMode,
              enabled: _createQuickAccount,
              selectedRole: _quickRole,
              passwordController: _passwordController,
              obscurePassword: _obscurePassword,
              isMobile: widget.isMobile,
              onToggleChanged: (val) =>
                  setState(() => _createQuickAccount = val),
              onRoleChanged: (role) => setState(() => _quickRole = role),
              onTogglePasswordVisibility: () =>
                  setState(() => _obscurePassword = !_obscurePassword),
            ),
          ),
        ],
      ),
    );
  }
}
