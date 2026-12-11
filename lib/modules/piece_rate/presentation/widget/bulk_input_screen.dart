import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_hris_app/core/components/app_primary_button.dart';
import 'package:flutter_hris_app/core/components/app_secondary_button.dart';
import 'package:flutter_hris_app/core/components/app_text_field.dart';
import 'package:flutter_hris_app/core/components/components.dart';
import 'package:flutter_hris_app/core/shared/responsive_builder.dart';
import 'package:flutter_hris_app/core/theme/app_theme.dart';
import 'package:flutter_hris_app/core/utils/currency_input_formatter.dart';
import 'package:flutter_hris_app/modules/employee/domain/entity/employee.dart';
import 'package:flutter_hris_app/modules/employee/presentation/provider/employee_provider.dart';
import 'package:flutter_hris_app/modules/employee/presentation/widget/employee_status_badges.dart';
import 'package:flutter_hris_app/modules/piece_rate/domain/entity/piece_rate_enums.dart';
import 'package:flutter_hris_app/modules/piece_rate/domain/entity/piece_rate_item.dart';
import 'package:flutter_hris_app/modules/piece_rate/presentation/provider/piece_rate_provider.dart';
import 'package:flutter_hris_app/modules/piece_rate/presentation/widget/piece_rate_avatar.dart';
import 'package:flutter_hris_app/modules/piece_rate/presentation/widget/piece_rate_toolbar.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

class _RowSelection {
  final String? employeeId;
  final String? itemId;

  const _RowSelection({this.employeeId, this.itemId});

  _RowSelection copyWith({
    String? employeeId,
    String? itemId,
    bool clearEmployee = false,
    bool clearItem = false,
  }) => _RowSelection(
    employeeId: clearEmployee ? null : (employeeId ?? this.employeeId),
    itemId: clearItem ? null : (itemId ?? this.itemId),
  );
}

class _BulkRow {
  final ValueNotifier<_RowSelection> selection;
  final ValueNotifier<DateTime> date;
  final TextEditingController quantity = TextEditingController();
  final TextEditingController rate = TextEditingController();
  final TextEditingController notes = TextEditingController();

  _BulkRow({
    required this.selection,
    required this.date,
    String rateText = '',
  }) {
    if (rateText.isNotEmpty) rate.text = rateText;
  }

  void dispose() {
    selection.dispose();
    date.dispose();
    quantity.dispose();
    rate.dispose();
    notes.dispose();
  }

  double get qty =>
      double.tryParse(quantity.text.trim().replaceAll(',', '.')) ?? 0;

  double get tarif =>
      double.tryParse(
        rate.text.trim().replaceAll('.', '').replaceAll(',', '.'),
      ) ??
      0;

  bool get isFilled =>
      qty > 0 &&
      selection.value.employeeId != null &&
      selection.value.itemId != null;

  double get total => qty * tarif;
}

String _formatQty(double value) {
  if (value == value.truncateToDouble()) {
    return NumberFormat('#,##0', 'id_ID').format(value.toInt());
  }
  return value
      .toStringAsFixed(2)
      .replaceAll(RegExp(r'0+$'), '')
      .replaceAll(RegExp(r'\.$'), '');
}

/// Input Hasil Kerja massal sesuai stitch:
/// mobile berupa task screen dengan kartu Nilai Default Baris Baru dan
/// kartu baris yang dapat ditambah/dihapus; web berupa dialog lebar dengan
/// tabel baris editable. Tanpa `setState` — seluruh state memakai
/// [ValueNotifier].
class BulkInputScreen extends StatefulWidget {
  const BulkInputScreen({super.key});

  @override
  State<BulkInputScreen> createState() => _BulkInputScreenState();
}

class _BulkInputScreenState extends State<BulkInputScreen> {
  final _rowsNotifier = ValueNotifier<List<_BulkRow>>([]);
  final _summaryNotifier =
      ValueNotifier<
        ({int totalRows, int filled, double totalQty, double amount})
      >((totalRows: 0, filled: 0, totalQty: 0, amount: 0));
  final _applyDefaultsNotifier = ValueNotifier<bool>(true);
  final _defaultDateNotifier = ValueNotifier<DateTime>(_today());
  final _defaultItemIdNotifier = ValueNotifier<String?>(null);

