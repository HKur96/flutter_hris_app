import 'package:equatable/equatable.dart';
import 'package:flutter_hris_app/core/config/enum.dart';

class EmployeeUser extends Equatable {
  final String id;
  final String? name;
  final String? employeeId;
  final String email;
  final Role role;
  final bool isActive;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String? nik;
  final String? department;
  final String? position;
  final CompensationType? compensationType;

  const EmployeeUser({
    required this.id,
    required this.name,
    required this.employeeId,
    required this.email,
    required this.role,
    required this.isActive,
    required this.createdAt,
    required this.updatedAt,
    required this.nik,
    required this.department,
    required this.position,
    required this.compensationType,
  });

  EmployeeUser copyWith({
    String? id,
    String? name,
    String? employeeId,
    String? email,
    Role? role,
    bool? isActive,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? nik,
    String? department,
    String? position,
    CompensationType? compensationType,
  }) => EmployeeUser(
    id: id ?? this.id,
    name: name ?? this.name,
    employeeId: employeeId ?? this.employeeId,
    email: email ?? this.email,
    role: role ?? this.role,
    isActive: isActive ?? this.isActive,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    nik: nik ?? this.nik,
    department: department ?? this.department,
    position: position,
    compensationType: compensationType,
  );

  @override
  List<Object?> get props => [
    id,
    name,
    employeeId,
    email,
    role,
    isActive,
    createdAt,
    updatedAt,
    nik,
    department,
    position,
    compensationType,
  ];
}
