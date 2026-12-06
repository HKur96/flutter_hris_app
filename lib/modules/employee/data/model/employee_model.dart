import 'package:flutter_hris_app/core/config/enum.dart';
import 'package:flutter_hris_app/core/utils/date_formatter.dart';
import 'package:flutter_hris_app/modules/employee/domain/entity/employee.dart';

class EmployeeModel extends Employee {
  const EmployeeModel({
    required super.id,
    required super.nik,
    required super.name,
    required super.email,
    required super.phone,
    required super.department,
    required super.position,
    required super.joinDate,
    required super.status,
    required super.baseSalary,
    required super.compensationType,
    required super.createdAt,
    required super.updatedAt,
    required super.hasUser,
    required super.userId,
    required super.role,
  });

  factory EmployeeModel.fromJson(Map<String, dynamic> json) {
    return EmployeeModel(
      id: json['id'],
      nik: json['nik'],
      name: json['name'],
      email: json['email'],
      phone: json['phone'],
      department: json['department'],
      position: json['position'],
      joinDate: DateFormatter.stringToDate(json['join_date'], 'dd MMMM yyyy'),
      status: EmploymentStatus.fromValue(json['employment_status']),
      baseSalary: json['base_salary'],
      compensationType: CompensationType.fromValue(json['compensation_type']),
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
      hasUser: json['has_user'] == true,
      userId: json['user_id'],
      role: Role.fromValue(json['role']),
    );
  }
}
