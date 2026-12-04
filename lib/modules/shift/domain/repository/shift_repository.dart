import 'package:flutter_hris_app/core/config/base_exception.dart';
import 'package:flutter_hris_app/core/config/base_pagination.dart';
import 'package:flutter_hris_app/modules/shift/domain/entity/shift.dart';
import 'package:fpdart/fpdart.dart';

abstract class ShiftRepository {
  Future<Either<BaseException, BasePagination<Shift>>> getShifts({
    required String keyword,
    required String status,
    required int limit,
    required int offset,
  });

  Future<Either<BaseException, Shift>> createShift(Shift dto);

  Future<Either<BaseException, Shift>> updateShiftById(Shift sh);
}
