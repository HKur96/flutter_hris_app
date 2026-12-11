import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_hris_app/core/components/app_dropdown.dart';
import 'package:flutter_hris_app/core/components/app_primary_button.dart';
import 'package:flutter_hris_app/core/components/app_secondary_button.dart';
import 'package:flutter_hris_app/core/components/app_text_field.dart';
import 'package:flutter_hris_app/core/theme/app_theme.dart';
import 'package:flutter_hris_app/core/utils/currency_formatter.dart';
import 'package:flutter_hris_app/core/utils/currency_input_formatter.dart';
import 'package:flutter_hris_app/modules/employee/domain/entity/employee.dart';
import 'package:flutter_hris_app/modules/piece_rate/domain/entity/piece_rate_enums.dart';
import 'package:flutter_hris_app/modules/piece_rate/domain/entity/piece_rate_entry.dart';
import 'package:flutter_hris_app/modules/piece_rate/domain/entity/piece_rate_item.dart';
import 'package:flutter_hris_app/modules/piece_rate/presentation/widget/piece_rate_toolbar.dart';

/// Membuka dialog Catat Hasil (baru) / Ubah Hasil Kerja.
/// Mengembalikan [BulkEntryDraft] berisi satu entri.
Future<BulkEntryDraft?> showPieceRateEntryFormDialog(
  BuildContext context, {
  PieceRateEntry? initialEntry,
  required List<Employee> employeeOptions,
  required List<PieceRateItem> itemOptions,
}) {
  return showDialog<BulkEntryDraft>(
    context: context,
    barrierDismissible: false,
    builder: (_) => _PieceRateEntryFormDialog(
      initialEntry: initialEntry,
      employeeOptions: employeeOptions,
      itemOptions: itemOptions,
    ),
  );
}

class _PieceRateEntryFormDialog extends StatefulWidget {
  final PieceRateEntry? initialEntry;
  final List<Employee> employeeOptions;
  final List<PieceRateItem> itemOptions;

  const _PieceRateEntryFormDialog({
    this.initialEntry,
    required this.employeeOptions,
    required this.itemOptions,
  });

  @override
  State<_PieceRateEntryFormDialog> createState() =>
      _PieceRateEntryFormDialogState();
}

