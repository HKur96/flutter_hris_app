import 'package:flutter_hris_app/core/config/base_exception.dart';
import 'package:flutter_hris_app/core/config/base_pagination.dart';
import 'package:flutter_hris_app/core/config/enum.dart';
import 'package:flutter_hris_app/modules/presence/domain/entity/presence_history.dart';
import 'package:flutter_hris_app/modules/shift/domain/entity/shift_assignment.dart';
import 'package:fpdart/fpdart.dart';

abstract class PresenceRepository {
  Future<Either<BaseException, PresenceHistory>> getTodayAttendance(DateTime workDate);

  Future<Either<BaseException, ShiftAssignment>> getTodayShiftAssignment(DateTime workDate);

  Future<Either<BaseException, BasePagination<PresenceHistory>>>
  getPresenceHistory({
    required String? employeeId,
    required String? shiftId,
    required PresenceHistoryStatus? status,
    required DateTime? startDate,
    required DateTime? endDate,
    required int limit,
    required int offset,
  });

  Future<Either<BaseException, PresenceHistory>> getPresenceDetailById(
    String id,
  );

  Future<Either<BaseException, PresenceHistory>> checkIn({
    required double lat,
    required double long,
    required bool isMockLocation,
    bool rejectMock = false,
    required String? notes,
  });

  Future<Either<BaseException, PresenceHistory>> checkout({
    required double lat,
    required double long,
    required bool isMockLocation,
    bool rejectMock = false,
    required String? notes,
  });

  Future<Either<BaseException, PresenceHistory>> manualAttendanceCreation({
    required String employeeId,
    required DateTime workDate,
    required String? shiftId,
    required PresenceHistoryStatus status,
    required String? notes,
  });

  Future<Either<BaseException, PresenceHistory>> adjustAttendanceRecord({
    PresenceHistoryStatus? status,
    String? notes,
  });

  Future<Either<BaseException, BasePagination<ShiftAssignment>>>
  getShiftAssignment({
    required String employeeId,
    required DateTime startDate,
    required DateTime endDate,
    required int limit,
    required int offset,
  });
}
