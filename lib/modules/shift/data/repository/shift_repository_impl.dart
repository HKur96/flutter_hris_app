import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_hris_app/core/config/base_exception.dart';
import 'package:flutter_hris_app/core/config/base_pagination.dart';
import 'package:flutter_hris_app/core/helper/dio_exception_handler.dart';
import 'package:flutter_hris_app/core/helper/dio_helper.dart';
import 'package:flutter_hris_app/modules/shift/data/model/attendance_record_model.dart';
import 'package:flutter_hris_app/modules/shift/data/model/shift_assignment_model.dart';
import 'package:flutter_hris_app/modules/shift/data/model/shift_model.dart';
import 'package:flutter_hris_app/modules/shift/domain/entity/attendance_record.dart';
import 'package:flutter_hris_app/modules/shift/domain/entity/shift.dart';
import 'package:flutter_hris_app/modules/shift/domain/entity/shift_assignment.dart';
import 'package:flutter_hris_app/modules/shift/domain/entity/shift_enums.dart';
import 'package:flutter_hris_app/modules/shift/domain/repository/shift_repository.dart';
import 'package:fpdart/fpdart.dart';

class ShiftRepositoryImpl implements ShiftRepository {
  ShiftRepositoryImpl({DioHelper? dioHelper})
    : _dioHelper = dioHelper ?? DioHelper();

  final DioHelper _dioHelper;

  @visibleForTesting
  static String formatApiDate(DateTime date) {
    final yyyy = date.year.toString().padLeft(4, '0');
    final mm = date.month.toString().padLeft(2, '0');
    final dd = date.day.toString().padLeft(2, '0');
    return '$yyyy-$mm-$dd';
  }

  @visibleForTesting
  static Map<String, dynamic> buildGetShiftsQuery({
    required String keyword,
    required String status,
    required int limit,
    required int offset,
  }) {
    final normalizedStatus = status.trim().toLowerCase();
    final isAllStatus = normalizedStatus.isEmpty || normalizedStatus == 'all';

    return {
      'search': keyword.trim(),
      if (!isAllStatus)
        'is_active':
            normalizedStatus == 'active' || normalizedStatus == 'aktif',
      'limit': limit,
      'offset': offset,
    };
  }

  @visibleForTesting
  static Map<String, dynamic> buildBulkShiftPayload(List<ShiftAssignment> dto) {
    return {
      'assignments': dto
          .map(
            (x) => {
              'employee_id': x.employeeId,
              'shift_id': x.shiftId,
              'work_date': formatApiDate(x.date),
            },
          )
          .toList(),
    };
  }

  @visibleForTesting
  static Map<String, dynamic> buildGetShiftAssignmentsQuery({
    required String? employeeId,
    required String? shiftId,
    required DateTime? startDate,
    required DateTime? endDate,
    required int? limit,
    required int? offset,
  }) {
    final trimmedEmp = employeeId?.trim();
    final trimmedShift = shiftId?.trim();

    return {
      if (trimmedEmp != null && trimmedEmp.isNotEmpty)
        'employee_id': trimmedEmp,
      if (trimmedShift != null && trimmedShift.isNotEmpty)
        'shift_id': trimmedShift,
      if (startDate != null) 'start_date': formatApiDate(startDate),
      if (endDate != null) 'end_date': formatApiDate(endDate),
      'limit': ?limit,
      'offset': ?offset,
    };
  }

  @override
  Future<Either<BaseException, Shift>> createShift(Shift dto) async {
    try {
      final response = await _dioHelper.postRequest(
        '/api/v1/shifts',
        requestBody: dto.toJson(),
      );

      return Right(ShiftModel.fromJson(response.data['data']));
    } on DioException catch (e) {
      return Left(NetworkException(DioExceptionHandler.errorFromDio(e)));
    } catch (e) {
      return Left(DataException(e.toString()));
    }
  }

  @override
  Future<Either<BaseException, BasePagination<Shift>>> getShifts({
    required String keyword,
    required String status,
    required int limit,
    required int offset,
  }) async {
    try {
      final res = await _dioHelper.getRequest(
        '/api/v1/shifts',
        queryParameters: buildGetShiftsQuery(
          keyword: keyword,
          status: status,
          limit: limit,
          offset: offset,
        ),
      );

      final rawList = res.data['data'] as List? ?? const [];
      final data = rawList.map<Shift>((x) => ShiftModel.fromJson(x)).toList();
      final meta = res.data['meta'] as Map<String, dynamic>? ?? const {};

      return Right(
        BasePagination(
          data: data,
          total: (meta['total'] as num?)?.toInt() ?? data.length,
          limit: (meta['limit'] as num?)?.toInt() ?? limit,
          offset: (meta['offset'] as num?)?.toInt() ?? offset,
        ),
      );
    } on DioException catch (e) {
      return Left(NetworkException(DioExceptionHandler.errorFromDio(e)));
    } catch (e) {
      return Left(DataException(e.toString()));
    }
  }

  @override
  Future<Either<BaseException, Shift>> updateShiftById(Shift sh) async {
    try {
      final res = await _dioHelper.putRequest(
        '/api/v1/shifts/${sh.id}',
        requestBody: sh.toJson(),
      );

      return Right(ShiftModel.fromJson(res.data['data']));
    } on DioException catch (e) {
      return Left(NetworkException(DioExceptionHandler.errorFromDio(e)));
    } catch (e) {
      return Left(DataException(e.toString()));
    }
  }

