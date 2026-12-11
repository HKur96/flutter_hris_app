import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_hris_app/core/components/app_primary_button.dart';
import 'package:flutter_hris_app/core/components/app_secondary_button.dart';
import 'package:flutter_hris_app/core/components/app_text_field.dart';
import 'package:flutter_hris_app/core/theme/app_theme.dart';
import 'package:flutter_hris_app/core/utils/currency_input_formatter.dart';
import 'package:flutter_hris_app/modules/piece_rate/domain/entity/piece_rate_item.dart';

/// Membuka dialog Tambah/Ubah Item Produksi.
Future<PieceRateItem?> showPieceRateItemFormDialog(
  BuildContext context, {
  PieceRateItem? initialItem,
}) {
  return showDialog<PieceRateItem>(
    context: context,
    barrierDismissible: false,
    builder: (_) => _PieceRateItemFormDialog(initialItem: initialItem),
  );
}

class _PieceRateItemFormDialog extends StatefulWidget {
  final PieceRateItem? initialItem;

  const _PieceRateItemFormDialog({this.initialItem});

  @override
  State<_PieceRateItemFormDialog> createState() =>
      _PieceRateItemFormDialogState();
}

class _PieceRateItemFormDialogState extends State<_PieceRateItemFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _codeController;
  late final TextEditingController _nameController;
  late final TextEditingController _rateController;
  late final TextEditingController _unitController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _imageController;
  late final ValueNotifier<bool> _isActiveNotifier;

  bool get _isEdit => widget.initialItem != null;

  @override
  void initState() {
    super.initState();
    final initial = widget.initialItem;
    _codeController = TextEditingController(text: initial?.code ?? '');
    _nameController = TextEditingController(text: initial?.name ?? '');
    _rateController = TextEditingController(
      text: initial == null
          ? ''
          : initial.rate == initial.rate.truncateToDouble()
          ? initial.rate.toInt().toString()
          : initial.rate.toString(),
    );
    _unitController = TextEditingController(text: initial?.unit ?? 'pcs');
    _descriptionController = TextEditingController(
      text: initial?.description ?? '',
    );
    _imageController = TextEditingController(text: initial?.image ?? '');
    _isActiveNotifier = ValueNotifier(initial?.isActive ?? true);
  }

  @override
  void dispose() {
    _codeController.dispose();
    _nameController.dispose();
    _rateController.dispose();
    _unitController.dispose();
    _descriptionController.dispose();
    _imageController.dispose();
    _isActiveNotifier.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final rate =
        double.tryParse(
          _rateController.text.replaceAll('.', '').replaceAll(',', '.'),
        ) ??
        0;
    final image = _imageController.text.trim();
    Navigator.of(context).pop(
      PieceRateItem(
        id: widget.initialItem?.id ?? '',
        code: _codeController.text.trim(),
        name: _nameController.text.trim(),
        description: _descriptionController.text.trim(),
        rate: rate,
        unit: _unitController.text.trim().isEmpty
            ? 'pcs'
            : _unitController.text.trim(),
        image: image.isEmpty ? null : image,
        isActive: _isActiveNotifier.value,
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
                            _isEdit
                                ? 'Ubah Item Produksi'
                                : 'Tambah Item Produksi',
                            style: AppTypography.titleMd,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Master barang jadi dan tarif borongan per satuan.',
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
                AppTextField(
                  label: 'Kode Barang',
                  isRequired: true,
                  controller: _codeController,
                  hintText: 'cth: TAS-RANSEL-01',
                  textCapitalization: TextCapitalization.characters,
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'Kode wajib diisi'
                      : null,
                ),
                const SizedBox(height: AppSpacing.gutterMd),
                AppTextField(
                  label: 'Nama Barang',
                  isRequired: true,
                  controller: _nameController,
                  hintText: 'cth: Tas Ransel Kulit',
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'Nama wajib diisi'
                      : null,
                ),
                const SizedBox(height: AppSpacing.gutterMd),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 2,
                      child: AppTextField(
                        label: 'Tarif per Satuan (Rp)',
                        isRequired: true,
                        controller: _rateController,
                        hintText: '45000',
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          CurrencyInputFormatter(),
                        ],
                        validator: (v) {
                          if (v == null || v.trim().isEmpty) {
                            return 'Tarif wajib diisi';
                          }
                          final parsed = double.tryParse(
                            v.replaceAll('.', '').replaceAll(',', '.'),
                          );
                          if (parsed == null || parsed < 0) {
                            return 'Tarif tidak valid';
                          }
                          return null;
                        },
                      ),
                    ),
                    const SizedBox(width: AppSpacing.gutterMd),
                    Expanded(
                      child: AppTextField(
                        label: 'Satuan',
                        isRequired: true,
                        controller: _unitController,
                        hintText: 'pcs',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.gutterMd),
                AppTextField(
                  label: 'Deskripsi',
                  controller: _descriptionController,
                  hintText: 'Deskripsi singkat barang (opsional)',
                  maxLines: 3,
                ),
                const SizedBox(height: AppSpacing.gutterMd),
                AppTextField(
                  label: 'URL Gambar (opsional)',
                  controller: _imageController,
                  hintText: 'https://...',
                  keyboardType: TextInputType.url,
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
                        label: _isEdit ? 'Simpan Perubahan' : 'Tambah Item',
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
