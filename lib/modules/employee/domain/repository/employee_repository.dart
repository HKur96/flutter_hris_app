import 'package:flutter_hris_app/core/config/base_exception.dart';
import 'package:flutter_hris_app/core/config/base_pagination.dart';
import 'package:flutter_hris_app/core/config/enum.dart';
import 'package:flutter_hris_app/modules/employee/domain/entity/employee.dart';
import 'package:flutter_hris_app/modules/employee/domain/entity/employee_record.dart';
import 'package:flutter_hris_app/modules/employee/domain/entity/employee_user.dart';
import 'package:fpdart/fpdart.dart';

abstract class EmployeeRepository {
  Future<Either<BaseException, BasePagination<Employee>>> getEmployees({
    required String keyword,
    required String department,
    required String status,
    required CompensationType? compensationType,
    required int page,
    required int limit,
    required int offset,
  });

  Future<Either<BaseException, BasePagination<EmployeeUser>>> getUsers({
    required String keyword,
    Role? role,
    String? status,
    required int page,
    required int limit,
    required int offset,
  });

  Future<Either<BaseException, Map<String, dynamic>>> createEmployee(
    EmployeeRecord dto,
  );

  Future<Either<BaseException, bool>> updateEmployeeById(EmployeeRecord emp);

  Future<Either<BaseException, bool>> deactivateEmployeeById(Employee emp);

  Future<Either<BaseException, bool>> deactivateUserById(
    String? userId,
    bool isActive,
  );

  Future<Either<BaseException, Map<String, dynamic>>> createUser({
    required String email,
    required String password,
    required Role role,
    required String employeeId,
  });

  Future<Either<BaseException, bool>> updateUserRoleById(
    String userId,
    Role role,
  );

  Future<Either<BaseException, bool>> resetPasswordById(
    String userId,
    String newPassword,
  );
}
