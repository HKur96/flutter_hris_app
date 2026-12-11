import 'package:flutter_hris_app/core/config/base_exception.dart';
import 'package:flutter_hris_app/core/config/base_pagination.dart';
import 'package:flutter_hris_app/modules/piece_rate/domain/entity/piece_rate_enums.dart';
import 'package:flutter_hris_app/modules/piece_rate/domain/entity/piece_rate_entry.dart';
import 'package:flutter_hris_app/modules/piece_rate/domain/entity/piece_rate_item.dart';
import 'package:fpdart/fpdart.dart';

abstract class PieceRateRepository {
  Future<Either<BaseException, BasePagination<PieceRateItem>>> getItems({
    required String search,
    required bool? isActive,
    required int page,
    required int limit,
  });

  Future<Either<BaseException, PieceRateItem>> createItem(PieceRateItem item);

  Future<Either<BaseException, PieceRateItem>> updateItem(PieceRateItem item);

  Future<Either<BaseException, String>> deleteItem(String id);

  Future<Either<BaseException, PieceRateEntryPage>> getEntries({
    required String? employeeId,
    required String? itemId,
    required DateTime? startDate,
    required DateTime? endDate,
    required String search,
    required int page,
    required int limit,
  });

  Future<Either<BaseException, PieceRateEntry>> createEntry(
    BulkEntryDraft draft,
  );

  Future<Either<BaseException, int>> bulkCreateEntries(
    List<BulkEntryDraft> drafts,
  );

  Future<Either<BaseException, PieceRateEntry>> updateEntry(
    String id,
    BulkEntryDraft draft,
  );

  Future<Either<BaseException, String>> deleteEntry(String id);
}
