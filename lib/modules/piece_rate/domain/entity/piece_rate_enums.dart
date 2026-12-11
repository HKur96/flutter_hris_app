import 'package:flutter_hris_app/core/config/base_pagination.dart';
import 'package:flutter_hris_app/modules/piece_rate/domain/entity/piece_rate_entry.dart';

/// Tab utama pada layar Produksi Borongan.
enum PieceRateTab { entries, items }

/// Filter status katalog item.
enum PieceRateItemStatusFilter { all, active, inactive }

extension PieceRateItemStatusFilterX on PieceRateItemStatusFilter {
  String get label => switch (this) {
    PieceRateItemStatusFilter.all => 'Semua',
    PieceRateItemStatusFilter.active => 'Aktif',
    PieceRateItemStatusFilter.inactive => 'Nonaktif',
  };

  bool? get isActiveValue => switch (this) {
    PieceRateItemStatusFilter.all => null,
    PieceRateItemStatusFilter.active => true,
    PieceRateItemStatusFilter.inactive => false,
  };
}

/// Rentang cepat filter tanggal entri.
enum PieceRateQuickRange { today, last7Days, thisMonth, last30Days, all }

extension PieceRateQuickRangeX on PieceRateQuickRange {
  String get label => switch (this) {
    PieceRateQuickRange.today => 'Hari Ini',
    PieceRateQuickRange.last7Days => '7 Hari',
    PieceRateQuickRange.thisMonth => 'Bulan Ini',
    PieceRateQuickRange.last30Days => '30 Hari Terakhir',
    PieceRateQuickRange.all => 'Semua',
  };

  ({DateTime? start, DateTime? end}) rangeEndingToday(DateTime today) {
    final end = DateTime(today.year, today.month, today.day);
    return switch (this) {
      PieceRateQuickRange.today => (start: end, end: end),
      PieceRateQuickRange.thisMonth => (
        start: DateTime(end.year, end.month, 1),
        end: end,
      ),
      PieceRateQuickRange.last7Days => (
        start: end.subtract(const Duration(days: 6)),
        end: end,
      ),
      PieceRateQuickRange.last30Days => (
        start: end.subtract(const Duration(days: 29)),
        end: end,
      ),
      PieceRateQuickRange.all => (start: null, end: null),
    };
  }
}

/// Hasil list entri: pagination standar + agregasi meta backend
/// (`total_quantity` & `total_amount` untuk seluruh data terfilter).
class PieceRateEntryPage {
  final BasePagination<PieceRateEntry> pagination;
  final double totalQuantity;
  final double totalAmount;

  const PieceRateEntryPage({
    required this.pagination,
    this.totalQuantity = 0,
    this.totalAmount = 0,
  });
}

/// Draf satu baris pada Input Hasil Kerja Massal.
class BulkEntryDraft {
  final String employeeId;
  final String itemId;
  final DateTime workDate;
  final double quantity;
  final double? rate;
  final String? notes;

  const BulkEntryDraft({
    required this.employeeId,
    required this.itemId,
    required this.workDate,
    required this.quantity,
    this.rate,
    this.notes,
  });

  double get totalAmount => quantity * (rate ?? 0);
}
