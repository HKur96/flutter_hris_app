import 'package:equatable/equatable.dart';
import 'package:flutter_hris_app/modules/shift/domain/entity/shift_enums.dart';

/// Entitas catatan presensi harian karyawan.
class AttendanceRecord extends Equatable {
  final String id;
  final String employeeId;
  final String employeeName;
  final String employeeNik;
  final DateTime date;
  final String shiftName;
  final String shiftHours;
  final String? clockIn;
  final String? clockOut;
  final String? durationLabel;
  final String? source;
  final AttendanceStatus status;

  const AttendanceRecord({
    required this.id,
    required this.employeeId,
    required this.employeeName,
    required this.employeeNik,
    required this.date,
    required this.shiftName,
    required this.shiftHours,
    this.clockIn,
    this.clockOut,
    this.durationLabel,
    this.source,
    required this.status,
  });

  AttendanceRecord copyWith({
    String? id,
    String? employeeId,
    String? employeeName,
    String? employeeNik,
    DateTime? date,
    String? shiftName,
    String? shiftHours,
    String? clockIn,
    String? clockOut,
    String? durationLabel,
    String? source,
    AttendanceStatus? status,
  }) {
    return AttendanceRecord(
      id: id ?? this.id,
      employeeId: employeeId ?? this.employeeId,
      employeeName: employeeName ?? this.employeeName,
      employeeNik: employeeNik ?? this.employeeNik,
      date: date ?? this.date,
      shiftName: shiftName ?? this.shiftName,
      shiftHours: shiftHours ?? this.shiftHours,
      clockIn: clockIn ?? this.clockIn,
      clockOut: clockOut ?? this.clockOut,
      durationLabel: durationLabel ?? this.durationLabel,
      source: source ?? this.source,
      status: status ?? this.status,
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
    shiftHours,
    clockIn,
    clockOut,
    durationLabel,
    source,
    status,
  ];
}
