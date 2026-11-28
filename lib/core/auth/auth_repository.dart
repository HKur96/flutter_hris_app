import 'package:fpdart/fpdart.dart';
import 'package:flutter_hris_app/core/config/base_exception.dart';
import 'user.dart';

abstract class AuthRepository {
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
}

