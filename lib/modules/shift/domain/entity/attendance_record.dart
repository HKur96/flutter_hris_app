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

/// Data awal presensi sesuai desain Stitch (`shift_presensi_data_presensi_*`).
class AttendanceSampleData {
  AttendanceSampleData._();

  static List<AttendanceRecord> initialRecords() => [
    AttendanceRecord(
      id: 'att-1',
      employeeId: 'emp-1',
      employeeName: 'Budi Santoso',
      employeeNik: 'SBX-0014',
      date: DateTime(2026, 12, 3),
      shiftName: 'Shift Pagi',
      shiftHours: '08:00 – 16:00',
      clockIn: '07:56',
      clockOut: '16:04',
      durationLabel: '8j 8m',
      source: 'GPS',
      status: AttendanceStatus.present,
    ),
    AttendanceRecord(
      id: 'att-2',
      employeeId: 'emp-2',
      employeeName: 'Siti Aminah',
      employeeNik: 'SBX-0018',
      date: DateTime(2026, 12, 3),
      shiftName: 'Shift Pagi',
      shiftHours: '08:00 – 16:00',
      clockIn: '08:22',
      clockOut: '16:15',
      durationLabel: '7j 53m',
      source: 'Manual',
      status: AttendanceStatus.late,
    ),
    AttendanceRecord(
      id: 'att-3',
      employeeId: 'emp-3',
      employeeName: 'Dewi Kartika',
      employeeNik: 'SBX-0021',
      date: DateTime(2026, 12, 3),
      shiftName: 'Shift Siang',
      shiftHours: '14:00 – 22:00',
      status: AttendanceStatus.leave,
    ),
    AttendanceRecord(
      id: 'att-4',
      employeeId: 'emp-4',
      employeeName: 'Agus Salim',
      employeeNik: 'SBX-0024',
      date: DateTime(2026, 12, 3),
      shiftName: 'Shift Pagi',
      shiftHours: '08:00 – 16:00',
      status: AttendanceStatus.absent,
    ),
  ];
}