  List<Employee> _employeeOptions = const [];
  List<PieceRateItem> _itemOptions = const [];
  bool _seeded = false;

  static DateTime _today() {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<EmployeeProvider>().getActiveEmployeeOptions();
      context.read<PieceRateProvider>().getItemOptions();
    });
  }

  @override
  void dispose() {
    for (final row in _rowsNotifier.value) {
      row.dispose();
    }
    _rowsNotifier.dispose();
    _summaryNotifier.dispose();
    _applyDefaultsNotifier.dispose();
    _defaultDateNotifier.dispose();
    _defaultItemIdNotifier.dispose();
    super.dispose();
  }

  String _plainNumber(double value) =>
      value == value.truncateToDouble() ? value.toInt().toString() : '$value';

  PieceRateItem? _itemById(List<PieceRateItem> items, String? id) {
    for (final item in items) {
      if (item.id == id) return item;
    }
    return null;
  }

  void _recomputeSummary() {
    final rows = _rowsNotifier.value;
    final filled = rows.where((r) => r.isFilled).toList();
    _summaryNotifier.value = (
      totalRows: rows.length,
      filled: filled.length,
      totalQty: filled.fold(0.0, (sum, r) => sum + r.qty),
      amount: filled.fold(0.0, (sum, r) => sum + r.total),
    );
  }

  void _addRow() {
    if (_rowsNotifier.value.length >= 100) return;
    final useDefaults = _applyDefaultsNotifier.value;
    final itemId =
        (useDefaults ? _defaultItemIdNotifier.value : null) ??
        (_itemOptions.isNotEmpty ? _itemOptions.first.id : null);
    final item = _itemById(_itemOptions, itemId);
    final row = _BulkRow(
      selection: ValueNotifier(
        _RowSelection(
          employeeId: _employeeOptions.isNotEmpty
              ? _employeeOptions.first.id
              : null,
          itemId: itemId,
        ),
      ),
      date: ValueNotifier(useDefaults ? _defaultDateNotifier.value : _today()),
      rateText: item == null ? '' : _plainNumber(item.rate),
    );
    row.quantity.addListener(_recomputeSummary);
    row.rate.addListener(_recomputeSummary);
    row.selection.addListener(_recomputeSummary);
    _rowsNotifier.value = [..._rowsNotifier.value, row];
    _recomputeSummary();
  }

  void _removeRow(_BulkRow row) {
    row.quantity.removeListener(_recomputeSummary);
    row.rate.removeListener(_recomputeSummary);
    row.selection.removeListener(_recomputeSummary);
    _rowsNotifier.value = _rowsNotifier.value
        .where((r) => !identical(r, row))
        .toList();
    row.dispose();
    _recomputeSummary();
  }

  void _onEmployeeSelected(_BulkRow row, String? value) {
    final normalized = (value == null || value.isEmpty) ? null : value;
    row.selection.value = row.selection.value.copyWith(
      employeeId: normalized,
      clearEmployee: normalized == null,
    );
  }

  void _onItemSelected(_BulkRow row, String? value) {
    final normalized = (value == null || value.isEmpty) ? null : value;
    row.selection.value = row.selection.value.copyWith(
      itemId: normalized,
      clearItem: normalized == null,
    );
    final item = _itemById(_itemOptions, normalized);
    if (item != null) row.rate.text = _plainNumber(item.rate);
    _recomputeSummary();
  }

  List<BulkEntryDraft> _buildDrafts() {
    final drafts = <BulkEntryDraft>[];
    for (final row in _rowsNotifier.value) {
      if (!row.isFilled) continue;
      drafts.add(
        BulkEntryDraft(
          employeeId: row.selection.value.employeeId!,
          itemId: row.selection.value.itemId!,
          workDate: row.date.value,
          quantity: row.qty,
          rate: row.rate.text.trim().isEmpty ? null : row.tarif,
          notes: row.notes.text.trim().isEmpty ? null : row.notes.text.trim(),
        ),
      );
    }
    return drafts;
  }

  Future<void> _submit() async {
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final provider = context.read<PieceRateProvider>();

    final hasPartial = _rowsNotifier.value.any(
      (r) =>
          r.qty > 0 &&
          (r.selection.value.employeeId == null ||
              r.selection.value.itemId == null),
    );
    if (hasPartial) {
      messenger.showSnackBar(
        const SnackBar(
          content: Text(
            'Ada baris yang belum lengkap. Pilih karyawan dan item untuk setiap baris terisi.',
          ),
          backgroundColor: AppColors.statusDanger,
        ),
      );
      return;
    }

    final drafts = _buildDrafts();
    if (drafts.isEmpty) {
      messenger.showSnackBar(
        const SnackBar(
          content: Text(
            'Tambahkan minimal satu baris dengan qty lebih dari 0.',
          ),
          backgroundColor: AppColors.statusDanger,
        ),
      );
      return;
    }

    final ok = await provider.bulkCreateEntries(drafts);
    if (!mounted) return;
    if (ok) {
      messenger.showSnackBar(
        SnackBar(
          content: Text('${drafts.length} hasil kerja berhasil dicatat'),
          backgroundColor: AppColors.primary,
        ),
      );
      navigator.pop(true);
    } else {
      messenger.showSnackBar(
        SnackBar(
          content: Text(provider.entriesError ?? 'Gagal menyimpan hasil kerja'),
          backgroundColor: AppColors.statusDanger,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final employees = context.select<EmployeeProvider, List<Employee>>(
      (p) => p.activeEmployeeOptions,
    );
    final items = context.select<PieceRateProvider, List<PieceRateItem>>(
      (p) => p.activeItemOptions,
    );
    _employeeOptions = employees;
    _itemOptions = items;

    if (!_seeded && employees.isNotEmpty && items.isNotEmpty) {
      _seeded = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _addRow();
      });
    }
    if (_defaultItemIdNotifier.value == null && items.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _defaultItemIdNotifier.value == null) {
          _defaultItemIdNotifier.value = items.first.id;
        }
      });
    }

    return ResponsiveBuilder(mobile: _buildMobile(), tablet: _buildWebDialog());
  }

  // ---------- Bersama ----------
  Widget _employeeDropdown(
    _RowSelection selection,
    ValueChanged<String?> onChanged,
  ) {
    return AppFilterDropdown<String>(
      value: selection.employeeId ?? '',
      onChanged: onChanged,
      items: [
        const DropdownMenuItem(value: '', child: Text('Pilih Karyawan')),
        ..._employeeOptions.map(
          (e) => DropdownMenuItem(
            value: e.id,
            child: Text(
              e.nik.isEmpty ? e.name : '${e.name} (${e.nik})',
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
      ],
    );
  }

  Widget _itemDropdown(
    _RowSelection selection,
    ValueChanged<String?> onChanged,
  ) {
    return AppFilterDropdown<String>(
      value: selection.itemId ?? '',
      onChanged: onChanged,
      items: [
        const DropdownMenuItem(value: '', child: Text('Pilih Item')),
        ..._itemOptions.map(
          (e) => DropdownMenuItem(
            value: e.id,
            child: Text(
              e.code.isEmpty ? e.name : '${e.code} · ${e.name}',
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
      ],
    );
  }

  Widget _qtyField(_BulkRow row) {
    return AppTextField(
      controller: row.quantity,
      hintText: '0',
      isDense: true,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      inputFormatters: [
        FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
        CurrencyInputFormatter(),
      ],
      textAlign: TextAlign.right,
    );
  }

  Widget _rateField(_BulkRow row) {
    return AppTextField(
      controller: row.rate,
      hintText: '0',
      isDense: true,
      keyboardType: TextInputType.number,
      inputFormatters: [
        FilteringTextInputFormatter.digitsOnly,
        CurrencyInputFormatter(),
      ],
      textAlign: TextAlign.right,
    );
  }

  Widget _notesField(_BulkRow row) {
    return AppTextField(
      controller: row.notes,
      hintText: 'Opsional...',
      isDense: true,
    );
  }

  Widget _subtotalText(_BulkRow row, {required bool web}) {
    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: row.quantity,
      builder: (_, _, _) => ValueListenableBuilder<TextEditingValue>(
        valueListenable: row.rate,
        builder: (_, _, _) => Text(
          formatPieceRateRp(row.total),
          style: AppTypography.labelLg.copyWith(
            color: web
                ? AppColors.onSurface
                : (row.qty > 0 ? AppColors.primary : AppColors.textMuted),
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
    );
  }

  Widget _addRowButton({required bool fullWidth}) {
    return ValueListenableBuilder<List<_BulkRow>>(
      valueListenable: _rowsNotifier,
      builder: (_, rows, _) {
        return OutlinedButton.icon(
          onPressed: rows.length >= 100 ? null : _addRow,
          icon: const Icon(Icons.add, size: 18),
          label: const Text('Tambah Baris'),
          style: OutlinedButton.styleFrom(
            minimumSize: Size(
              fullWidth ? double.infinity : 0,
              fullWidth ? 44 : 36,
            ),
            backgroundColor: AppColors.surface,
            foregroundColor: AppColors.primary,
            side: const BorderSide(color: AppColors.outlineVariant),
            padding: EdgeInsets.symmetric(
              horizontal: fullWidth ? AppSpacing.gutterMd : AppSpacing.gutterMd,
            ),
            textStyle: AppTypography.labelLg,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppSpacing.radiusDefault),
            ),
          ),
        );
      },
    );
  }

  // ---------- Mobile ----------
  Widget _buildMobile() {
    return Scaffold(
      backgroundColor: AppColors.surfaceContainerLow,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        shape: const Border(
          bottom: BorderSide(color: AppColors.outlineVariant),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, size: 20),
          onPressed: () => Navigator.of(context).pop(false),
          tooltip: 'Kembali',
        ),
        title: Text('Input Hasil Kerja', style: AppTypography.titleMd),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: AppSpacing.gutterLg),
            child: Center(
              child:
                  ValueListenableBuilder<
                    ({
                      int totalRows,
                      int filled,
                      double totalQty,
                      double amount,
                    })
                  >(
                    valueListenable: _summaryNotifier,
                    builder: (_, summary, _) => Text(
                      '${summary.totalRows} / 100 baris',
                      style: AppTypography.labelSm.copyWith(
                        color: AppColors.onSurfaceVariant,
                      ),
                    ),
                  ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.gutterLg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildQuickFillCard(),
            const SizedBox(height: AppSpacing.gutterMd),
            ValueListenableBuilder<List<_BulkRow>>(
              valueListenable: _rowsNotifier,
              builder: (_, rows, _) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var i = 0; i < rows.length; i++) ...[
                      _buildMobileRowCard(i, rows[i]),
                      const SizedBox(height: AppSpacing.gutterMd),
                    ],
                    _addRowButton(fullWidth: true),
                  ],
                );
              },
            ),
          ],
        ),
      ),
      bottomNavigationBar: _buildMobileFooter(),
    );
  }

  Widget _buildQuickFillCard() {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.gutterLg),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusDefault),
        border: Border.all(color: AppColors.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Nilai Default Baris Baru',
                  style: AppTypography.labelLg,
                ),
              ),
              ValueListenableBuilder<bool>(
                valueListenable: _applyDefaultsNotifier,
                builder: (_, value, _) {
                  return Semantics(
                    label: 'Terapkan ke baris baru',
                    child: Checkbox(
                      value: value,
                      activeColor: AppColors.primary,
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      visualDensity: VisualDensity.compact,
                      onChanged: (v) {
                        if (v != null) _applyDefaultsNotifier.value = v;
                      },
                    ),
                  );
                },
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.gutterMd),
          ValueListenableBuilder<DateTime>(
            valueListenable: _defaultDateNotifier,
            builder: (_, date, _) {
              return PieceRateDateField(
                label: 'Tanggal',
                showLabel: false,
                value: date,
                onChanged: (v) {
                  if (v != null) _defaultDateNotifier.value = v;
                },
              );
            },
          ),
          const SizedBox(height: AppSpacing.gutterSm),
          ValueListenableBuilder<String?>(
            valueListenable: _defaultItemIdNotifier,
            builder: (_, itemId, _) {
              return AppFilterDropdown<String>(
                value: itemId ?? '',
                onChanged: (v) {
                  _defaultItemIdNotifier.value = (v == null || v.isEmpty)
                      ? null
                      : v;
                },
                items: [
                  const DropdownMenuItem(value: '', child: Text('Pilih Item')),
                  ..._itemOptions.map(
                    (e) => DropdownMenuItem(
                      value: e.id,
                      child: Text(
                        '[${e.code}] ${e.name} — ${formatPieceRateRp(e.rate)}',
                        overflow: TextOverflow.ellipsis,
                      ),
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

  Widget _labeled(String label, Widget child) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(label, style: AppTypography.labelSm),
        const SizedBox(height: AppSpacing.gutterXs),
        child,
      ],
    );
  }

  Widget _buildMobileRowCard(int index, _BulkRow row) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.gutterLg),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusDefault),
        border: Border.all(color: AppColors.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Text(
                'Baris #${index + 1}',
                style: AppTypography.monoSm.copyWith(
                  color: AppColors.onSurfaceVariant,
                ),
              ),
              const Spacer(),
              IconButton(
                onPressed: () => _removeRow(row),
                icon: const Icon(Icons.close, size: 18),
                color: AppColors.onSurfaceVariant,
                tooltip: 'Hapus baris ${index + 1}',
                constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
                padding: EdgeInsets.zero,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.gutterSm),
          ValueListenableBuilder<_RowSelection>(
            valueListenable: row.selection,
            builder: (_, selection, _) {
              final item = _itemById(_itemOptions, selection.itemId);
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _labeled(
                    'Karyawan',
                    _employeeDropdown(
                      selection,
                      (v) => _onEmployeeSelected(row, v),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.gutterSm),
                  _labeled(
                    'Item Borongan',
                    _itemDropdown(selection, (v) => _onItemSelected(row, v)),
                  ),
                  const SizedBox(height: AppSpacing.gutterSm),
                  _labeled(
                    'Tanggal',
                    ValueListenableBuilder<DateTime>(
                      valueListenable: row.date,
                      builder: (_, date, _) {
                        return PieceRateDateField(
                          label: 'Tanggal',
                          showLabel: false,
                          value: date,
                          onChanged: (v) {
                            if (v != null) row.date.value = v;
                          },
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: AppSpacing.gutterSm),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: _labeled(
                          'Qty (${item?.unit ?? 'pcs'})',
                          _qtyField(row),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.gutterSm),
                      Expanded(child: _labeled('Tarif (Rp)', _rateField(row))),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.gutterSm),
                  _labeled('Catatan (opsional)', _notesField(row)),
                ],
              );
            },
          ),
          const SizedBox(height: AppSpacing.gutterSm),
          Container(
            padding: const EdgeInsets.only(top: AppSpacing.gutterSm),
            decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: AppColors.outlineVariant)),
            ),
            child: Row(
              children: [
                Text(
                  'Subtotal',
                  style: AppTypography.labelSm.copyWith(
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
                const Spacer(),
                _subtotalText(row, web: false),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMobileFooter() {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.outlineVariant)),
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.gutterLg,
        vertical: AppSpacing.gutterMd,
      ),
      child: SafeArea(
        top: false,
        child:
            ValueListenableBuilder<
              ({int totalRows, int filled, double totalQty, double amount})
            >(
              valueListenable: _summaryNotifier,
              builder: (_, summary, _) {
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Total: ${summary.filled} baris · ${_formatQty(summary.totalQty)} unit',
                            style: AppTypography.labelSm.copyWith(
                              color: AppColors.onSurfaceVariant,
                            ),
                          ),
                        ),
                        Text(
                          formatPieceRateRp(summary.amount),
                          style: AppTypography.titleMd.copyWith(
                            color: AppColors.primary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.gutterSm),
                    Row(
                      children: [
                        Expanded(
                          child: AppSecondaryButton(
                            label: 'Batal',
                            isFullWidth: true,
                            onPressed: () => Navigator.of(context).pop(false),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.gutterMd),
                        Expanded(
                          child: AppPrimaryButton(
                            label: 'Simpan',
                            isFullWidth: true,
                            onPressed: _submit,
                          ),
                        ),
                      ],
                    ),
                  ],
                );
              },
            ),
      ),
    );
  }

  // ---------- Web (dialog) ----------
  Widget _buildWebDialog() {
    final screenHeight = MediaQuery.of(context).size.height;
    return Dialog(
      insetPadding: const EdgeInsets.all(AppSpacing.gutterLg),
      backgroundColor: AppColors.surface,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.large),
        side: const BorderSide(color: AppColors.border),
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: 1120,
          maxHeight: screenHeight - AppSpacing.gutterLg * 2,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildWebHeader(),
            Flexible(
              child: Container(
                color: AppColors.surfaceContainerLow,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(AppSpacing.gutterXl),
                  child: _buildWebTableCard(),
                ),
              ),
            ),
            _buildWebFooter(),
          ],
        ),
      ),
    );
  }

  Widget _buildWebHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.gutterXl,
        vertical: AppSpacing.gutterLg,
      ),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(bottom: BorderSide(color: AppColors.outlineVariant)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Input Hasil Kerja',
                  style: AppTypography.headlineLg.copyWith(
                    fontSize: 20,
                    height: 28 / 20,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: AppSpacing.gutterXs),
                Text(
                  'Catat hasil produksi beberapa karyawan sekaligus.',
                  style: AppTypography.bodyMd.copyWith(
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.gutterMd),
          InkWell(
            onTap: () => Navigator.of(context).pop(false),
            borderRadius: BorderRadius.circular(AppSpacing.radiusDefault),
            child: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(AppSpacing.radiusDefault),
                border: Border.all(color: AppColors.outlineVariant),
              ),
              alignment: Alignment.center,
              child: const Icon(
                Icons.close,
                size: 20,
                color: AppColors.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Text _headerText(String label) {
    return Text(
      label,
      style: AppTypography.labelSm.copyWith(color: AppColors.onSurfaceVariant),
    );
  }

  Widget _buildWebTableCard() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusDefault),
        border: Border.all(color: AppColors.outlineVariant),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              final tableWidth = constraints.maxWidth < 1020
                  ? 1020.0
                  : constraints.maxWidth;
              return SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: SizedBox(
                  width: tableWidth,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _buildWebHeaderRow(),
                      ValueListenableBuilder<List<_BulkRow>>(
                        valueListenable: _rowsNotifier,
                        builder: (_, rows, _) {
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              for (var i = 0; i < rows.length; i++)
                                _buildWebRow(
                                  i,
                                  rows[i],
                                  showDivider: i < rows.length - 1,
                                ),
                            ],
                          );
                        },
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
          _buildWebAddBar(),
        ],
      ),
    );
  }

  Widget _buildWebHeaderRow() {
    const gap = SizedBox(width: AppSpacing.gutterSm);
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.gutterMd,
        vertical: AppSpacing.gutterMd,
      ),
      decoration: const BoxDecoration(
        color: AppColors.surfaceContainerLow,
        border: Border(bottom: BorderSide(color: AppColors.outlineVariant)),
      ),
      child: Row(
        children: [
          SizedBox(width: 40, child: _headerText('#')),
          gap,
          Expanded(flex: 3, child: _headerText('Karyawan')),
          gap,
          Expanded(flex: 3, child: _headerText('Item Borongan')),
          gap,
          Expanded(flex: 2, child: _headerText('Tanggal')),
          gap,
          SizedBox(width: 96, child: _headerText('Qty')),
          gap,
          SizedBox(width: 124, child: _headerText('Tarif (Rp)')),
          gap,
          Expanded(
            flex: 2,
            child: Align(
              alignment: Alignment.centerRight,
              child: _headerText('Subtotal'),
            ),
          ),
          gap,
          Expanded(flex: 3, child: _headerText('Catatan (opsional)')),
          gap,
          const SizedBox(width: 48),
        ],
      ),
    );
  }

  Widget _buildWebRow(int index, _BulkRow row, {required bool showDivider}) {
    const gap = SizedBox(width: AppSpacing.gutterSm);
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.gutterMd,
        vertical: AppSpacing.gutterSm,
      ),
      decoration: BoxDecoration(
        border: showDivider
            ? const Border(bottom: BorderSide(color: AppColors.outlineVariant))
            : null,
      ),
      child: ValueListenableBuilder<_RowSelection>(
        valueListenable: row.selection,
        builder: (_, selection, _) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              SizedBox(
                width: 40,
                child: Text(
                  '${index + 1}',
                  style: AppTypography.monoSm.copyWith(
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
              ),
              gap,
              Expanded(
                flex: 3,
                child: _employeeDropdown(
                  selection,
                  (v) => _onEmployeeSelected(row, v),
                ),
              ),
              gap,
              Expanded(
                flex: 3,
                child: _itemDropdown(selection, (v) => _onItemSelected(row, v)),
              ),
              gap,
              Expanded(
                flex: 2,
                child: ValueListenableBuilder<DateTime>(
                  valueListenable: row.date,
                  builder: (_, date, _) {
                    return PieceRateDateField(
                      label: 'Tanggal',
                      showLabel: false,
                      value: date,
                      onChanged: (v) {
                        if (v != null) row.date.value = v;
                      },
                    );
                  },
                ),
              ),
              gap,
              SizedBox(width: 96, child: _qtyField(row)),
              gap,
              SizedBox(width: 124, child: _rateField(row)),
              gap,
              Expanded(
                flex: 2,
                child: Align(
                  alignment: Alignment.centerRight,
                  child: _subtotalText(row, web: true),
                ),
              ),
              gap,
              Expanded(flex: 3, child: _notesField(row)),
              gap,
              SizedBox(
                width: 48,
                child: Align(
                  alignment: Alignment.centerRight,
                  child: IconButton(
                    onPressed: () => _removeRow(row),
                    icon: const Icon(Icons.close, size: 18),
                    color: AppColors.onSurfaceVariant,
                    tooltip: 'Hapus baris ${index + 1}',
                    constraints: const BoxConstraints(
                      minWidth: 36,
                      minHeight: 36,
                    ),
                    padding: EdgeInsets.zero,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildWebAddBar() {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.gutterLg,
        vertical: AppSpacing.gutterMd,
      ),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.outlineVariant)),
      ),
      child: Row(
        children: [
          _addRowButton(fullWidth: false),
          const Spacer(),
          ValueListenableBuilder<
            ({int totalRows, int filled, double totalQty, double amount})
          >(
            valueListenable: _summaryNotifier,
            builder: (_, summary, _) => Text(
              '${summary.totalRows} / 100 baris',
              style: AppTypography.labelSm.copyWith(
                color: AppColors.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWebFooter() {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.gutterXl,
        vertical: AppSpacing.gutterMd,
      ),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.outlineVariant)),
      ),
      child: Row(
        children: [
          Expanded(
            child:
                ValueListenableBuilder<
                  ({int totalRows, int filled, double totalQty, double amount})
                >(
                  valueListenable: _summaryNotifier,
                  builder: (_, summary, _) {
                    return Text.rich(
                      TextSpan(
                        text:
                            'Total: ${summary.filled} baris · ${_formatQty(summary.totalQty)} unit · ',
                        style: AppTypography.titleMd,
                        children: [
                          TextSpan(
                            text: formatPieceRateRp(summary.amount),
                            style: AppTypography.titleMd.copyWith(
                              color: AppColors.primary,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
          ),
          const SizedBox(width: AppSpacing.gutterMd),
          SizedBox(
            width: 150,
            child: AppSecondaryButton(
              label: 'Batal',
              isFullWidth: true,
              onPressed: () => Navigator.of(context).pop(false),
            ),
          ),
          const SizedBox(width: AppSpacing.gutterSm),
          SizedBox(
            width: 150,
            child: AppPrimaryButton(
              label: 'Simpan',
              isFullWidth: true,
              onPressed: _submit,
            ),
          ),
        ],
      ),
    );
  }
}
