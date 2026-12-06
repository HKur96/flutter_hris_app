import 'package:flutter_hris_app/modules/shift/domain/entity/attendance_record.dart';
import 'package:flutter_hris_app/modules/shift/domain/entity/shift_enums.dart';

class AttendanceRecordModel extends AttendanceRecord {
  const AttendanceRecordModel({
    required super.id,
    required super.employeeId,
    required super.employeeName,
    required super.employeeNik,
    required super.date,
    required super.shiftName,
    required super.shiftHours,
    required super.status,
    super.clockIn,
    super.clockOut,
    super.durationLabel,
    super.source,
  });

  factory AttendanceRecordModel.fromJson(Map<String, dynamic> json) {
    final rawDate = (json['date'] ?? json['work_date'])?.toString() ?? '';
    final parsedDate = DateTime.tryParse(rawDate) ?? DateTime.now();
    return AttendanceRecordModel(
      id: json['id']?.toString() ?? '',
      employeeId: json['employee_id']?.toString() ?? '',
      employeeName: json['employee_name']?.toString() ?? '',
      employeeNik: json['employee_nik']?.toString() ?? '',
      date: parsedDate,
      shiftName: json['shift_name']?.toString() ?? '',
      shiftHours: json['shift_hours']?.toString() ?? '',
      clockIn: json['check_in']?.toString(),
      clockOut: json['check_out']?.toString(),
      durationLabel: json['duration_label']?.toString(),
      source: json['source']?.toString(),
      status: AttendanceStatus.fromValue(json['status']?.toString() ?? ''),
    );
  }
}
