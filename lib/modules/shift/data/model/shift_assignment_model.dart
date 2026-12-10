import 'package:flutter_hris_app/modules/shift/domain/entity/shift_assignment.dart';

class ShiftAssignmentModel extends ShiftAssignment {
  const ShiftAssignmentModel({
    required super.id,
    required super.date,
    required super.employeeNik,
    required super.shiftId,
    required super.shiftName,
    required super.startTime,
    required super.endTime,
    required super.isOvernight,
    required super.employeeId,
    required super.employeeName,
  });

  factory ShiftAssignmentModel.fromJson(Map<String, dynamic> json) {
    final rawDate = (json['date'] ?? json['work_date'])?.toString() ?? '';
    final parsedDate = DateTime.tryParse(rawDate) ?? DateTime.now();

    return ShiftAssignmentModel(
      id: json['id']?.toString() ?? '',
      date: parsedDate,
      employeeNik: json['nik']?.toString() ?? '',
      shiftId: json['shift_id']?.toString() ?? '',
      shiftName: json['shift_name']?.toString() ?? '',
      startTime: json['start_time']?.toString() ?? '',
      endTime: json['end_time']?.toString() ?? '',
      isOvernight: json['is_overnight'] == true || json['is_overnight'] == 1,
      employeeId: json['employee_id']?.toString() ?? '',
      employeeName: json['employee_name']?.toString() ?? '',
    );
  }
}
