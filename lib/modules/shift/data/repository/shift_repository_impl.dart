import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_hris_app/core/config/base_exception.dart';
import 'package:flutter_hris_app/core/config/base_pagination.dart';
import 'package:flutter_hris_app/core/helper/dio_exception_handler.dart';
import 'package:flutter_hris_app/core/helper/dio_helper.dart';
import 'package:flutter_hris_app/modules/shift/data/model/shift_model.dart';
import 'package:flutter_hris_app/modules/shift/domain/entity/shift.dart';
import 'package:flutter_hris_app/modules/shift/domain/repository/shift_repository.dart';
import 'package:fpdart/fpdart.dart';

class ShiftRepositoryImpl implements ShiftRepository {
  ShiftRepositoryImpl({DioHelper? dioHelper})
    : _dioHelper = dioHelper ?? DioHelper();

  final DioHelper _dioHelper;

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
}
