import 'dart:developer' as logger;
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
    required CompensationType? compensationType,
    required int page,
    required int limit,
    required int offset,
  }) async {
    try {
      logger.log('compensationType $compensationType', name: 'employee_repository');
      final res = await _dioHelper.getRequest(
        'api/v1/employees',
        queryParameters: {
          'search': keyword,
          'department': department,
          'employment_status': status, // ACTIVE | INACTIVE | '' (semua)
          'compensation_type': ?compensationType?.name.toLowerCase(), // fixed, performance, hybrid
          'page': page,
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
          currentPage: res.data['meta']['page'],
          totalPage: res.data['meta']['total_pages'],
          count: res.data['meta']['count'],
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
  Future<Either<BaseException, bool>> updateEmployeeById(
    EmployeeRecord emp,
  ) async {
    try {
      final response = await _dioHelper.putRequest(
        '/api/v1/employees/${emp.id}',
        requestBody: emp.toJson(),
      );

      return Right(response.data['success'] as bool);
    } on DioException catch (e) {
      return Left(NetworkException(DioExceptionHandler.errorFromDio(e)));
    } catch (e) {
      return Left(DataException(e.toString()));
    }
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
          currentPage: res.data['meta']['page'],
          totalPage: res.data['meta']['total_pages'],
          count: res.data['meta']['count'],
        ),
      );
    } on DioException catch (e) {
      return Left(NetworkException(DioExceptionHandler.errorFromDio(e)));
    } catch (e) {
      return Left(DataException(e.toString()));
    }
  }

  @override
  Future<Either<BaseException, bool>> deactivateEmployeeById(
    Employee emp,
  ) async {
    try {
      final response = await _dioHelper.deleteRequest(
        '/api/v1/employees/${emp.id}',
      );

      return Right(response.data['success'] == true);
    } on DioException catch (e) {
      return Left(NetworkException(DioExceptionHandler.errorFromDio(e)));
    } catch (e) {
      return Left(DataException(e.toString()));
    }
  }

  @override
  Future<Either<BaseException, bool>> deactivateUserById(
    String? userId,
    bool isActive,
  ) async {
    try {
      final Response response;

      if (isActive) {
        response = await _dioHelper.deleteRequest('/api/v1/users/$userId');
      } else {
        response = await _dioHelper.putRequest(
          '/api/v1/users/$userId',
          requestBody: {'is_active': !isActive},
        );
      }

      return Right(response.data['success'] == true);
    } on DioException catch (e) {
      return Left(NetworkException(DioExceptionHandler.errorFromDio(e)));
    } catch (e) {
      return Left(DataException(e.toString()));
    }
  }

  @override
  Future<Either<BaseException, bool>> updateUserRoleById(
    String userId,
    Role role,
  ) async {
    try {
      final response = await _dioHelper.putRequest(
        '/api/v1/users/$userId',
        requestBody: {'role': role.name.toUpperCase()},
      );
      return Right(response.data['success'] == true);
    } on DioException catch (e) {
      return Left(NetworkException(DioExceptionHandler.errorFromDio(e)));
    } catch (e) {
      return Left(DataException(e.toString()));
    }
  }

  @override
  Future<Either<BaseException, bool>> resetPasswordById(
    String userId,
    String newPassword,
  ) async {
    try {
      final response = await _dioHelper.putRequest(
        '/api/v1/users/$userId',
        requestBody: {'password': newPassword},
      );
      return Right(response.data['success'] == true);
    } on DioException catch (e) {
      return Left(NetworkException(DioExceptionHandler.errorFromDio(e)));
    } catch (e) {
      return Left(DataException(e.toString()));
    }
  }
}
