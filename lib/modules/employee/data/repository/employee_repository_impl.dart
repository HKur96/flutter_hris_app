import 'package:dio/dio.dart';
import 'package:flutter_hris_app/core/config/base_exception.dart';
import 'package:flutter_hris_app/core/config/base_pagination.dart';
import 'package:flutter_hris_app/core/config/enum.dart';
import 'package:flutter_hris_app/core/helper/dio_exception_handler.dart';
import 'package:flutter_hris_app/core/helper/dio_helper.dart';
import 'package:flutter_hris_app/modules/employee/data/model/employee_model.dart';
import 'package:flutter_hris_app/modules/employee/data/model/employee_user_model.dart';
import 'package:flutter_hris_app/modules/employee/domain/entity/employee.dart';
import 'package:flutter_hris_app/modules/employee/domain/entity/employee_record.dart';
import 'package:flutter_hris_app/modules/employee/domain/entity/employee_user.dart';
import 'package:flutter_hris_app/modules/employee/domain/repository/employee_repository.dart';
import 'package:fpdart/fpdart.dart';

class EmployeeRepositoryImpl implements EmployeeRepository {
  final DioHelper _dioHelper = DioHelper();

  @override
  Future<Either<BaseException, BasePagination<Employee>>> getEmployees({
    required String keyword,
    required String department,
    required String status,
    required int page,
    required int limit,
    required int offset,
  }) async {
    try {
      final res = await _dioHelper.getRequest(
        'api/v1/employees',
        queryParameters: {
          'search': keyword,
          'department': department,
          'employee_status': status, // ACTIVE INACTIVE
          'limit': limit,
          'offset': offset,
        },
      );

      final data = (res.data['data'] as List)
          .map<Employee>((x) => EmployeeModel.fromJson(x))
          .toList();

      return Right(
        BasePagination(
          data: data,
          total: res.data['meta']['total'],
          limit: res.data['meta']['limit'],
          offset: res.data['meta']['offset'],
        ),
      );
    } on DioException catch (e) {
      return Left(NetworkException(DioExceptionHandler.errorFromDio(e)));
    } catch (e) {
      return Left(DataException(e.toString()));
    }
  }

  @override
  Future<Either<BaseException, Map<String, dynamic>>> createEmployee(
    EmployeeRecord dto,
  ) async {
    try {
      final res = await _dioHelper.postRequest(
        '/api/v1/employees',
        requestBody: dto.toJson(),
      );

      return Right(res.data);
    } on DioException catch (e) {
      return Left(NetworkException(DioExceptionHandler.errorFromDio(e)));
    } catch (e) {
      return Left(DataException(e.toString()));
    }
  }

  @override
  Future<Either<BaseException, Map<String, dynamic>>> deleteEmployeeById() {
    // TODO: implement deleteEmployeeById
    throw UnimplementedError();
  }

  @override
  Future<Either<BaseException, Map<String, dynamic>>> updateEmployeeById() {
    // TODO: implement updateEmployeeById
    throw UnimplementedError();
  }

  @override
  Future<Either<BaseException, Map<String, dynamic>>> createUser({
    required String email,
    required String password,
    required Role role,
    required String employeeId,
  }) async {
    try {
      final res = await _dioHelper.postRequest(
        '/api/v1/users',
        requestBody: {
          'email': email,
          'password': password,
          'role': role.name.toUpperCase(),
          'employee_id': employeeId,
          'is_active': true,
        },
      );

      return Right(res.data);
    } on DioException catch (e) {
      return Left(NetworkException(DioExceptionHandler.errorFromDio(e)));
    } catch (e) {
      return left(DataException(e.toString()));
    }
  }

  @override
  Future<Either<BaseException, BasePagination<EmployeeUser>>> getUsers({
    required String keyword,
    Role? role,
    String? status,
    required int page,
    required int limit,
    required int offset,
  }) async {
    try {
      final res = await _dioHelper.getRequest(
        '/api/v1/users',
        queryParameters: {
          'search': keyword,
          if (role != null) 'role': role.name.toUpperCase(),
          if (status != null) 'is_active': status.toLowerCase() == 'active',
          'limit': limit,
          'offset': offset,
        },
      );

      final data = (res.data['data'] as List)
          .map<EmployeeUser>((x) => EmployeeUserModel.fromJson(x))
          .toList();

      return Right(
        BasePagination(
          data: data,
          total: res.data['meta']['total'],
          limit: res.data['meta']['limit'],
          offset: res.data['meta']['offset'],
        ),
      );
    } on DioException catch (e) {
      return Left(NetworkException(DioExceptionHandler.errorFromDio(e)));
    } catch (e, s) {
      print('jink $e\n$s');
      return Left(DataException(e.toString()));
    }
  }
}
