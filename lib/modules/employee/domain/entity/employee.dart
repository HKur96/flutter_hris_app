import 'package:equatable/equatable.dart';
import 'package:flutter_hris_app/core/config/enum.dart';

class Employee extends Equatable {
  final String id;
  final String nik;
  final String name;
  final String email;
  final String phone;
  final String department;
  final String position;
  final DateTime joinDate;
  final EmploymentStatus status;
  final int baseSalary;
  final DateTime createdAt;
  final DateTime updatedAt;
  final CompensationType compensationType;

  const Employee({
    required this.id,
    required this.nik,
    required this.name,
    required this.email,
    required this.phone,
    required this.department,
    required this.position,
    required this.joinDate,
    required this.status,
    required this.baseSalary,
    required this.compensationType,
    required this.createdAt,
    required this.updatedAt,
  });

  bool get isActive => status == EmploymentStatus.active;

  @override
  List<Object?> get props => [
    id,
    nik,
    name,
    email,
    phone,
    department,
    position,
    joinDate,
    status,
    baseSalary,
    compensationType,
    createdAt,
    updatedAt,
  ];
}
