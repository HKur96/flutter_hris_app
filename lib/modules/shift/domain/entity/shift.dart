import 'dart:math' as math;

import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

/// Entitas Master Shift beserta kalkulasi durasi kotor, durasi kerja bersih, dan deteksi lintas hari.
class Shift extends Equatable {
  final String id;
  final String name;
  final TimeOfDay startTime;
  final TimeOfDay endTime;
  final int breakMinutes;
  final int lateToleranceMinutes;
  final bool isActive;

  const Shift({
    required this.id,
    required this.name,
    required this.startTime,
    required this.endTime,
    required this.breakMinutes,
    required this.lateToleranceMinutes,
    this.isActive = true,
  });

  int get _startTotalMinutes => startTime.hour * 60 + startTime.minute;
  int get _endTotalMinutes => endTime.hour * 60 + endTime.minute;

  /// Bernilai `true` apabila jam pulang lebih awal dari jam masuk (melewati tengah malam).
  bool get isOvernight => _endTotalMinutes < _startTotalMinutes;

  int get grossMinutes {
    final end = isOvernight ? _endTotalMinutes + 24 * 60 : _endTotalMinutes;
    return math.max(0, end - _startTotalMinutes);
  }

  int get netMinutes => math.max(0, grossMinutes - breakMinutes);

  String get startLabel => formatTimeOfDay(startTime);
  String get endLabel => formatTimeOfDay(endTime);
  String get timeRangeLabel => '$startLabel – $endLabel';
  String get compactRangeLabel => '$startLabel–$endLabel';

  String get netHoursLabel => '${(netMinutes / 60).toStringAsFixed(1)} jam';

  String get liveSummaryText {
    final grossHrs = _formatHoursSummary(grossMinutes);
    final netHrs = _formatHoursSummary(netMinutes);
    return 'Durasi Kotor: $grossHrs jam · Durasi Kerja Bersih: $netHrs jam';
  }

  static String formatTimeOfDay(TimeOfDay? time) {
    if (time == null) return '';
    
    final hh = time.hour.toString().padLeft(2, '0');
    final mm = time.minute.toString().padLeft(2, '0');
    return '$hh:$mm';
  }

  static String _formatHoursSummary(int minutes) {
    final hours = minutes / 60;
    return minutes % 60 == 0
        ? hours.toStringAsFixed(0)
        : hours.toStringAsFixed(1);
  }

  Shift copyWith({
    String? id,
    String? name,
    TimeOfDay? startTime,
    TimeOfDay? endTime,
    int? breakMinutes,
    int? lateToleranceMinutes,
    bool? isActive,
  }) {
    return Shift(
      id: id ?? this.id,
      name: name ?? this.name,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      breakMinutes: breakMinutes ?? this.breakMinutes,
      lateToleranceMinutes: lateToleranceMinutes ?? this.lateToleranceMinutes,
      isActive: isActive ?? this.isActive,
    );
  }

  Map<String, dynamic> toJson() => {
    'name': name,
    'start_time': formatTimeOfDay(startTime),
    'end_time': formatTimeOfDay(endTime),
    'break_minutes': breakMinutes,
    'late_tolerance_minutes': lateToleranceMinutes,
    'is_active': isActive,
  };

  @override
  List<Object?> get props => [
    id,
    name,
    startTime,
    endTime,
    breakMinutes,
    lateToleranceMinutes,
    isActive,
  ];
}
