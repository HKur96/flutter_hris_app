import 'package:dio/dio.dart';
import 'package:flutter_hris_app/core/config/base_exception.dart';
import 'package:flutter_hris_app/core/config/base_pagination.dart';
import 'package:flutter_hris_app/core/config/enum.dart';
import 'package:flutter_hris_app/core/helper/dio_exception_handler.dart';
import 'package:flutter_hris_app/core/helper/dio_helper.dart';
import 'package:flutter_hris_app/core/utils/date_formatter.dart';
import 'package:flutter_hris_app/modules/presence/data/model/presence_history_model.dart';
import 'package:flutter_hris_app/modules/presence/domain/entity/presence_history.dart';
import 'package:flutter_hris_app/modules/presence/domain/repository/presence_repository.dart';
import 'package:flutter_hris_app/modules/shift/data/model/shift_assignment_model.dart';
import 'package:flutter_hris_app/modules/shift/domain/entity/shift_assignment.dart';
import 'package:fpdart/fpdart.dart';

class PresenceRepositoryImpl implements PresenceRepository {
  PresenceRepositoryImpl({DioHelper? dioHelper})
    : _dioHelper = dioHelper ?? DioHelper();

  final DioHelper _dioHelper;

  @override
  Future<Either<BaseException, BasePagination<PresenceHistory>>>
  getPresenceHistory({
    required String? employeeId,
    required String? shiftId,
    required PresenceHistoryStatus? status,
    required DateTime? startDate,
    required DateTime? endDate,
    required int limit,
    required int offset,
  }) async {
    try {
      final res = await _dioHelper.getRequest(
        '/api/v1/attendance',
        queryParameters: {
          'employee_id': ?employeeId,
          'shift_id': ?shiftId,
          'status': ?status?.name.toUpperCase(),
          if (startDate != null)
            'start_date': DateFormatter.dateTimeToString(
              startDate,
              'yyyy-MM-dd',
            ),
          if (endDate != null)
            'end_date': DateFormatter.dateTimeToString(endDate, 'yyyy-MM-dd'),
          'limit': limit,
          'offset': offset,
        },
      );

      final rawList = res.data['data'] as List? ?? const [];
      final data = rawList
          .map<PresenceHistory>((x) => PresenceHistoryModel.fromJson(x))
          .toList();

      return Right(
        BasePagination(
          data: data,
          total: res.data['meta']['total'],
          limit: res.data['meta']['limit'],
          currentPage: res.data['meta']['page'],
          totalPage: res.data['meta']['total_pages'],
          count: res.data['meta']['count'],
        ),
      );
    } on DioException catch (e) {
      return Left(NetworkException(DioExceptionHandler.errorFromDio(e)));
    } catch (e) {
      return Left(DataException(e.toString()));
    }
  }

  @override
  Future<Either<BaseException, PresenceHistory>> adjustAttendanceRecord({
    PresenceHistoryStatus? status,
    String? notes,
  }) {
    // TODO: implement adjustAttendanceRecord
    throw UnimplementedError();
  }

  @override
  Future<Either<BaseException, PresenceHistory>> checkIn({
    required double lat,
    required double long,
    required bool isMockLocation,
    bool rejectMock = false,
    required String? notes,
  }) async {
    try {
      final res = await _dioHelper.postRequest(
        '/api/v1/attendance/check-in',
        requestBody: {
          'check_in_lat': lat,
          'check_in_lng': long,
          'is_mock_location': isMockLocation,
          'reject_mock': rejectMock,
          'check_in_note': ?notes,
        },
      );
      return Right(PresenceHistoryModel.fromJson(res.data['data']));
    } on DioException catch (e) {
      return Left(NetworkException(DioExceptionHandler.errorFromDio(e)));
    } catch (e) {
      return Left(DataException(e.toString()));
    }
  }

  @override
  Future<Either<BaseException, PresenceHistory>> checkout({
    required double lat,
    required double long,
    required bool isMockLocation,
    bool rejectMock = false,
    required String? notes,
  }) async {
    try {
      final res = await _dioHelper.postRequest(
        '/api/v1/attendance/check-out',
        requestBody: {
          'check_out_lat': lat,
          'check_out_lng': long,
          'is_mock_location': isMockLocation,
          'reject_mock': rejectMock,
          'check_out_note': ?notes,
        },
      );
      return Right(PresenceHistoryModel.fromJson(res.data['data']));
    } on DioException catch (e) {
      return Left(NetworkException(DioExceptionHandler.errorFromDio(e)));
    } catch (e) {
      return Left(DataException(e.toString()));
    }
  }

