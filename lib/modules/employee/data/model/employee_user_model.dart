import 'package:flutter_hris_app/core/config/enum.dart';
import 'package:flutter_hris_app/modules/employee/domain/entity/employee_user.dart';

class EmployeeUserModel extends EmployeeUser {
  const EmployeeUserModel({
    required super.id,
    required super.name,
    required super.employeeId,
    required super.email,
    required super.role,
    required super.isActive,
    required super.createdAt,
    required super.updatedAt,
    required super.nik,
    required super.department,
    required super.position,
    required super.compensationType,
  });

  factory EmployeeUserModel.fromJson(Map<String, dynamic> json) =>
      EmployeeUserModel(
        id: json['id'],
        name: json['employee_name'],
        employeeId: json['employee_id'],
        email: json['email'],
        role: Role.fromValue(json['role'].toString().toLowerCase()),
        isActive: json['is_active'] == true,
        createdAt: DateTime.parse(json['created_at']),
        updatedAt: DateTime.parse(json['updated_at']),
        nik: json['nik'],
        department: json['department'],
        position: json['position'],
        compensationType: CompensationType.fromValue(
          json['compensation_type'].toString().toLowerCase(),
        ),
      );
}
