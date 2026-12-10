import 'package:equatable/equatable.dart';
import 'package:flutter_hris_app/core/utils/indonesia_time_helper.dart';
import 'package:flutter_hris_app/modules/shift/domain/entity/shift_enums.dart';

/// Entitas catatan & riwayat presensi karyawan (termasuk koordinat GPS, status, dan zona waktu).
class PresenceHistory extends Equatable {
  final String id;
  final String employeeId;
  final DateTime date;
  final String? shiftId;
  final String shiftName;
  final String shiftHours;
  final DateTime? checkIn;
  final DateTime? checkOut;
  final double? checkInLat;
  final double? checkInLng;
  final double? checkOutLat;
  final double? checkOutLng;
  final int? durationMinutes;
  final String? source;
  final AttendanceStatus status;
  final String? note;
  final IndonesiaTimeZone? recordedTimeZone;
  final bool isToday;
  final bool isOvernight;

  const PresenceHistory({
    required this.id,
    this.employeeId = '',
    required this.date,
    this.shiftId,
    required this.shiftName,
    this.shiftHours = '',
    this.checkIn,
    this.checkOut,
    this.checkInLat,
    this.checkInLng,
    this.checkOutLat,
    this.checkOutLng,
    this.durationMinutes,
    this.source,
    this.status = AttendanceStatus.present,
    this.note,
    this.recordedTimeZone,
    this.isToday = false,
    this.isOvernight = false,
  });

  bool get isPendingCheckOut => checkIn != null && checkOut == null;

  String get scheduleLabel =>
      shiftHours.isNotEmpty ? '$shiftName ($shiftHours)' : shiftName;

  String? get checkInGps {
    if (checkInLat == null || checkInLng == null) return null;
    return '${checkInLat!.toStringAsFixed(6)}, ${checkInLng!.toStringAsFixed(6)}';
  }

  String? get checkOutGps {
    if (checkOutLat == null || checkOutLng == null) return null;
    return '${checkOutLat!.toStringAsFixed(6)}, ${checkOutLng!.toStringAsFixed(6)}';
  }

  String? get durationLabel {
    if (durationMinutes != null) {
      return IndonesiaTimeZoneHelper.formatMinutes(durationMinutes!);
    }
    if (checkIn != null && checkOut != null) {
      return IndonesiaTimeZoneHelper.formatDuration(
        checkOut!.difference(checkIn!),
      );
    }
    return null;
  }

  String? clockInInZone(IndonesiaTimeZone zone) {
    final target = checkIn;
    if (target == null) return null;
    return IndonesiaTimeZoneHelper.formatClockHm(target, zone);
  }

  String? clockOutInZone(IndonesiaTimeZone zone) {
    final target = checkOut;
    if (target == null) return null;
    return IndonesiaTimeZoneHelper.formatClockHm(target, zone);
  }

  PresenceHistory copyWith({
    String? id,
    String? employeeId,
    DateTime? date,
    String? shiftId,
    String? shiftName,
    String? shiftHours,
    DateTime? checkIn,
    DateTime? checkOut,
    double? checkInLat,
    double? checkInLng,
    double? checkOutLat,
    double? checkOutLng,
    int? durationMinutes,
    String? source,
    AttendanceStatus? status,
    String? note,
    IndonesiaTimeZone? recordedTimeZone,
    bool? isToday,
    bool? isOvernight,
  }) {
    return PresenceHistory(
      id: id ?? this.id,
      employeeId: employeeId ?? this.employeeId,
      date: date ?? this.date,
      shiftId: shiftId ?? this.shiftId,
      shiftName: shiftName ?? this.shiftName,
      shiftHours: shiftHours ?? this.shiftHours,
      checkIn: checkIn ?? this.checkIn,
      checkOut: checkOut ?? this.checkOut,
      checkInLat: checkInLat ?? this.checkInLat,
      checkInLng: checkInLng ?? this.checkInLng,
      checkOutLat: checkOutLat ?? this.checkOutLat,
      checkOutLng: checkOutLng ?? this.checkOutLng,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      source: source ?? this.source,
      status: status ?? this.status,
      note: note ?? this.note,
      recordedTimeZone: recordedTimeZone ?? this.recordedTimeZone,
      isToday: isToday ?? this.isToday,
      isOvernight: isOvernight ?? this.isOvernight,
    );
  }

  @override
  List<Object?> get props => [
    id,
    employeeId,
    date,
    shiftId,
    shiftName,
    shiftHours,
    checkIn,
    checkOut,
    checkInLat,
    checkInLng,
    checkOutLat,
    checkOutLng,
    durationMinutes,
    source,
    status,
    note,
    recordedTimeZone,
    isToday,
    isOvernight,
  ];
}
