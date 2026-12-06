import 'package:flutter_hris_app/core/config/enum.dart';

/// Entity data karyawan untuk tampilan daftar Data Karyawan.
class EmployeeRecord {
  final String id;
  final String name;
  final String email;
  final String phone;
  final String nik;
  final String position;
  final String department;
  final String joinDate;
  final CompensationType compensationType;
  final double? baseSalary;
  final bool isActive;
  final bool hasLoginAccount;
  final bool accountActive;
  final String? userId;
  final Role role;

  const EmployeeRecord({
    required this.id,
    required this.name,
    required this.email,
    this.phone = '',
    required this.nik,
    required this.position,
    required this.department,
    this.joinDate = '2026-12-01',
    required this.compensationType,
    this.baseSalary,
    required this.isActive,
    required this.hasLoginAccount,
    required this.accountActive,
    this.userId,
    required this.role,
  });

  String get accountStatusLabel {
    if (!hasLoginAccount) return 'Belum Ada Akun';
    return accountActive ? 'Akun Aktif' : 'Akun Nonaktif';
  }

  EmployeeRecord copyWith({
    String? id,
    String? name,
    String? email,
    String? phone,
    String? nik,
    String? position,
    String? department,
    String? joinDate,
    CompensationType? compensationType,
    double? baseSalary,
    bool clearBaseSalary = false,
    bool? isActive,
    bool? hasLoginAccount,
    bool? accountActive,
    String? userId,
    Role? role,
  }) {
    return EmployeeRecord(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      nik: nik ?? this.nik,
      position: position ?? this.position,
      department: department ?? this.department,
      joinDate: joinDate ?? this.joinDate,
      compensationType: compensationType ?? this.compensationType,
      baseSalary: clearBaseSalary ? null : (baseSalary ?? this.baseSalary),
      isActive: isActive ?? this.isActive,
      hasLoginAccount: hasLoginAccount ?? this.hasLoginAccount,
      accountActive: accountActive ?? this.accountActive,
      userId: userId ?? this.userId,
      role: role ?? this.role,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'email': email,
      'phone': phone,
      'nik': nik,
      'position': position,
      'department': department,
      'join_date': joinDate,
      'employment_status': isActive ? 'ACTIVE' : 'INACTIVE',
      'compensation_type': compensationType.name,
      'base_salary': baseSalary,
    };
  }
}

/// Hasil submit dari form tambah/edit karyawan.
class EmployeeFormResult {
  final EmployeeRecord employee;
  final bool createLoginAccount;
  final Role accountRole;
  final String? initialPassword;

  const EmployeeFormResult({
    required this.employee,
    this.createLoginAccount = false,
    this.accountRole = Role.employee,
    this.initialPassword,
  });
}

/// Hasil submit dari dialog pembuatan akun login karyawan.
class CreateUserFormResult {
  final Role accountRole;
  final String initialPassword;

  const CreateUserFormResult({
    required this.accountRole,
    required this.initialPassword,
  });
}
