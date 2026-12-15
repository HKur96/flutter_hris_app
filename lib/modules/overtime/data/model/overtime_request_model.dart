import 'package:flutter_hris_app/modules/overtime/domain/entity/overtime_enums.dart';
import 'package:flutter_hris_app/modules/overtime/domain/entity/overtime_request.dart';

class OvertimeRequestModel extends OvertimeRequest {
  const OvertimeRequestModel({
    required super.id,
    required super.employeeId,
    super.employeeName = '',
    super.employeeNik = '',
    required super.overtimeDate,
    required super.startTime,
    required super.endTime,
    required super.durationMinutes,
    required super.durationHours,
    required super.reason,
    required super.status,
    super.approvedBy,
    super.approvedAt,
    super.estimatedOvertimePay,
    super.createdAt,
    super.updatedAt,
  });

  static DateTime _requiredDate(dynamic value, String field) {
    final parsed = DateTime.tryParse(value?.toString() ?? '');
    if (parsed == null) {
      throw FormatException('Invalid or missing $field: $value');
    }
    return parsed;
  }

  static DateTime? _nullableDate(dynamic value) {
    if (value == null || value.toString().isEmpty) return null;
    return DateTime.tryParse(value.toString());
  }

  static double _toDouble(dynamic value) {
    if (value is num) return value.toDouble();
    return double.tryParse(value?.toString() ?? '') ?? 0;
  }

  factory OvertimeRequestModel.fromJson(Map<String, dynamic> json) {
    return OvertimeRequestModel(
      id: json['id']?.toString() ?? '',
      employeeId: json['employee_id']?.toString() ?? '',
      employeeName: json['employee_name']?.toString() ?? '',
      employeeNik: json['employee_nik']?.toString() ?? '',
      overtimeDate: _requiredDate(json['overtime_date'], 'overtime_date'),
      startTime: _requiredDate(json['start_time'], 'start_time'),
      endTime: _requiredDate(json['end_time'], 'end_time'),
      durationMinutes: (json['duration_minutes'] as num?)?.toInt() ?? 0,
      durationHours: _toDouble(json['duration_hours']),
      reason: json['reason']?.toString() ?? '',
      status: OvertimeStatus.fromValue(json['status']?.toString()),
      approvedBy: json['approved_by']?.toString(),
      approvedAt: _nullableDate(json['approved_at']),
      estimatedOvertimePay: json['estimated_overtime_pay'] == null
          ? null
          : _toDouble(json['estimated_overtime_pay']),
      createdAt: _nullableDate(json['created_at']),
      updatedAt: _nullableDate(json['updated_at']),
    );
  }

  static String _formatDate(DateTime date) {
    final year = date.year.toString().padLeft(4, '0');
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');

    return '$year-$month-$day';
  }

  static Map<String, dynamic> draftToJson(OvertimeRequestDraft draft) {
    return {
      'employee_id': draft.employeeId,
      'overtime_date': _formatDate(draft.overtimeDate),
      'start_time': draft.startTime.toUtc().toIso8601String(),
      'end_time': draft.endTime.toUtc().toIso8601String(),
      'reason': draft.reason.trim(),
    };
  }
}