class _PieceRateEntryFormDialogState extends State<_PieceRateEntryFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final ValueNotifier<String?> _employeeIdNotifier;
  late final ValueNotifier<String?> _itemIdNotifier;
  late final ValueNotifier<DateTime> _dateNotifier;
  late final ValueNotifier<double> _totalNotifier;
  late final TextEditingController _quantityController;
  late final TextEditingController _rateController;
  late final TextEditingController _notesController;

  bool get _isEdit => widget.initialEntry != null;

  PieceRateItem? get _selectedItem {
    final id = _itemIdNotifier.value;
    for (final item in widget.itemOptions) {
      if (item.id == id) return item;
    }
    return null;
  }

  @override
  void initState() {
    super.initState();
    final initial = widget.initialEntry;
    _employeeIdNotifier = ValueNotifier(
      initial?.employeeId ??
          (widget.employeeOptions.isNotEmpty
              ? widget.employeeOptions.first.id
              : null),
    );
    _itemIdNotifier = ValueNotifier(
      initial?.itemId ??
          (widget.itemOptions.isNotEmpty ? widget.itemOptions.first.id : null),
    );
    _dateNotifier = ValueNotifier(initial?.workDate ?? DateTime.now());
    _quantityController = TextEditingController(
      text: initial == null
          ? ''
          : initial.quantity == initial.quantity.truncateToDouble()
          ? initial.quantity.toInt().toString()
          : initial.quantity.toString(),
    );
    final initialItem = _itemById(initial?.itemId);
    _rateController = TextEditingController(
      text: initial != null
          ? _plainNumber(initial.rate)
          : initialItem == null
          ? ''
          : _plainNumber(initialItem.rate),
    );
    _notesController = TextEditingController(text: initial?.notes ?? '');
    _totalNotifier = ValueNotifier(0);
    _recomputeTotal();
    _quantityController.addListener(_recomputeTotal);
    _rateController.addListener(_recomputeTotal);
  }

  PieceRateItem? _itemById(String? id) {
    for (final item in widget.itemOptions) {
      if (item.id == id) return item;
    }
    return null;
  }

  String _plainNumber(double value) =>
      value == value.truncateToDouble() ? value.toInt().toString() : '$value';

  double _parseQty(String raw) =>
      double.tryParse(raw.trim().replaceAll(',', '.')) ?? 0;

  double _parseRate(String raw) =>
      double.tryParse(raw.trim().replaceAll('.', '').replaceAll(',', '.')) ?? 0;

  void _recomputeTotal() {
    _totalNotifier.value =
        _parseQty(_quantityController.text) * _parseRate(_rateController.text);
  }

  void _onItemChanged(String? itemId) {
    _itemIdNotifier.value = itemId;
    final item = _selectedItem;
    if (item != null) {
      _rateController.text = _plainNumber(item.rate);
    }
    _recomputeTotal();
  }

  @override
  void dispose() {
    _employeeIdNotifier.dispose();
    _itemIdNotifier.dispose();
    _dateNotifier.dispose();
    _totalNotifier.dispose();
    _quantityController.removeListener(_recomputeTotal);
    _quantityController.dispose();
    _rateController.removeListener(_recomputeTotal);
    _rateController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final employeeId = _employeeIdNotifier.value;
    final itemId = _itemIdNotifier.value;
    if (employeeId == null || itemId == null) return;
    Navigator.of(context).pop(
      BulkEntryDraft(
        employeeId: employeeId,
        itemId: itemId,
        workDate: _dateNotifier.value,
        quantity: _parseQty(_quantityController.text),
        rate: _parseRate(_rateController.text),
        notes: _notesController.text.trim().isEmpty
            ? null
            : _notesController.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.large),
        side: const BorderSide(color: AppColors.border),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.gutterXl),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _isEdit ? 'Ubah Hasil Kerja' : 'Catat Hasil Kerja',
                            style: AppTypography.titleMd,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Total upah dihitung otomatis dari qty × tarif.',
                            style: AppTypography.labelSm.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close, size: 20),
                      color: AppColors.textSecondary,
                      tooltip: 'Tutup',
                      constraints: const BoxConstraints(
                        minWidth: 36,
                        minHeight: 36,
                      ),
                      padding: EdgeInsets.zero,
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.gutterXl),
                ValueListenableBuilder<String?>(
                  valueListenable: _employeeIdNotifier,
                  builder: (_, value, _) {
                    return AppLabeledDropdown<String>(
                      label: 'Karyawan',
                      isRequired: true,
                      hintText: 'Pilih karyawan',
                      value: value,
                      onChanged: _isEdit
                          ? null
                          : (v) => _employeeIdNotifier.value = v,
                      items: widget.employeeOptions
                          .map(
                            (e) => DropdownMenuItem(
                              value: e.id,
                              child: Text(
                                '${e.name} (${e.nik})',
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          )
                          .toList(),
                    );
                  },
                ),
                if (_isEdit) ...[
                  const SizedBox(height: 4),
                  Text(
                    'Karyawan tidak dapat diubah setelah tercatat.',
                    style: AppTypography.labelSm.copyWith(
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
                const SizedBox(height: AppSpacing.gutterMd),
                ValueListenableBuilder<String?>(
                  valueListenable: _itemIdNotifier,
                  builder: (_, value, _) {
                    return AppLabeledDropdown<String>(
                      label: 'Barang',
                      isRequired: true,
                      hintText: 'Pilih barang',
                      value: value,
                      onChanged: _onItemChanged,
                      items: widget.itemOptions
                          .map(
                            (e) => DropdownMenuItem(
                              value: e.id,
                              child: Text(
                                '${e.name} (${e.code})',
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          )
                          .toList(),
                    );
                  },
                ),
                const SizedBox(height: AppSpacing.gutterMd),
                ValueListenableBuilder<DateTime>(
                  valueListenable: _dateNotifier,
                  builder: (_, date, _) {
                    return PieceRateDateField(
                      label: 'Tanggal Kerja',
                      value: date,
                      onChanged: (v) {
                        if (v != null) _dateNotifier.value = v;
                      },
                    );
                  },
                ),
                const SizedBox(height: AppSpacing.gutterMd),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: AppTextField(
                        label: 'Quantity',
                        isRequired: true,
                        controller: _quantityController,
                        hintText: '0',
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                        ],
                        validator: (v) {
                          final qty = _parseQty(v ?? '');
                          if (qty <= 0) return 'Qty harus > 0';
                          return null;
                        },
                      ),
                    ),
                    const SizedBox(width: AppSpacing.gutterMd),
                    Expanded(
                      child: AppTextField(
                        label: 'Tarif per Satuan (Rp)',
                        controller: _rateController,
                        hintText: '0',
                        helperText: 'Kosongkan untuk tarif master',
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          CurrencyInputFormatter(),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.gutterMd),
                AppTextField(
                  label: 'Keterangan',
                  controller: _notesController,
                  hintText: 'Catatan tambahan (opsional)',
                  maxLines: 2,
                ),
                const SizedBox(height: AppSpacing.gutterMd),
                Container(
                  padding: const EdgeInsets.all(AppSpacing.gutterMd),
                  decoration: BoxDecoration(
                    color: AppColors.primaryTint,
                    borderRadius: BorderRadius.circular(
                      AppSpacing.radiusDefault,
                    ),
                    border: Border.all(color: AppColors.brand200),
                  ),
                  child: ValueListenableBuilder<double>(
                    valueListenable: _totalNotifier,
                    builder: (_, total, _) {
                      return Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Estimasi Total Upah',
                            style: AppTypography.labelLg.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                          Text(
                            CurrencyFormatter.format(total),
                            style: AppTypography.titleMd.copyWith(
                              color: AppColors.primary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
                const SizedBox(height: AppSpacing.gutterXl),
                Row(
                  children: [
                    Expanded(
                      child: AppSecondaryButton(
                        label: 'Batal',
                        isFullWidth: true,
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.gutterMd),
                    Expanded(
                      child: AppPrimaryButton(
                        label: _isEdit ? 'Simpan Perubahan' : 'Simpan Hasil',
                        isFullWidth: true,
                        onPressed: _submit,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
