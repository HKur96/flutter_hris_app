import 'package:dio/dio.dart';
import 'package:flutter_hris_app/core/config/base_exception.dart';
import 'package:flutter_hris_app/core/config/base_pagination.dart';
import 'package:flutter_hris_app/core/helper/dio_exception_handler.dart';
import 'package:flutter_hris_app/core/helper/dio_helper.dart';
import 'package:flutter_hris_app/core/utils/date_formatter.dart';
import 'package:flutter_hris_app/modules/piece_rate/data/model/piece_rate_entry_model.dart';
import 'package:flutter_hris_app/modules/piece_rate/data/model/piece_rate_item_model.dart';
import 'package:flutter_hris_app/modules/piece_rate/domain/entity/piece_rate_enums.dart';
import 'package:flutter_hris_app/modules/piece_rate/domain/entity/piece_rate_entry.dart';
import 'package:flutter_hris_app/modules/piece_rate/domain/entity/piece_rate_item.dart';
import 'package:flutter_hris_app/modules/piece_rate/domain/repository/piece_rate_repository.dart';
import 'package:fpdart/fpdart.dart';

class PieceRateRepositoryImpl implements PieceRateRepository {
  PieceRateRepositoryImpl({DioHelper? dioHelper})
    : _dioHelper = dioHelper ?? DioHelper();

  final DioHelper _dioHelper;

  static const _itemsPath = '/api/v1/piece-rate-items';
  static const _entriesPath = '/api/v1/piece-rate-entries';

  BasePagination<T> _pagination<T>(Response res, List<T> data) {
    final meta = (res.data['meta'] as Map?)?.cast<String, dynamic>() ?? {};
    num metaNum(String key, [num fallback = 0]) =>
        meta[key] is num ? meta[key] as num : fallback;
    return BasePagination<T>(
      data: data,
      total: metaNum('total').toInt(),
      limit: metaNum('limit').toInt(),
      currentPage: metaNum('page', 1).toInt(),
      totalPage: metaNum('total_pages').toInt(),
      count: metaNum('count', data.length).toInt(),
    );
  }

  @override
  Future<Either<BaseException, BasePagination<PieceRateItem>>> getItems({
    required String search,
    required bool? isActive,
    required int page,
    required int limit,
  }) async {
    try {
      final res = await _dioHelper.getRequest(
        _itemsPath,
        queryParameters: {
          if (search.trim().isNotEmpty) 'search': search.trim(),
          if (isActive != null) 'is_active': isActive.toString(),
          'page': page,
          'limit': limit,
        },
      );
      final rawList = res.data['data'] as List? ?? const [];
      final data = rawList
          .map<PieceRateItem>((x) => PieceRateItemModel.fromJson(x))
          .toList();
      return Right(_pagination(res, data));
    } on DioException catch (e) {
      return Left(NetworkException(DioExceptionHandler.errorFromDio(e)));
    } catch (e) {
      return Left(DataException(e.toString()));
    }
  }

  @override
  Future<Either<BaseException, PieceRateItem>> createItem(
    PieceRateItem item,
  ) async {
    try {
      final res = await _dioHelper.postRequest(
        _itemsPath,
        requestBody: PieceRateItemModel(
          id: item.id,
          code: item.code,
          name: item.name,
          description: item.description,
          rate: item.rate,
          unit: item.unit,
          image: item.image,
          isActive: item.isActive,
        ).toJson(),
      );
      return Right(PieceRateItemModel.fromJson(res.data['data']));
    } on DioException catch (e) {
      return Left(NetworkException(DioExceptionHandler.errorFromDio(e)));
    } catch (e) {
      return Left(DataException(e.toString()));
    }
  }

  @override
  Future<Either<BaseException, PieceRateItem>> updateItem(
    PieceRateItem item,
  ) async {
    try {
      final res = await _dioHelper.putRequest(
        '$_itemsPath/${item.id}',
        requestBody: PieceRateItemModel(
          id: item.id,
          code: item.code,
          name: item.name,
          description: item.description,
          rate: item.rate,
          unit: item.unit,
          image: item.image,
          isActive: item.isActive,
        ).toJson(),
      );
      return Right(PieceRateItemModel.fromJson(res.data['data']));
    } on DioException catch (e) {
      return Left(NetworkException(DioExceptionHandler.errorFromDio(e)));
    } catch (e) {
      return Left(DataException(e.toString()));
    }
  }

