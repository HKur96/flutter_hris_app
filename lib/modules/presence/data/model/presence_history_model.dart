import 'package:flutter_hris_app/core/utils/indonesia_time_helper.dart';
import 'package:flutter_hris_app/modules/presence/domain/entity/presence_history.dart';
import 'package:flutter_hris_app/modules/shift/domain/entity/shift_enums.dart';

class PresenceHistoryModel extends PresenceHistory {
  const PresenceHistoryModel({
    required super.id,
    super.employeeId,
    required super.date,
    super.shiftId,
    required super.shiftName,
    super.shiftHours,
    super.checkIn,
    super.checkOut,
    super.checkInLat,
    super.checkInLng,
    super.checkOutLat,
    super.checkOutLng,
    super.durationMinutes,
    super.source,
    super.status,
    super.note,
    super.recordedTimeZone,
    super.isToday,
    super.isOvernight,
  });

  factory PresenceHistoryModel.fromJson(Map<String, dynamic> json) {
    final rawDate = (json['work_date'] ?? json['date'])?.toString() ?? '';
    final parsedDate = DateTime.tryParse(rawDate) ?? DateTime.now();

    final rawCheckIn = (json['check_in'] ?? json['clock_in'])?.toString();
    final rawCheckOut = (json['check_out'] ?? json['clock_out'])?.toString();

    final checkIn = _parseTimestamp(rawCheckIn, parsedDate);
    final checkOut = _parseTimestamp(rawCheckOut, parsedDate);

    final detectedZone =
        IndonesiaTimeZoneHelper.extractTimeZoneFromIso(rawCheckIn) ??
        IndonesiaTimeZoneHelper.extractTimeZoneFromIso(rawCheckOut) ??
        IndonesiaTimeZoneHelper.extractTimeZoneFromIso(rawDate);

    final startTime =
        (json['shift_start_time'] ?? json['start_time'])?.toString() ?? '';
    final endTime =
        (json['shift_end_time'] ?? json['end_time'])?.toString() ?? '';
    final fallbackHours = (startTime.isNotEmpty && endTime.isNotEmpty)
        ? '$startTime – $endTime'
        : (json['time_range_label']?.toString() ?? '');
    final shiftHours = (json['shift_hours']?.toString().isNotEmpty ?? false)
        ? json['shift_hours'].toString()
        : fallbackHours;

    final rawLatIn = json['check_in_lat'] ?? json['lat'];
    final rawLngIn = json['check_in_lng'] ?? json['long'] ?? json['lng'];
    final rawLatOut = json['check_out_lat'];
    final rawLngOut = json['check_out_lng'];

    final durationMinutes = _toInt(json['duration_minutes']);

    final rawNote = json['notes'] ?? json['note'] ?? json['description'];
    final rawShiftName = json['shift_name']?.toString() ?? '';

    final nowZone =
        detectedZone ?? IndonesiaTimeZoneHelper.detectDeviceTimeZone();
    final zonedRecordDate = IndonesiaTimeZoneHelper.dateInZone(
      parsedDate,
      nowZone,
    );
    final zonedToday = IndonesiaTimeZoneHelper.todayInZone(nowZone);

    return PresenceHistoryModel(
      id: json['id']?.toString() ?? '',
      employeeId: json['employee_id']?.toString() ?? '',
      date: parsedDate,
      shiftId: json['shift_id']?.toString(),
      shiftName: rawShiftName.isNotEmpty ? rawShiftName : 'Shift Kerja',
      shiftHours: shiftHours,
      checkIn: checkIn,
      checkOut: checkOut,
      checkInLat: _toDouble(rawLatIn),
      checkInLng: _toDouble(rawLngIn),
      checkOutLat: _toDouble(rawLatOut),
      checkOutLng: _toDouble(rawLngOut),
      durationMinutes: durationMinutes,
      source: json['source']?.toString(),
      status: AttendanceStatus.fromValue(
        json['status']?.toString() ?? 'PRESENT',
      ),
      note: rawNote?.toString(),
      recordedTimeZone: detectedZone,
      isToday: zonedRecordDate == zonedToday,
      isOvernight: json['is_overnight'] == true,
    );
  }

  static DateTime? _parseTimestamp(String? raw, DateTime workDate) {
    if (raw == null || raw.trim().isEmpty) return null;
    final trimmed = raw.trim();
    final iso = DateTime.tryParse(trimmed);
    if (iso != null) return iso;

    final hmMatch = RegExp(r'^(\d{1,2}):(\d{2})').firstMatch(trimmed);
    if (hmMatch != null) {
      final hh = int.tryParse(hmMatch.group(1)!) ?? 0;
      final mm = int.tryParse(hmMatch.group(2)!) ?? 0;
      return DateTime(workDate.year, workDate.month, workDate.day, hh, mm);
    }
    return null;
  }

  static double? _toDouble(dynamic value) {
    if (value == null) return null;
    if (value is num) return value.toDouble();
    return double.tryParse(value.toString());
  }

  static int? _toInt(dynamic value) {
    if (value == null) return null;
    if (value is num) return value.toInt();
    return int.tryParse(value.toString());
  }
}
