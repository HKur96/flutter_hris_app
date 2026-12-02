import 'package:flutter_hris_app/modules/auth/domain/entity/setup_status.dart';
import 'package:fpdart/fpdart.dart';
import 'package:flutter_hris_app/core/config/base_exception.dart';

import '../entity/user.dart';

abstract class AuthRepository {
  Future<Either<BaseException, SetupStatus>> checkSetupStatus();

  Future<Either<BaseException, User>> loginUser(String email, String password);

  Future<Either<BaseException, String>> updateStoreSettings(
    String storeName, {
    bool? isShift,
  });

  Future<Either<BaseException, bool>> changePassword({
    required String oldPassword,
    required String newPassword,
  });

  Future<Either<BaseException, User>> getMe();

  Future<Either<BaseException, User>> setupInitialOwner(
    String email,
    String password,
  );

  Future<Either<BaseException, User>> initStoreSetup({
    required String storeName,
    required bool isShift,
    required String industry,
    required String defaultStartTime,
    required String defaultEndTime,
    required int breakTimeMinutes
  });
}
