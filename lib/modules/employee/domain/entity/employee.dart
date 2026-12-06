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
  final bool hasUser;
  final String? userId;
  final Role role;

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
    required this.hasUser,
    required this.userId,
    required this.role,
  });

  bool get isActive => status == EmploymentStatus.active;

  Employee copyWith({
    String? id,
    String? nik,
    String? name,
    String? email,
    String? phone,
    String? department,
    String? position,
    DateTime? joinDate,
    EmploymentStatus? status,
    int? baseSalary,
    CompensationType? compensationType,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? hasUser,
    String? userId,
    Role? role,
  }) => Employee(
    id: id ?? this.id,
    nik: nik ?? this.nik,
    name: name ?? this.name,
    email: email ?? this.email,
    phone: phone ?? this.phone,
    department: department ?? this.department,
    position: position ?? this.position,
    joinDate: joinDate ?? this.joinDate,
    status: status ?? this.status,
    baseSalary: baseSalary ?? this.baseSalary,
    compensationType: compensationType ?? this.compensationType,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    hasUser: hasUser ?? this.hasUser,
    userId: userId ?? this.userId,
    role: role ?? this.role,
  );

  String get displayWithNIK => '$name ($nik)';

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
    hasUser,
    userId,
    role,
  ];
}
