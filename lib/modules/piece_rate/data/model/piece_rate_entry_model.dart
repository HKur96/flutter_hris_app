import 'package:flutter_hris_app/core/config/enum.dart';
import 'package:flutter_hris_app/modules/piece_rate/domain/entity/piece_rate_enums.dart';
import 'package:flutter_hris_app/modules/piece_rate/domain/entity/piece_rate_entry.dart';

class PieceRateEntryModel extends PieceRateEntry {
  const PieceRateEntryModel({
    required super.id,
    required super.employeeId,
    super.employeeName = '',
    super.employeeNik = '',
    super.employeeDepartment = '',
    super.employeePosition = '',
    super.employeeCompensationType = CompensationType.fixed,
    required super.itemId,
    super.itemName = '',
    super.itemCode = '',
    super.itemUnit = 'pcs',
    super.itemImage,
    required super.workDate,
    required super.quantity,
    required super.rate,
    required super.totalAmount,
    super.notes,
    super.createdByEmail,
  });

  factory PieceRateEntryModel.fromJson(Map<String, dynamic> json) {
    double toDouble(dynamic value) => value is num
        ? value.toDouble()
        : double.tryParse('${value ?? ''}') ?? 0;

    return PieceRateEntryModel(
      id: json['id']?.toString() ?? '',
      employeeId: json['employee_id']?.toString() ?? '',
      employeeName: json['employee_name']?.toString() ?? '',
      employeeNik: json['employee_nik']?.toString() ?? '',
      employeeDepartment: json['employee_department']?.toString() ?? '',
      employeePosition: json['employee_position']?.toString() ?? '',
      employeeCompensationType: CompensationType.fromValue(
        json['employee_compensation_type']?.toString() ?? 'fixed',
      ),
      itemId: json['item_id']?.toString() ?? '',
      itemName: json['item_name']?.toString() ?? '',
      itemCode: json['item_code']?.toString() ?? '',
      itemUnit: json['item_unit']?.toString() ?? 'pcs',
      itemImage: json['item_image']?.toString(),
      workDate:
          DateTime.tryParse(json['work_date']?.toString() ?? '') ??
          DateTime.now(),
      quantity: toDouble(json['quantity']),
      rate: toDouble(json['rate']),
      totalAmount: toDouble(json['total_amount']),
      notes: json['notes']?.toString(),
      createdByEmail: json['created_by_email']?.toString(),
    );
  }

  static Map<String, dynamic> draftToJson(BulkEntryDraft draft) => {
    'employee_id': draft.employeeId,
    'item_id': draft.itemId,
    'work_date':
        '${draft.workDate.year.toString().padLeft(4, '0')}-${draft.workDate.month.toString().padLeft(2, '0')}-${draft.workDate.day.toString().padLeft(2, '0')}',
    'quantity': draft.quantity,
    if (draft.rate != null) 'rate': draft.rate,
    'notes': draft.notes?.trim().isNotEmpty == true
        ? draft.notes!.trim()
        : null,
  };
}
