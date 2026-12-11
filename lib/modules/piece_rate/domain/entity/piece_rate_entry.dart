import 'package:equatable/equatable.dart';
import 'package:flutter_hris_app/core/config/enum.dart';

/// Pencatatan hasil kerja borongan (`piece_rate_entries`) beserta snapshot
/// nama karyawan/barang dari JOIN backend dan tarif historis (`rate`).
class PieceRateEntry extends Equatable {
  final String id;
  final String employeeId;
  final String employeeName;
  final String employeeNik;
  final String employeeDepartment;
  final String employeePosition;
  final CompensationType employeeCompensationType;
  final String itemId;
  final String itemName;
  final String itemCode;
  final String itemUnit;
  final String? itemImage;
  final DateTime workDate;
  final double quantity;
  final double rate;
  final double totalAmount;
  final String? notes;
  final String? createdByEmail;

  const PieceRateEntry({
    required this.id,
    required this.employeeId,
    this.employeeName = '',
    this.employeeNik = '',
    this.employeeDepartment = '',
    this.employeePosition = '',
    this.employeeCompensationType = CompensationType.fixed,
    required this.itemId,
    this.itemName = '',
    this.itemCode = '',
    this.itemUnit = 'pcs',
    this.itemImage,
    required this.workDate,
    required this.quantity,
    required this.rate,
    required this.totalAmount,
    this.notes,
    this.createdByEmail,
  });

  /// Label kuantitas ringkas: bilangan bulat tanpa desimal, desimal dipangkas.
  String get quantityLabel => _formatNumber(quantity);

  String get rateLabel => _formatNumber(rate);

  String _formatNumber(double value) {
    if (value == value.truncateToDouble()) return value.toInt().toString();
    return value
        .toStringAsFixed(2)
        .replaceAll(RegExp(r'0+$'), '')
        .replaceAll(RegExp(r'\.$'), '');
  }

  PieceRateEntry copyWith({
    String? id,
    String? employeeId,
    String? employeeName,
    String? employeeNik,
    String? employeeDepartment,
    String? employeePosition,
    CompensationType? employeeCompensationType,
    String? itemId,
    String? itemName,
    String? itemCode,
    String? itemUnit,
    String? itemImage,
    DateTime? workDate,
    double? quantity,
    double? rate,
    double? totalAmount,
    String? notes,
    String? createdByEmail,
  }) {
    return PieceRateEntry(
      id: id ?? this.id,
      employeeId: employeeId ?? this.employeeId,
      employeeName: employeeName ?? this.employeeName,
      employeeNik: employeeNik ?? this.employeeNik,
      employeeDepartment: employeeDepartment ?? this.employeeDepartment,
      employeePosition: employeePosition ?? this.employeePosition,
      employeeCompensationType:
          employeeCompensationType ?? this.employeeCompensationType,
      itemId: itemId ?? this.itemId,
      itemName: itemName ?? this.itemName,
      itemCode: itemCode ?? this.itemCode,
      itemUnit: itemUnit ?? this.itemUnit,
      itemImage: itemImage ?? this.itemImage,
      workDate: workDate ?? this.workDate,
      quantity: quantity ?? this.quantity,
      rate: rate ?? this.rate,
      totalAmount: totalAmount ?? this.totalAmount,
      notes: notes ?? this.notes,
      createdByEmail: createdByEmail ?? this.createdByEmail,
    );
  }

  @override
  List<Object?> get props => [
    id,
    employeeId,
    employeeName,
    employeeNik,
    employeeDepartment,
    employeePosition,
    employeeCompensationType,
    itemId,
    itemName,
    itemCode,
    itemUnit,
    itemImage,
    workDate,
    quantity,
    rate,
    totalAmount,
    notes,
    createdByEmail,
  ];
}
