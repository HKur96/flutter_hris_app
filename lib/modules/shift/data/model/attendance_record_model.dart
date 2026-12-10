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
    required super.status,
    super.clockIn,
    super.clockOut,
    super.durationMinutes,
    required super.startTime,
    required super.endTime,
  });

  factory AttendanceRecordModel.fromJson(Map<String, dynamic> json) {
    final rawDate = (json['date'] ?? json['work_date'])?.toString() ?? '';
    final parsedDate = DateTime.tryParse(rawDate) ?? DateTime.now();
    return AttendanceRecordModel(
      id: json['id']?.toString() ?? '',
      employeeId: json['employee_id']?.toString() ?? '',
      employeeName: json['employee_name']?.toString() ?? '',
      employeeNik: json['nik']?.toString() ?? '',
      date: parsedDate,
      shiftName: json['shift_name']?.toString() ?? '',
      clockIn: DateTime.tryParse(json['check_in']?.toString() ?? '')
          ?.add(DateTime.now().timeZoneOffset),
      clockOut: DateTime.tryParse(json['check_out']?.toString() ?? '')
          ?.add(DateTime.now().timeZoneOffset),
      durationMinutes: json['duration_minutes']?.toInt(),
      status: AttendanceStatus.fromValue(json['status']?.toString() ?? ''),
      startTime: json['start_time']?.toString() ?? '',
      endTime: json['end_time']?.toString() ?? '',
    );
  }
}
