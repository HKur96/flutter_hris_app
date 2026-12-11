import 'package:flutter_hris_app/core/config/base_exception.dart';
import 'package:flutter_hris_app/core/config/base_pagination.dart';
import 'package:flutter_hris_app/modules/shift/domain/entity/attendance_record.dart';
import 'package:flutter_hris_app/modules/shift/domain/entity/shift.dart';
import 'package:flutter_hris_app/modules/shift/domain/entity/shift_assignment.dart';
import 'package:flutter_hris_app/modules/shift/domain/entity/shift_enums.dart';
import 'package:fpdart/fpdart.dart';

abstract class ShiftRepository {
  // SHIFTS
  Future<Either<BaseException, BasePagination<Shift>>> getShifts({
    required String keyword,
    required String status,
    required int limit,
    required int offset,
  });

  Future<Either<BaseException, Shift>> createShift(Shift dto);

  Future<Either<BaseException, Shift>> updateShiftById(Shift sh);

  // SHIFT ASSIGNMENT
  Future<Either<BaseException, BasePagination<ShiftAssignment>>>
  getShiftAssignments({
    required String? keyword,
    required String? employeeId,
    required String? shiftId,
    required DateTime? startDate,
    required DateTime? endDate,
    required int? limit,
    required int? offset,
  });

  Future<Either<BaseException, bool>> bulkShiftAssignment(
    List<ShiftAssignment> dto,
  );

  Future<Either<BaseException, bool>> deleteShiftAssignmentById(
    ShiftAssignment dto,
  );

  // ATTENDANCE RECORD
  Future<Either<BaseException, BasePagination<AttendanceRecord>>> getAttendanceRecords({
    required String? employeeId,
    required AttendanceStatus? status,
    required String? keyword,
    required DateTime? startDate,
    required DateTime? endDate,
    required int? limit,
    required int? offset,
  });

  Future<Either<BaseException, AttendanceRecord>> getAttendanceDetailById(
    AttendanceRecord att,
  );

  Future<Either<BaseException, bool>> adjustAttendanceRecord(
    AttendanceRecord att,
  );
}