  @override
  Future<Either<BaseException, bool>> bulkShiftAssignment(
    List<ShiftAssignment> dto,
  ) async {
    try {
      final res = await _dioHelper.postRequest(
        '/api/v1/shift-assignments/bulk',
        requestBody: buildBulkShiftPayload(dto),
      );

      return Right(res.data['success'] == true);
    } on DioException catch (e) {
      return Left(NetworkException(DioExceptionHandler.errorFromDio(e)));
    } catch (e) {
      return Left(DataException(e.toString()));
    }
  }

  @override
  Future<Either<BaseException, bool>> deleteShiftAssignmentById(
    ShiftAssignment dto,
  ) async {
    try {
      final res = await _dioHelper.deleteRequest(
        '/api/v1/shift-assignments/${dto.id}',
      );

      return Right(res.data['success'] == true);
    } on DioException catch (e) {
      return Left(NetworkException(DioExceptionHandler.errorFromDio(e)));
    } catch (e) {
      return Left(DataException(e.toString()));
    }
  }

  @override
  Future<Either<BaseException, BasePagination<ShiftAssignment>>>
  getShiftAssignments({
    required String? employeeId,
    required String? shiftId,
    required DateTime? startDate,
    required DateTime? endDate,
    required int? limit,
    required int? offset,
  }) async {
    try {
      final res = await _dioHelper.getRequest(
        '/api/v1/shift-assignments',
        queryParameters: buildGetShiftAssignmentsQuery(
          employeeId: employeeId,
          shiftId: shiftId,
          startDate: startDate,
          endDate: endDate,
          limit: limit,
          offset: offset,
        ),
      );

      final rawList = res.data['data'] as List? ?? const [];
      final data = rawList
          .map<ShiftAssignment>((x) => ShiftAssignmentModel.fromJson(x))
          .toList();
      final meta = res.data['meta'] as Map<String, dynamic>? ?? const {};
      final rawTotal = meta['total'] ?? meta['count'];

      return Right(
        BasePagination(
          data: data,
          total: (rawTotal as num?)?.toInt() ?? data.length,
          limit: (meta['limit'] as num?)?.toInt() ?? (limit ?? 10),
          offset: (meta['offset'] as num?)?.toInt() ?? (offset ?? 0),
        ),
      );
    } on DioException catch (e) {
      return Left(NetworkException(DioExceptionHandler.errorFromDio(e)));
    } catch (e) {
      return Left(DataException(e.toString()));
    }
  }

  @override
  Future<Either<BaseException, bool>> adjustAttendanceRecord(
    AttendanceRecord att,
  ) async {
    try {
      final res = await _dioHelper.postRequest(
        '/api/v1/attendance/${att.id}',
        requestBody: {
          '_method': 'PUT',
          'status': att.status.name.toUpperCase(),
        },
      );

      return Right(res.data['success'] == true);
    } on DioException catch (e) {
      return Left(NetworkException(DioExceptionHandler.errorFromDio(e)));
    } catch (e) {
      return Left(DataException(e.toString()));
    }
  }

  @override
  Future<Either<BaseException, AttendanceRecord>> getAttendanceDetailById(
    AttendanceRecord att,
  ) async {
    try {
      final res = await _dioHelper.getRequest('/api/v1/attendance/${att.id}');

      return Right(AttendanceRecordModel.fromJson(res.data['data']));
    } on DioException catch (e) {
      return Left(NetworkException(DioExceptionHandler.errorFromDio(e)));
    } catch (e) {
      return Left(DataException(e.toString()));
    }
  }

  @override
  Future<Either<BaseException, BasePagination<AttendanceRecord>>>
  getAttendanceRecords({
    required String? employeeId,
    required AttendanceStatus? status,
    required DateTime? startDate,
    required DateTime? endDate,
    required int? limit,
    required int? offset,
  }) async {
    try {
      final res = await _dioHelper.getRequest(
        '/api/v1/attendance',
        queryParameters: {
          'employee_id': ?employeeId,
          if (status != null) 'status': status.name.toUpperCase(),
          if (startDate != null) 'start_date': formatApiDate(startDate),
          if (endDate != null) 'end_date': formatApiDate(endDate),
          'limit': ?limit,
          'offset': ?offset,
        },
      );

      final rawList = res.data['data'] as List? ?? const [];
      final data = rawList
          .map<AttendanceRecord>((x) => AttendanceRecordModel.fromJson(x))
          .toList();
      final meta = res.data['meta'] as Map<String, dynamic>? ?? const {};
      final rawTotal = meta['total'] ?? meta['count'];

      return Right(
        BasePagination(
          data: data,
          total: (rawTotal as num?)?.toInt() ?? data.length,
          limit: (meta['limit'] as num?)?.toInt() ?? (limit ?? 10),
          offset: (meta['offset'] as num?)?.toInt() ?? (offset ?? 0),
        ),
      );
    } on DioException catch (e) {
      return Left(NetworkException(DioExceptionHandler.errorFromDio(e)));
    } catch (e) {
      return Left(DataException(e.toString()));
    }
  }
}
