import 'package:flutter_hris_app/modules/shift/domain/entity/shift_assignment.dart';

class ShiftAssignmentModel extends ShiftAssignment {
  const ShiftAssignmentModel({
    required super.id,
    required super.date,
    required super.shiftId,
    required super.shiftName,
    required super.shiftHours,
    required super.compactHours,
    required super.isOvernight,
    required super.employeeId,
    required super.employeeName,
    required super.employeeNik,
  });

  factory ShiftAssignmentModel.fromJson(Map<String, dynamic> json) {
    final rawDate = (json['date'] ?? json['work_date'])?.toString() ?? '';
    final parsedDate = DateTime.tryParse(rawDate) ?? DateTime.now();

    return ShiftAssignmentModel(
      id: json['id']?.toString() ?? '',
      date: parsedDate,
      shiftId: json['shift_id']?.toString() ?? '',
      shiftName: json['shift_name']?.toString() ?? '',
      shiftHours: json['shift_hours']?.toString() ?? '',
      compactHours: json['compact_hours']?.toString() ?? '',
      isOvernight: json['is_overnight'] == true || json['is_overnight'] == 1,
      employeeId: json['employee_id']?.toString() ?? '',
      employeeName: json['employee_name']?.toString() ?? '',
      employeeNik: json['employee_nik']?.toString() ?? '',
    );
  }
}
