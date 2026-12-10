import 'package:equatable/equatable.dart';
import 'package:flutter_hris_app/core/utils/date_formatter.dart';
import 'package:flutter_hris_app/modules/shift/domain/entity/shift_enums.dart';

/// Entitas catatan presensi harian karyawan.
class AttendanceRecord extends Equatable {
  final String id;
  final String employeeId;
  final String employeeName;
  final String employeeNik;
  final DateTime date;
  final String shiftName;
  final DateTime? clockIn;
  final DateTime? clockOut;
  final int? durationMinutes;
  final AttendanceStatus status;
  final String startTime;
  final String endTime;

  const AttendanceRecord({
    required this.id,
    required this.employeeId,
    required this.employeeName,
    required this.employeeNik,
    required this.date,
    required this.shiftName,
    this.clockIn,
    this.clockOut,
    this.durationMinutes,
    required this.status,
    required this.startTime,
    required this.endTime,
  });

  String get compactHours => '$startTime - $endTime';
  String get displayClockIn {
    return clockIn == null ? '—' : DateFormatter.dateTimeToString(clockIn!, 'HH:mm');
  }
  String get displayClockOut {
    return clockOut == null ? '—' : DateFormatter.dateTimeToString(clockOut!, 'HH:mm');
  }

  String get displayDurationLabel {
    if (durationMinutes == null) return '-';

    int hours = durationMinutes! ~/ 60;
    int minutes = durationMinutes! % 60;
    return '$hours jam $minutes menit';
  }

  AttendanceRecord copyWith({
    String? id,
    String? employeeId,
    String? employeeName,
    String? employeeNik,
    DateTime? date,
    String? shiftName,
    DateTime? clockIn,
    DateTime? clockOut,
    int? durationMinutes,
    AttendanceStatus? status,
    String? startTime,
    String? endTime,
  }) {
    return AttendanceRecord(
      id: id ?? this.id,
      employeeId: employeeId ?? this.employeeId,
      employeeName: employeeName ?? this.employeeName,
      employeeNik: employeeNik ?? this.employeeNik,
      date: date ?? this.date,
      shiftName: shiftName ?? this.shiftName,
      clockIn: clockIn ?? this.clockIn,
      clockOut: clockOut ?? this.clockOut,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      status: status ?? this.status,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
    );
  }

  @override
  List<Object?> get props => [
    id,
    employeeId,
    employeeName,
    employeeNik,
    date,
    shiftName,
    clockIn,
    clockOut,
    durationMinutes,
    status,
    startTime,
    endTime,
  ];
}