  @override
  Future<Either<BaseException, PresenceHistory>> getPresenceDetailById(
    String id,
  ) async {
    try {
      final res = await _dioHelper.getRequest('/api/v1/attendance/$id');
      return Right(PresenceHistoryModel.fromJson(res.data['data']));
    } on DioException catch (e) {
      return Left(NetworkException(DioExceptionHandler.errorFromDio(e)));
    } catch (e) {
      return Left(DataException(e.toString()));
    }
  }

  @override
  Future<Either<BaseException, PresenceHistory>> manualAttendanceCreation({
    required String employeeId,
    required DateTime workDate,
    required String? shiftId,
    required PresenceHistoryStatus status,
    required String? notes,
  }) async {
    try {
      final res = await _dioHelper.postRequest(
        '/api/v1/attendance',
        requestBody: {
          "employee_id": employeeId,
          "work_date": DateFormatter.dateTimeToString(workDate, 'yyyy-MM-dd'),
          "shift_id": shiftId,
          "status": status.name.toUpperCase(),
          "notes": notes,
        },
      );
      return Right(PresenceHistoryModel.fromJson(res.data['data']));
    } on DioException catch (e) {
      return Left(NetworkException(DioExceptionHandler.errorFromDio(e)));
    } catch (e) {
      return Left(DataException(e.toString()));
    }
  }

  @override
  Future<Either<BaseException, BasePagination<ShiftAssignment>>>
  getShiftAssignment({
    required String employeeId,
    required DateTime startDate,
    required DateTime endDate,
    required int limit,
    required int offset,
  }) async {
    try {
      final res = await _dioHelper.getRequest(
        '/api/v1/shift-assignments',
        queryParameters: {
          'employee_id': employeeId,
          'start_date': DateFormatter.dateTimeToString(startDate, 'yyyy-MM-dd'),
          'end_date': DateFormatter.dateTimeToString(endDate, 'yyyy-MM-dd'),
          'limit': limit,
          'offset': offset,
        },
      );

      final data = res.data['data'] as List<dynamic>;
      return Right(
        BasePagination(
          data: data.map((e) => ShiftAssignmentModel.fromJson(e)).toList(),
          total: res.data['meta']['total'],
          limit: res.data['meta']['limit'],
          currentPage: res.data['meta']['page'],
          totalPage: res.data['meta']['total_pages'],
          count: res.data['meta']['count'],
        ),
      );
    } on DioException catch (e) {
      return Left(NetworkException(DioExceptionHandler.errorFromDio(e)));
    } catch (e) {
      return Left(DataException(e.toString()));
    }
  }

  @override
  Future<Either<BaseException, PresenceHistory>> getTodayAttendance(DateTime workDate) async {
    try {
      final res = await _dioHelper.getRequest(
        '/api/v1/attendance/today',
        queryParameters: {
          'date': DateFormatter.dateTimeToString(workDate, 'yyyy-MM-dd'),
        },
      );
      return Right(PresenceHistoryModel.fromJson(res.data['data']));
    } on DioException catch (e) {
      return Left(NetworkException(DioExceptionHandler.errorFromDio(e)));
    } catch (e) {
      return Left(DataException(e.toString()));
    }
  }

  @override
  Future<Either<BaseException, ShiftAssignment>> getTodayShiftAssignment(DateTime workDate) async {
    try {
      final res = await _dioHelper.getRequest(
        '/api/v1/shift-assignments/today',
        queryParameters: {
          'date': DateFormatter.dateTimeToString(workDate, 'yyyy-MM-dd'),
        },
      );
      return Right(ShiftAssignmentModel.fromJson(res.data['data']));
    } on DioException catch (e) {
      return Left(NetworkException(DioExceptionHandler.errorFromDio(e)));
    } catch (e) {
      return Left(DataException(e.toString()));
    }
  }
}
