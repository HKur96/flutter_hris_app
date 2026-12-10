import 'package:equatable/equatable.dart';

/// Entitas penugasan shift karyawan pada tanggal tertentu (Roster).
class ShiftAssignment extends Equatable {
  final String id;
  final DateTime date;
  final String employeeNik;
  final String shiftId;
  final String shiftName;
  final String startTime;
  final String endTime;
  final bool isOvernight;
  final String employeeId;
  final String employeeName;

  const ShiftAssignment({
    required this.id,
    required this.date,
    required this.employeeNik,
    required this.shiftId,
    required this.shiftName,
    required this.startTime,
    required this.endTime,
    required this.isOvernight,
    required this.employeeId,
    required this.employeeName,
  });

  String get compactHours {
    if (startTime.isEmpty && endTime.isEmpty) return '';
    return '$startTime–$endTime';
  }

  bool get isToday {
    final now = DateTime.now();

    return date.day == now.day &&
        date.month == now.month &&
        date.year == now.year;
  }

  @override
  List<Object?> get props => [
    id,
    date,
    employeeNik,
    shiftId,
    shiftName,
    startTime,
    endTime,
    isOvernight,
    employeeId,
    employeeName,
  ];
}
