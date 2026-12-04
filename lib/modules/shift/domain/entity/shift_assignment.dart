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
