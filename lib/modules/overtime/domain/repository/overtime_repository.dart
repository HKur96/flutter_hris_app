import 'package:flutter_hris_app/core/config/base_exception.dart';
import 'package:flutter_hris_app/core/config/base_pagination.dart';
import 'package:flutter_hris_app/modules/overtime/domain/entity/overtime_enums.dart';
import 'package:flutter_hris_app/modules/overtime/domain/entity/overtime_request.dart';
import 'package:fpdart/fpdart.dart';

abstract class OvertimeRepository {
  Future<Either<BaseException, BasePagination<OvertimeRequest>>>
  getOvertimeRequests({
    required String? employeeId,
    required OvertimeStatus? status,
    required DateTime? startDate,
    required DateTime? endDate,
    required int limit,
    required int offset,
  });

  Future<Either<BaseException, OvertimeRequest>> getOvertimeDetail(String id);

  Future<Either<BaseException, OvertimeRequest>> createOvertimeRequest(
    OvertimeRequestDraft draft,
  );

  Future<Either<BaseException, OvertimeRequest>> approveOvertimeRequest(
    String id,
  );

  Future<Either<BaseException, OvertimeRequest>> rejectOvertimeRequest({
    required String id,
    required String reason,
  });

  Future<Either<BaseException, OvertimeRequest>> cancelOvertimeRequest(
    String id,
  );
}
