import 'package:equatable/equatable.dart';

/// Entitas penugasan shift karyawan pada tanggal tertentu (Roster).
class ShiftAssignment extends Equatable {
  final String id;
  final DateTime date;
  final String shiftId;
  final String shiftName;
  final String shiftHours;
  final String compactHours;
  final bool isOvernight;
  final String employeeId;
  final String employeeName;
  final String employeeNik;

  const ShiftAssignment({
    required this.id,
    required this.date,
    required this.shiftId,
    required this.shiftName,
    required this.shiftHours,
    required this.compactHours,
    required this.isOvernight,
    required this.employeeId,
    required this.employeeName,
    required this.employeeNik,
  });

  @override
  List<Object?> get props => [
    id,
    date,
    shiftId,
    shiftName,
    shiftHours,
    compactHours,
    isOvernight,
    employeeId,
    employeeName,
    employeeNik,
  ];
}

/// Opsi karyawan untuk filter & dialog Bulk Shift.
class RosterEmployeeOption extends Equatable {
  final String id;
  final String name;
  final String nik;

  const RosterEmployeeOption({
    required this.id,
    required this.name,
    required this.nik,
  });

  String get displayWithNik => '$name ($nik)';

  @override
  List<Object?> get props => [id, name, nik];
}

/// Data awal Penugasan Shift & Roster sesuai desain Stitch (`penugasan_shift_roster_*`).
class ShiftAssignmentSampleData {
  ShiftAssignmentSampleData._();

  static const List<RosterEmployeeOption> employees = [
    RosterEmployeeOption(id: 'budi', name: 'Budi Santoso', nik: 'SBX-0014'),
    RosterEmployeeOption(id: 'siti', name: 'Siti Aminah', nik: 'SBX-0018'),
    RosterEmployeeOption(id: 'dewi', name: 'Dewi Kartika', nik: 'SBX-0021'),
    RosterEmployeeOption(id: 'agus', name: 'Agus Salim', nik: 'SBX-0024'),
  ];

  static final List<DateTime> weekDates = List.generate(
    7,
    (index) => DateTime(2026, 12, 1 + index),
  );

  static List<ShiftAssignment> initialAssignments() => [
    ShiftAssignment(
      id: 'ros-1',
      date: DateTime(2026, 12, 3),
      shiftId: 'shift-pagi',
      shiftName: 'Shift Pagi',
      shiftHours: '08:00 – 16:00',
      compactHours: '08:00–16:00',
      isOvernight: false,
      employeeId: 'budi',
      employeeName: 'Budi Santoso',
      employeeNik: 'SBX-0014',
    ),
    ShiftAssignment(
      id: 'ros-2',
      date: DateTime(2026, 12, 3),
      shiftId: 'shift-malam',
      shiftName: 'Shift Malam',
      shiftHours: '22:00 – 06:00',
      compactHours: '22:00–06:00',
      isOvernight: true,
      employeeId: 'agus',
      employeeName: 'Agus Salim',
      employeeNik: 'SBX-0024',
    ),
    ShiftAssignment(
      id: 'ros-3',
      date: DateTime(2026, 12, 4),
      shiftId: 'shift-siang',
      shiftName: 'Shift Siang',
      shiftHours: '14:00 – 22:00',
      compactHours: '14:00–22:00',
      isOvernight: false,
      employeeId: 'dewi',
      employeeName: 'Dewi Kartika',
      employeeNik: 'SBX-0021',
    ),
  ];
}
