import 'package:flutter/material.dart';
import 'package:flutter_hris_app/modules/shift/domain/entity/shift.dart';

class ShiftModel extends Shift {
  const ShiftModel({
    required super.id,
    required super.name,
    required super.startTime,
    required super.endTime,
    required super.breakMinutes,
    required super.lateToleranceMinutes,
    required super.isActive,
  });

  static TimeOfDay parseTimeOfDay(dynamic raw) {
    if (raw is TimeOfDay) return raw;
    if (raw == null) {
      throw const FormatException('Waktu shift tidak boleh kosong');
    }

    var text = raw.toString().trim();
    if (text.contains('T')) {
      text = text.split('T').last;
    }

    final match = RegExp(r'^(\d{1,2}):(\d{2})(?::\d{2})?').firstMatch(text);
    if (match == null) {
      throw FormatException('Format waktu shift tidak valid: $raw');
    }

    final hour = int.parse(match.group(1)!);
    final minute = int.parse(match.group(2)!);
    if (hour < 0 || hour > 23 || minute < 0 || minute > 59) {
      throw FormatException('Nilai waktu shift di luar rentang: $raw');
    }

    return TimeOfDay(hour: hour, minute: minute);
  }

  factory ShiftModel.fromJson(Map<String, dynamic> json) => ShiftModel(
    id: json['id']?.toString() ?? '',
    name: json['name']?.toString() ?? '',
    startTime: parseTimeOfDay(json['start_time']),
    endTime: parseTimeOfDay(json['end_time']),
    breakMinutes: (json['break_minutes'] as num?)?.toInt() ?? 0,
    lateToleranceMinutes:
        (json['late_tolerance_minutes'] as num?)?.toInt() ?? 0,
    isActive: json['is_active'] == true || json['is_active'] == 1,
  );
}