  @override
  Future<Either<BaseException, String>> deleteItem(String id) async {
    try {
      final res = await _dioHelper.deleteRequest('$_itemsPath/$id');
      final data = res.data['data'] as Map?;
      return Right(data?['id']?.toString() ?? id);
    } on DioException catch (e) {
      return Left(NetworkException(DioExceptionHandler.errorFromDio(e)));
    } catch (e) {
      return Left(DataException(e.toString()));
    }
  }

  @override
  Future<Either<BaseException, PieceRateEntryPage>> getEntries({
    required String? employeeId,
    required String? itemId,
    required DateTime? startDate,
    required DateTime? endDate,
    required String search,
    required int page,
    required int limit,
  }) async {
    try {
      final res = await _dioHelper.getRequest(
        _entriesPath,
        queryParameters: {
          'employee_id': ?employeeId,
          'item_id': ?itemId,
          if (startDate != null)
            'start_date': DateFormatter.dateTimeToString(
              startDate,
              'yyyy-MM-dd',
            ),
          if (endDate != null)
            'end_date': DateFormatter.dateTimeToString(endDate, 'yyyy-MM-dd'),
          if (search.trim().isNotEmpty) 'search': search.trim(),
          'page': page,
          'limit': limit,
        },
      );
      final rawList = res.data['data'] as List? ?? const [];
      final data = rawList
          .map<PieceRateEntry>((x) => PieceRateEntryModel.fromJson(x))
          .toList();
      final meta = (res.data['meta'] as Map?)?.cast<String, dynamic>() ?? {};
      double metaDouble(String key) {
        final v = meta[key];
        return v is num ? v.toDouble() : double.tryParse('$v') ?? 0;
      }

      return Right(
        PieceRateEntryPage(
          pagination: _pagination(res, data),
          totalQuantity: metaDouble('total_quantity'),
          totalAmount: metaDouble('total_amount'),
        ),
      );
    } on DioException catch (e) {
      return Left(NetworkException(DioExceptionHandler.errorFromDio(e)));
    } catch (e) {
      return Left(DataException(e.toString()));
    }
  }

  @override
  Future<Either<BaseException, PieceRateEntry>> createEntry(
    BulkEntryDraft draft,
  ) async {
    try {
      final res = await _dioHelper.postRequest(
        _entriesPath,
        requestBody: PieceRateEntryModel.draftToJson(draft),
      );
      return Right(PieceRateEntryModel.fromJson(res.data['data']));
    } on DioException catch (e) {
      return Left(NetworkException(DioExceptionHandler.errorFromDio(e)));
    } catch (e) {
      return Left(DataException(e.toString()));
    }
  }

  @override
  Future<Either<BaseException, int>> bulkCreateEntries(
    List<BulkEntryDraft> drafts,
  ) async {
    try {
      final res = await _dioHelper.postRequest(
        '$_entriesPath/bulk',
        requestBody: {
          'entries': drafts.map(PieceRateEntryModel.draftToJson).toList(),
        },
      );
      final data = res.data['data'] as Map?;
      final count = data?['count'];
      return Right(count is num ? count.toInt() : drafts.length);
    } on DioException catch (e) {
      return Left(NetworkException(DioExceptionHandler.errorFromDio(e)));
    } catch (e) {
      return Left(DataException(e.toString()));
    }
  }

  @override
  Future<Either<BaseException, PieceRateEntry>> updateEntry(
    String id,
    BulkEntryDraft draft,
  ) async {
    try {
      final res = await _dioHelper.putRequest(
        '$_entriesPath/$id',
        requestBody: PieceRateEntryModel.draftToJson(draft),
      );
      return Right(PieceRateEntryModel.fromJson(res.data['data']));
    } on DioException catch (e) {
      return Left(NetworkException(DioExceptionHandler.errorFromDio(e)));
    } catch (e) {
      return Left(DataException(e.toString()));
    }
  }

  @override
  Future<Either<BaseException, String>> deleteEntry(String id) async {
    try {
      final res = await _dioHelper.deleteRequest('$_entriesPath/$id');
      final data = res.data['data'] as Map?;
      return Right(data?['id']?.toString() ?? id);
    } on DioException catch (e) {
      return Left(NetworkException(DioExceptionHandler.errorFromDio(e)));
    } catch (e) {
      return Left(DataException(e.toString()));
    }
  }
}
