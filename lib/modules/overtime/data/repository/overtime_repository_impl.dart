
import 'package:dio/dio.dart';
import 'package:flutter_hris_app/core/config/base_exception.dart';
import 'package:flutter_hris_app/core/config/base_pagination.dart';
import 'package:flutter_hris_app/core/helper/dio_exception_handler.dart';
import 'package:flutter_hris_app/core/helper/dio_helper.dart';
import 'package:flutter_hris_app/modules/overtime/data/model/overtime_request_model.dart';
import 'package:flutter_hris_app/modules/overtime/domain/entity/overtime_enums.dart';
import 'package:flutter_hris_app/modules/overtime/domain/entity/overtime_request.dart';
import 'package:flutter_hris_app/modules/overtime/domain/repository/overtime_repository.dart';
import 'package:fpdart/fpdart.dart';

class OvertimeRepositoryImpl implements OvertimeRepository {
  OvertimeRepositoryImpl({DioHelper? dioHelper})
    : _dioHelper = dioHelper ?? DioHelper();

  final DioHelper _dioHelper;

  static const _basePath = '/api/v1/overtime-requests';

  static String _formatDate(DateTime date) {
    final year = date.year.toString().padLeft(4, '0');
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');

    return '$year-$month-$day';
  }

  static int _metaInt(
    Map<String, dynamic> meta,
    String key, [
    int fallback = 0,
  ]) {
    final value = meta[key];
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '') ?? fallback;
  }

  static BasePagination<T> _pagination<T>(
    Response response,
    List<T> data,
  ) {
    final meta = (response.data['meta'] as Map?)
            ?.cast<String, dynamic>() ??
        <String, dynamic>{};

    final limit = _metaInt(meta, 'limit', 50);
    final offset = _metaInt(meta, 'offset');
    final total = _metaInt(meta, 'total');

    final page = _metaInt(
      meta,
      'page',
      limit > 0 ? (offset ~/ limit) + 1 : 1,
    );

    final totalPages = _metaInt(
      meta,
      'total_pages',
      limit > 0 ? (total / limit).ceil() : 0,
    );

    return BasePagination<T>(
      data: data,
      total: total,
      limit: limit,
      currentPage: page,
      totalPage: totalPages,
      count: _metaInt(meta, 'count', data.length),
    );
  }

  static OvertimeRequest _parseRequest(Response response) {
    final data = response.data['data'];

    if (data is! Map) {
      throw const FormatException(
        'Invalid overtime response data.',
      );
    }

    return OvertimeRequestModel.fromJson(
      data.cast<String, dynamic>(),
    );
  }

  @override
  Future<Either<BaseException, BasePagination<OvertimeRequest>>>
  getOvertimeRequests({
    required String? employeeId,
    required OvertimeStatus? status,
    required DateTime? startDate,
    required DateTime? endDate,
    required int limit,
    required int offset,
  }) async {
    try {
      final response = await _dioHelper.getRequest(
        _basePath,
        queryParameters: {
          if (employeeId != null && employeeId.trim().isNotEmpty)
            'employee_id': employeeId.trim(),
          if (status != null) 'status': status.value,
          if (startDate != null)
            'start_date': _formatDate(startDate),
          if (endDate != null)
            'end_date': _formatDate(endDate),
          'limit': limit,
          'offset': offset,
        },
      );

      final rawList = response.data['data'] as List? ?? const [];

      final data = rawList
          .map<OvertimeRequest>(
            (item) => OvertimeRequestModel.fromJson(
              (item as Map).cast<String, dynamic>(),
            ),
          )
          .toList();

      return Right(_pagination(response, data));
    } on DioException catch (e) {
      return Left(
        NetworkException(DioExceptionHandler.errorFromDio(e)),
      );
    } catch (e) {
      return Left(DataException(e.toString()));
    }
  }

  @override
  Future<Either<BaseException, OvertimeRequest>> getOvertimeDetail(
    String id,
  ) async {
    try {
      final response = await _dioHelper.getRequest(
        '$_basePath/$id',
      );

      return Right(_parseRequest(response));
    } on DioException catch (e) {
      return Left(
        NetworkException(DioExceptionHandler.errorFromDio(e)),
      );
    } catch (e) {
      return Left(DataException(e.toString()));
    }
  }

  @override
  Future<Either<BaseException, OvertimeRequest>> createOvertimeRequest(
    OvertimeRequestDraft draft,
  ) async {
    try {
      final response = await _dioHelper.postRequest(
        _basePath,
        requestBody: OvertimeRequestModel.draftToJson(draft),
      );

      return Right(_parseRequest(response));
    } on DioException catch (e) {
      return Left(
        NetworkException(DioExceptionHandler.errorFromDio(e)),
      );
    } catch (e) {
      return Left(DataException(e.toString()));
    }
  }

  @override
  Future<Either<BaseException, OvertimeRequest>> approveOvertimeRequest(
    String id,
  ) async {
    try {
      final response = await _dioHelper.postRequest(
        '$_basePath/$id/approve',
      );

      return Right(_parseRequest(response));
    } on DioException catch (e) {
      return Left(
        NetworkException(DioExceptionHandler.errorFromDio(e)),
      );
    } catch (e) {
      return Left(DataException(e.toString()));
    }
  }

  @override
  Future<Either<BaseException, OvertimeRequest>> rejectOvertimeRequest({
    required String id,
    required String reason,
  }) async {
    try {
      final response = await _dioHelper.postRequest(
        '$_basePath/$id/reject',
        requestBody: {
          'reason': reason.trim(),
        },
      );

      return Right(_parseRequest(response));
    } on DioException catch (e) {
      return Left(
        NetworkException(DioExceptionHandler.errorFromDio(e)),
      );
    } catch (e) {
      return Left(DataException(e.toString()));
    }
  }

  @override
  Future<Either<BaseException, OvertimeRequest>> cancelOvertimeRequest(
    String id,
  ) async {
    try {
      final response = await _dioHelper.postRequest(
        '$_basePath/$id/cancel',
      );

      return Right(_parseRequest(response));
    } on DioException catch (e) {
      return Left(
        NetworkException(DioExceptionHandler.errorFromDio(e)),
      );
    } catch (e) {
      return Left(DataException(e.toString()));
    }
  }
}
