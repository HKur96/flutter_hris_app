
import 'package:equatable/equatable.dart';
import 'package:flutter_hris_app/modules/overtime/domain/entity/overtime_enums.dart';

class OvertimeRequest extends Equatable {
  final String id;
  final String employeeId;

  // Snapshot informasi karyawan dari backend.
  final String employeeName;
  final String employeeNik;

  final DateTime overtimeDate;
  final DateTime startTime;
  final DateTime endTime;

  // Durasi dihitung oleh backend, bukan oleh client.
  final int durationMinutes;
  final double durationHours;

  final String reason;
  final OvertimeStatus status;

  final String? approvedBy;
  final DateTime? approvedAt;

  final double? estimatedOvertimePay;

  final DateTime? createdAt;
  final DateTime? updatedAt;

  const OvertimeRequest({
    required this.id,
    required this.employeeId,
    this.employeeName = '',
    this.employeeNik = '',
    required this.overtimeDate,
    required this.startTime,
    required this.endTime,
    required this.durationMinutes,
    required this.durationHours,
    required this.reason,
    required this.status,
    this.approvedBy,
    this.approvedAt,
    this.estimatedOvertimePay,
    this.createdAt,
    this.updatedAt,
  });

  String get durationLabel {
    final hours = durationMinutes ~/ 60;
    final minutes = durationMinutes % 60;

    if (hours == 0) return '$minutes menit';
    if (minutes == 0) return '$hours jam';

    return '$hours jam $minutes menit';
  }

  @override
  List<Object?> get props => [
    id,
    employeeId,
    employeeName,
    employeeNik,
    overtimeDate,
    startTime,
    endTime,
    durationMinutes,
    durationHours,
    reason,
    status,
    approvedBy,
    approvedAt,
    estimatedOvertimePay,
    createdAt,
    updatedAt,
  ];
}

/// Draft pengajuan lembur.
///
/// Jangan memasukkan duration, status, approved_by, atau approved_at.
/// Semua field tersebut ditentukan oleh backend.
class OvertimeRequestDraft extends Equatable {
  final String employeeId;
  final DateTime overtimeDate;
  final DateTime startTime;
  final DateTime endTime;
  final String reason;

  const OvertimeRequestDraft({
    required this.employeeId,
    required this.overtimeDate,
    required this.startTime,
    required this.endTime,
    required this.reason,
  });

  @override
  List<Object?> get props => [
    employeeId,
    overtimeDate,
    startTime,
    endTime,
    reason,
  ];
}
