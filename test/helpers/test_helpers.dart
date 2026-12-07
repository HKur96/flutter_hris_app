import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import 'package:flutter_hris_app/modules/auth/presentation/provider/auth_provider.dart';
import 'package:flutter_hris_app/modules/auth/domain/repository/auth_repository.dart';
import 'package:flutter_hris_app/modules/auth/domain/entity/user.dart';
import 'package:flutter_hris_app/modules/auth/domain/entity/setup_status.dart';
import 'package:flutter_hris_app/modules/employee/domain/entity/employee.dart';
import 'package:flutter_hris_app/modules/employee/domain/entity/employee_record.dart';
import 'package:flutter_hris_app/modules/employee/domain/entity/employee_user.dart';
import 'package:flutter_hris_app/modules/employee/domain/repository/employee_repository.dart';
import 'package:flutter_hris_app/modules/employee/presentation/provider/employee_provider.dart';
import 'package:flutter_hris_app/modules/shift/domain/entity/attendance_record.dart';
import 'package:flutter_hris_app/modules/shift/domain/entity/shift.dart';
import 'package:flutter_hris_app/modules/shift/domain/entity/shift_assignment.dart';
import 'package:flutter_hris_app/modules/shift/domain/entity/shift_enums.dart';
import 'package:flutter_hris_app/modules/shift/domain/repository/shift_repository.dart';
import 'package:flutter_hris_app/modules/shift/presentation/provider/shift_provider.dart';
import 'package:flutter_hris_app/core/config/base_exception.dart';
import 'package:flutter_hris_app/core/config/base_pagination.dart';
import 'package:flutter_hris_app/core/config/enum.dart';
import 'package:flutter_hris_app/core/config/global.dart';
import 'package:flutter_hris_app/core/theme/app_theme.dart';

import 'package:geolocator/geolocator.dart';
// ignore: depend_on_referenced_packages
import 'package:geolocator_platform_interface/geolocator_platform_interface.dart';

class MockGeolocatorPlatform extends GeolocatorPlatform {
  @override
  Future<bool> isLocationServiceEnabled() async => true;

  @override
  Future<LocationPermission> checkPermission() async =>
      LocationPermission.always;

  @override
  Future<LocationPermission> requestPermission() async =>
      LocationPermission.always;

  @override
  Future<Position> getCurrentPosition({
    LocationSettings? locationSettings,
  }) async {
    return Position(
      longitude: 106.8456,
      latitude: -6.2088,
      timestamp: DateTime.now(),
      accuracy: 5.0,
      altitude: 10.0,
      altitudeAccuracy: 1.0,
      heading: 0.0,
      headingAccuracy: 1.0,
      speed: 0.0,
      speedAccuracy: 1.0,
    );
  }
}

/// Konfigurasi global pengujian: Nonaktifkan runtime font network fetch & inisialisasi secure storage mock
void setupTestEnvironment() {
  TestWidgetsFlutterBinding.ensureInitialized();
  FlutterSecureStorage.setMockInitialValues({});
  GoogleFonts.config.allowRuntimeFetching = false;
  GeolocatorPlatform.instance = MockGeolocatorPlatform();
}

// =============================================================================
// FAKE REPOSITORIES (PURE DART IN-MEMORY TANGGUH TANPA MOCKITO/CODE-GEN)
// =============================================================================

/// Fake Auth Repository
class FakeAuthRepository implements AuthRepository {
  final Map<String, User> users = {};
  bool shouldFail = false;
  String failMessage = 'Terjadi kesalahan autentikasi';
  bool throwOnInitStoreSetup = false;
  Duration? artificialDelay;
  int loginCallCount = 0;
  String? lastLoginEmail;
  String? lastLoginPassword;
  int initStoreSetupCallCount = 0;
  Map<String, dynamic>? lastInitStoreSetupPayload;
  bool onboardingCompletedFlag = true;

  FakeAuthRepository();

  @override
  Future<Either<BaseException, SetupStatus>> checkSetupStatus() async {
    if (shouldFail) return Left(NetworkException(failMessage));
    return Right(SetupStatus(
      needsSetup: false,
      hasOwner: true,
      totalUsers: 1,
      activeOwners: 1,
      isOnboardingCompleted: onboardingCompletedFlag,
      message: 'Setup complete',
    ));
  }

  @override
  Future<Either<BaseException, User>> setupInitialOwner(
    String email,
    String password,
  ) async {
    if (shouldFail) return Left(NetworkException(failMessage));
    final owner = User(
      id: 'owner-1',
      name: 'Owner',
      employeeId: 'emp-owner',
      email: email,
      role: Role.owner,
      isActive: true,
      storeName: 'Sixbox Store',
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
    users[email] = owner;
    return Right(owner);
  }

  @override
  Future<Either<BaseException, User>> loginUser(
    String email,
    String password,
  ) async {
    loginCallCount++;
    lastLoginEmail = email;
    lastLoginPassword = password;
    if (artificialDelay != null) {
      await Future<void>.delayed(artificialDelay!);
    }
    if (shouldFail) return Left(NetworkException(failMessage));
    final user = users[email];
    if (user != null) {
      return Right(user);
    }
    // Jika user belum ada di map, buat mock user default
    final newUser = User(
      id: 'user-${email.hashCode}',
      name: email.split('@').first,
      employeeId: 'emp-${email.hashCode}',
      email: email,
      role: email.contains('admin')
          ? Role.admin
          : (email.contains('owner') ? Role.owner : Role.employee),
      isActive: true,
      storeName: 'Toko Berkah Uji',
      createdAt: DateTime(2026, 1, 1),
      updatedAt: DateTime(2026, 1, 1),
    );
    users[email] = newUser;
    return Right(newUser);
  }

  @override
  Future<Either<BaseException, String>> updateStoreSettings(
    String storeName, {
    bool? isShift,
  }) async {
    if (shouldFail) return Left(NetworkException(failMessage));
    // Perbarui storeName & isShift pada user yang aktif jika ada
    if (users.isNotEmpty) {
      final firstKey = users.keys.first;
      users[firstKey] = users[firstKey]!.copyWith(
        storeName: storeName,
        isShift: isShift ?? users[firstKey]!.isShift,
      );
    }
    return Right(storeName);
  }

  @override
  Future<Either<BaseException, bool>> changePassword({
    required String oldPassword,
    required String newPassword,
  }) async {
    if (shouldFail) return Left(NetworkException(failMessage));
    return const Right(true);
  }

  @override
  Future<Either<BaseException, User>> getMe() async {
    if (shouldFail) return Left(NetworkException(failMessage));
    if (users.isNotEmpty) {
      return Right(users.values.first);
    }
    return Right(User(
      id: 'mock-1',
      name: 'Budi Santoso',
      employeeId: 'emp-1',
      email: 'budi.santoso@tokoberkah.com',
      role: Role.owner,
      isActive: true,
      storeName: 'PT Berkah Makmur Sejahtera',
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    ));
  }

  @override
  Future<Either<BaseException, User>> initStoreSetup({
    required String storeName,
    required bool isShift,
    required String industry,
    required String defaultStartTime,
    required String defaultEndTime,
    required int breakTimeMinutes,
  }) async {
    initStoreSetupCallCount++;
    lastInitStoreSetupPayload = {
      'storeName': storeName,
      'isShift': isShift,
      'industry': industry,
      'defaultStartTime': defaultStartTime,
      'defaultEndTime': defaultEndTime,
      'breakTimeMinutes': breakTimeMinutes,
    };

    if (artificialDelay != null) {
      await Future<void>.delayed(artificialDelay!);
    }
    if (throwOnInitStoreSetup) {
      throw Exception('Unexpected repository error');
    }
    if (shouldFail) return Left(NetworkException(failMessage));

    final User updatedUser;
    if (users.isNotEmpty) {
      final firstKey = users.keys.first;
      updatedUser = users[firstKey]!.copyWith(
        storeName: storeName,
        isShift: isShift,
        updatedAt: DateTime.now(),
      );
      users[firstKey] = updatedUser;
    } else {
      updatedUser = User(
        id: 'mock-1',
        name: 'Owner',
        employeeId: 'emp-owner',
        email: 'owner@sixbox.id',
        role: Role.owner,
        isActive: true,
        storeName: storeName,
        isShift: isShift,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );
    }
    onboardingCompletedFlag = true;
    return Right(updatedUser);
  }
}

/// Fake Employee Repository untuk pengujian module employee & shell.
class FakeEmployeeRepository implements EmployeeRepository {
  final List<Employee> employees;
  final List<EmployeeUser> users;
  bool shouldFail = false;
  String failMessage = 'Gagal memuat data karyawan';
  int getEmployeesCallCount = 0;

  FakeEmployeeRepository({
    List<Employee>? initialEmployees,
    List<EmployeeUser>? initialUsers,
  }) : employees = List<Employee>.from(initialEmployees ?? defaultEmployees),
       users = List<EmployeeUser>.from(initialUsers ?? defaultUsers);

  static final List<EmployeeUser> defaultUsers = [
    EmployeeUser(
      id: 'usr-1',
      name: 'Ahmad Wijaya',
      employeeId: 'emp-owner',
      email: 'ahmad.wijaya@sixboxtailor.id',
      role: Role.owner,
      isActive: true,
      createdAt: DateTime(2026, 1, 1),
      updatedAt: DateTime(2026, 1, 1),
      nik: 'SBX-0001',
      department: 'Manajemen',
      position: 'Owner',
      compensationType: CompensationType.fixed,
    ),
    EmployeeUser(
      id: 'usr-2',
      name: 'Hendra Putra',
      employeeId: 'emp-admin',
      email: 'hendra.putra@sixboxtailor.id',
      role: Role.admin,
      isActive: true,
      createdAt: DateTime(2026, 1, 5),
      updatedAt: DateTime(2026, 1, 5),
      nik: 'SBX-0002',
      department: 'HR & Admin',
      position: 'Admin HR',
      compensationType: CompensationType.fixed,
    ),
    EmployeeUser(
      id: 'usr-3',
      name: 'Budi Santoso',
      employeeId: 'emp-1',
      email: 'budi.santoso@sixboxtailor.id',
      role: Role.employee,
      isActive: true,
      createdAt: DateTime(2026, 1, 10),
      updatedAt: DateTime(2026, 1, 10),
      nik: 'SBX-0014',
      department: 'Produksi',
      position: 'Penjahit Senior',
      compensationType: CompensationType.hybrid,
    ),
  ];

  static final List<Employee> defaultEmployees = [
    Employee(
      id: 'emp-1',
      nik: 'SBX-0014',
      name: 'Budi Santoso',
      email: 'budi.santoso@sixboxtailor.id',
      phone: '0812-3456-0014',
      department: 'Produksi',
      position: 'Penjahit Senior',
      joinDate: DateTime(2026, 1, 10),
      status: EmploymentStatus.active,
      baseSalary: 2200000,
      compensationType: CompensationType.hybrid,
      createdAt: DateTime(2026, 1, 10),
      updatedAt: DateTime(2026, 1, 10),
      hasUser: true,
      userId: 'usr-3',
      role: Role.employee,
    ),
    Employee(
      id: 'emp-2',
      nik: 'SBX-0018',
      name: 'Siti Aminah',
      email: 'siti.aminah@sixboxtailor.id',
      phone: '0812-3456-0018',
      department: 'Produksi',
      position: 'Operator Obras',
      joinDate: DateTime(2026, 2, 1),
      status: EmploymentStatus.active,
      baseSalary: 0,
      compensationType: CompensationType.performance,
      createdAt: DateTime(2026, 2, 1),
      updatedAt: DateTime(2026, 2, 1),
      hasUser: false,
      userId: null,
      role: Role.employee,
    ),
    Employee(
      id: 'emp-3',
      nik: 'SBX-0021',
      name: 'Dewi Kartika',
      email: 'dewi.kartika@sixboxtailor.id',
      phone: '0812-3456-0021',
      department: 'Kasir',
      position: 'Kasir & Admin Toko',
      joinDate: DateTime(2026, 3, 5),
      status: EmploymentStatus.active,
      baseSalary: 3500000,
      compensationType: CompensationType.fixed,
      createdAt: DateTime(2026, 3, 5),
      updatedAt: DateTime(2026, 3, 5),
      hasUser: false,
      userId: null,
      role: Role.employee,
    ),
    Employee(
      id: 'emp-4',
      nik: 'SBX-0009',
      name: 'Rudi Hermawan',
      email: 'rudi.hermawan@sixboxtailor.id',
      phone: '0812-3456-0009',
      department: 'Gudang',
      position: 'Staf Gudang',
      joinDate: DateTime(2025, 11, 20),
      status: EmploymentStatus.inactive,
      baseSalary: 3100000,
      compensationType: CompensationType.fixed,
      createdAt: DateTime(2025, 11, 20),
      updatedAt: DateTime(2025, 11, 20),
      hasUser: false,
      userId: null,
      role: Role.employee,
    ),
  ];

  @override
  Future<Either<BaseException, BasePagination<Employee>>> getEmployees({
    required String keyword,
    required String department,
    required String status,
    required int page,
    required int limit,
    required int offset,
  }) async {
    getEmployeesCallCount++;
    if (shouldFail) return Left(NetworkException(failMessage));

    final query = keyword.trim().toLowerCase();
    final filtered = employees.where((emp) {
      if (query.isNotEmpty) {
        final match = emp.name.toLowerCase().contains(query) ||
            emp.nik.toLowerCase().contains(query) ||
            emp.email.toLowerCase().contains(query);
        if (!match) return false;
      }
      if (department.isNotEmpty && emp.department != department) {
        return false;
      }
      if (status.isNotEmpty) {
        final expectedActive = status.toUpperCase() == 'ACTIVE';
        if (emp.isActive != expectedActive) return false;
      }
      return true;
    }).toList();

    final paged = filtered.skip((offset - 1) * limit).take(limit).toList();
    return Right(
      BasePagination(
        data: paged,
        total: filtered.length,
        limit: limit,
        currentPage: page,
        totalPage: (filtered.length / limit).ceil(),
        count: paged.length,
      ),
    );
  }

  @override
  Future<Either<BaseException, Map<String, dynamic>>> createEmployee(
    EmployeeRecord dto,
  ) async {
    if (shouldFail) return Left(NetworkException(failMessage));
    final newId = 'emp-${employees.length + 1}';
    employees.insert(
      0,
      Employee(
        id: newId,
        nik: dto.nik,
        name: dto.name,
        email: dto.email,
        phone: dto.phone,
        department: dto.department,
        position: dto.position,
        joinDate: DateTime.tryParse(dto.joinDate) ?? DateTime.now(),
        status: dto.isActive ? EmploymentStatus.active : EmploymentStatus.inactive,
        baseSalary: (dto.baseSalary ?? 0).toInt(),
        compensationType: dto.compensationType,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        hasUser: false,
        userId: null,
        role: dto.role,
      ),
    );
    return Right({
      'success': true,
      'data': {'id': newId},
    });
  }

  @override
  Future<Either<BaseException, bool>> updateEmployeeById(
    EmployeeRecord emp,
  ) async {
    if (shouldFail) return Left(NetworkException(failMessage));
    return const Right(true);
  }

  @override
  Future<Either<BaseException, bool>> deactivateEmployeeById(
    Employee emp,
  ) async {
    if (shouldFail) return Left(NetworkException(failMessage));
    return const Right(true);
  }

  @override
  Future<Either<BaseException, bool>> deactivateUserById(
    String? userId,
    bool isActive,
  ) async {
    if (shouldFail) return Left(NetworkException(failMessage));
    return const Right(true);
  }

  @override
  Future<Either<BaseException, bool>> updateUserRoleById(
    String userId,
    Role role,
  ) async {
    if (shouldFail) return Left(NetworkException(failMessage));
    final index = users.indexWhere((user) => user.id == userId);
    if (index != -1) {
      users[index] = users[index].copyWith(role: role);
    }
    return const Right(true);
  }

  @override
  Future<Either<BaseException, bool>> resetPasswordById(
    String userId,
    String newPassword,
  ) async {
    if (shouldFail) return Left(NetworkException(failMessage));
    return const Right(true);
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
    if (shouldFail) return Left(NetworkException(failMessage));

    final query = keyword.trim().toLowerCase();
    final filtered = users.where((user) {
      if (query.isNotEmpty) {
        final match = user.email.toLowerCase().contains(query) ||
            (user.name?.toLowerCase().contains(query) ?? false) ||
            (user.nik?.toLowerCase().contains(query) ?? false);
        if (!match) return false;
      }
      if (role != null && user.role != role) {
        return false;
      }
      if (status != null && status.isNotEmpty) {
        final expectedActive = status.toLowerCase() == 'active';
        if (user.isActive != expectedActive) return false;
      }
      return true;
    }).toList();

    final paged = filtered.skip((offset - 1) * limit).take(limit).toList();
    return Right(
      BasePagination(
        data: paged,
        total: filtered.length,
        limit: limit,
        currentPage: page,
        totalPage: (filtered.length / limit).ceil(),
        count: paged.length,
      ),
    );
  }

  @override
  Future<Either<BaseException, Map<String, dynamic>>> createUser({
    required String email,
    required String password,
    required Role role,
    required String employeeId,
  }) async {
    if (shouldFail) return Left(NetworkException(failMessage));
    final linkedEmployee = employees
        .where((e) => e.id == employeeId)
        .firstOrNull;
    users.insert(
      0,
      EmployeeUser(
        id: 'usr-${users.length + 1}',
        name: linkedEmployee?.name ?? 'User Baru',
        employeeId: employeeId,
        email: email,
        role: role,
        isActive: true,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        nik: linkedEmployee?.nik ?? '',
        department: linkedEmployee?.department ?? '',
        position: linkedEmployee?.position ?? '',
        compensationType:
            linkedEmployee?.compensationType ?? CompensationType.fixed,
      ),
    );
    return const Right({'success': true});
  }
}

/// Fake Shift Repository untuk pengujian module shift & provider.
class FakeShiftRepository implements ShiftRepository {
  final List<Shift> shifts;
  final List<ShiftAssignment> assignments;
  final List<AttendanceRecord> attendanceRecords;
  bool shouldFail = false;
  bool throwOnMutate = false;
  String failMessage = 'Gagal memproses data shift';
  int getShiftsCallCount = 0;
  int createShiftCallCount = 0;
  int updateShiftCallCount = 0;
  int getShiftAssignmentsCallCount = 0;
  int bulkShiftAssignmentCallCount = 0;
  int deleteShiftAssignmentCallCount = 0;
  String? lastKeyword;
  String? lastStatus;
  int? lastLimit;
  int? lastOffset;
  String? lastAssignmentEmployeeId;
  String? lastAssignmentShiftId;
  DateTime? lastAssignmentStartDate;
  DateTime? lastAssignmentEndDate;
  int? lastAssignmentLimit;
  int? lastAssignmentOffset;
  int getAttendanceRecordsCallCount = 0;
  int getAttendanceDetailByIdCallCount = 0;
  int adjustAttendanceRecordCallCount = 0;
  String? lastAttendanceEmployeeId;
  AttendanceStatus? lastAttendanceStatus;
  DateTime? lastAttendanceStartDate;
  DateTime? lastAttendanceEndDate;
  int? lastAttendanceLimit;
  int? lastAttendanceOffset;

  FakeShiftRepository({
    List<Shift>? initialShifts,
    List<ShiftAssignment>? initialAssignments,
    List<AttendanceRecord>? initialAttendanceRecords,
  }) : shifts = List<Shift>.from(initialShifts ?? defaultShifts),
       assignments = List<ShiftAssignment>.from(
         initialAssignments ?? defaultAssignments,
       ),
       attendanceRecords = List<AttendanceRecord>.from(
         initialAttendanceRecords ?? defaultAttendanceRecords,
       );

  static final List<Shift> defaultShifts = [
    const Shift(
      id: 'shift-pagi',
      name: 'Shift Pagi',
      startTime: TimeOfDay(hour: 8, minute: 0),
      endTime: TimeOfDay(hour: 16, minute: 0),
      breakMinutes: 60,
      lateToleranceMinutes: 15,
      isActive: true,
    ),
    const Shift(
      id: 'shift-malam',
      name: 'Shift Malam',
      startTime: TimeOfDay(hour: 22, minute: 0),
      endTime: TimeOfDay(hour: 6, minute: 0),
      breakMinutes: 60,
      lateToleranceMinutes: 15,
      isActive: true,
    ),
    const Shift(
      id: 'shift-lembur',
      name: 'Shift Lembur Sabtu',
      startTime: TimeOfDay(hour: 9, minute: 0),
      endTime: TimeOfDay(hour: 14, minute: 0),
      breakMinutes: 30,
      lateToleranceMinutes: 10,
      isActive: false,
    ),
  ];

  static final List<ShiftAssignment> defaultAssignments = [
    ShiftAssignment(
      id: 'ros-1',
      date: DateTime(2026, 12, 3),
      shiftId: 'shift-malam',
      shiftName: 'Shift Malam',
      shiftHours: '22:00 – 06:00',
      compactHours: '22:00–06:00',
      isOvernight: true,
      employeeId: 'emp-1',
      employeeName: 'Budi Santoso',
      employeeNik: 'SBX-0014',
    ),
    ShiftAssignment(
      id: 'ros-2',
      date: DateTime(2026, 12, 3),
      shiftId: 'shift-pagi',
      shiftName: 'Shift Pagi',
      shiftHours: '08:00 – 16:00',
      compactHours: '08:00–16:00',
      isOvernight: false,
      employeeId: 'emp-2',
      employeeName: 'Siti Aminah',
      employeeNik: 'SBX-0018',
    ),
  ];

  static final List<AttendanceRecord> defaultAttendanceRecords = [
    AttendanceRecord(
      id: 'att-1',
      employeeId: 'emp-1',
      employeeName: 'Budi Santoso',
      employeeNik: 'SBX-0014',
      date: DateTime(2026, 12, 3),
      shiftName: 'Shift Malam',
      shiftHours: '22:00 – 06:00',
      clockIn: '21:58',
      clockOut: '06:02',
      durationLabel: '8j 4m',
      source: 'Manual',
      status: AttendanceStatus.present,
    ),
    AttendanceRecord(
      id: 'att-2',
      employeeId: 'emp-2',
      employeeName: 'Siti Aminah',
      employeeNik: 'SBX-0018',
      date: DateTime(2026, 12, 3),
      shiftName: 'Shift Pagi',
      shiftHours: '08:00 – 16:00',
      clockIn: '08:12',
      clockOut: '16:05',
      durationLabel: '7j 53m',
      source: 'Manual',
      status: AttendanceStatus.late,
    ),
    AttendanceRecord(
      id: 'att-3',
      employeeId: 'emp-3',
      employeeName: 'Dewi Kartika',
      employeeNik: 'SBX-0021',
      date: DateTime(2026, 12, 3),
      shiftName: 'Shift Pagi',
      shiftHours: '08:00 – 16:00',
      source: 'Manual',
      status: AttendanceStatus.absent,
    ),
  ];

  @override
  Future<Either<BaseException, BasePagination<Shift>>> getShifts({
    required String keyword,
    required String status,
    required int limit,
    required int offset,
  }) async {
    getShiftsCallCount++;
    lastKeyword = keyword;
    lastStatus = status;
    lastLimit = limit;
    lastOffset = offset;

    if (shouldFail) return Left(NetworkException(failMessage));

    final query = keyword.trim().toLowerCase();
    final normalizedStatus = status.trim().toLowerCase();
    final filtered = shifts.where((shift) {
      if (query.isNotEmpty && !shift.name.toLowerCase().contains(query)) {
        return false;
      }
      if (normalizedStatus == 'active' || normalizedStatus == 'aktif') {
        return shift.isActive;
      }
      if (normalizedStatus == 'inactive' || normalizedStatus == 'nonaktif') {
        return !shift.isActive;
      }
      return true;
    }).toList();

    final safePage = offset < 1 ? 1 : offset;
    final paged = filtered.skip((safePage - 1) * limit).take(limit).toList();
    return Right(
      BasePagination(
        data: paged,
        total: filtered.length,
        limit: limit,
        currentPage: safePage,
        totalPage: (filtered.length / limit).ceil(),
        count: paged.length,
      ),
    );
  }

  @override
  Future<Either<BaseException, Shift>> createShift(Shift dto) async {
    createShiftCallCount++;
    if (throwOnMutate) throw Exception('Unexpected create error');
    if (shouldFail) return Left(NetworkException(failMessage));

    final created = dto.copyWith(id: 'shift-${shifts.length + 1}');
    shifts.add(created);
    return Right(created);
  }

  @override
  Future<Either<BaseException, Shift>> updateShiftById(Shift sh) async {
    updateShiftCallCount++;
    if (throwOnMutate) throw Exception('Unexpected update error');
    if (shouldFail) return Left(NetworkException(failMessage));

    final idx = shifts.indexWhere((item) => item.id == sh.id);
    if (idx >= 0) {
      shifts[idx] = sh;
    }
    return Right(sh);
  }

  @override
  Future<Either<BaseException, BasePagination<ShiftAssignment>>>
  getShiftAssignments({
    required String? employeeId,
    required String? shiftId,
    required DateTime? startDate,
    required DateTime? endDate,
    required int? limit,
    required int? offset,
  }) async {
    getShiftAssignmentsCallCount++;
    lastAssignmentEmployeeId = employeeId;
    lastAssignmentShiftId = shiftId;
    lastAssignmentStartDate = startDate;
    lastAssignmentEndDate = endDate;
    lastAssignmentLimit = limit;
    lastAssignmentOffset = offset;

    if (shouldFail) return Left(NetworkException(failMessage));

    final startDay = startDate == null
        ? null
        : DateTime(startDate.year, startDate.month, startDate.day);
    final endDay = endDate == null
        ? null
        : DateTime(endDate.year, endDate.month, endDate.day);

    final filtered = assignments.where((item) {
      final itemDay = DateTime(item.date.year, item.date.month, item.date.day);
      if (employeeId != null &&
          employeeId.isNotEmpty &&
          item.employeeId != employeeId) {
        return false;
      }
      if (shiftId != null && shiftId.isNotEmpty && item.shiftId != shiftId) {
        return false;
      }
      if (startDay != null && itemDay.isBefore(startDay)) {
        return false;
      }
      if (endDay != null && itemDay.isAfter(endDay)) {
        return false;
      }
      return true;
    }).toList();

    final safePage = (offset ?? 1) < 1 ? 1 : (offset ?? 1);
    final safeLimit = (limit ?? 10) <= 0 ? 10 : (limit ?? 10);
    final paged = filtered
        .skip((safePage - 1) * safeLimit)
        .take(safeLimit)
        .toList();

    return Right(
      BasePagination(
        data: paged,
        total: filtered.length,
        limit: safeLimit,
        currentPage: safePage,
        totalPage: (filtered.length / safeLimit).ceil(),
        count: paged.length,
      ),
    );
  }

  @override
  Future<Either<BaseException, bool>> bulkShiftAssignment(
    List<ShiftAssignment> dto,
  ) async {
    bulkShiftAssignmentCallCount++;
    if (throwOnMutate) throw Exception('Unexpected bulk error');
    if (shouldFail) return Left(NetworkException(failMessage));

    for (var i = 0; i < dto.length; i++) {
      final item = dto[i];
      assignments.add(
        ShiftAssignment(
          id: 'ros-srv-${assignments.length + 1}',
          date: item.date,
          shiftId: item.shiftId,
          shiftName: item.shiftName,
          shiftHours: item.shiftHours,
          compactHours: item.compactHours,
          isOvernight: item.isOvernight,
          employeeId: item.employeeId,
          employeeName: item.employeeName,
          employeeNik: item.employeeNik,
        ),
      );
    }
    return const Right(true);
  }

  @override
  Future<Either<BaseException, bool>> deleteShiftAssignmentById(
    ShiftAssignment dto,
  ) async {
    deleteShiftAssignmentCallCount++;
    if (throwOnMutate) throw Exception('Unexpected delete error');
    if (shouldFail) return Left(NetworkException(failMessage));

    assignments.removeWhere((item) => item.id == dto.id);
    return const Right(true);
  }

  @override
  Future<Either<BaseException, BasePagination<AttendanceRecord>>>
  getAttendanceRecords({
    required String? employeeId,
    required AttendanceStatus? status,
    required DateTime? startDate,
    required DateTime? endDate,
    required int? limit,
    required int? offset,
  }) async {
    getAttendanceRecordsCallCount++;
    lastAttendanceEmployeeId = employeeId;
    lastAttendanceStatus = status;
    lastAttendanceStartDate = startDate;
    lastAttendanceEndDate = endDate;
    lastAttendanceLimit = limit;
    lastAttendanceOffset = offset;

    if (shouldFail) return Left(NetworkException(failMessage));

    DateTime? toDay(DateTime? d) =>
        d == null ? null : DateTime(d.year, d.month, d.day);
    final startDay = toDay(startDate);
    final endDay = toDay(endDate);

    final filtered = attendanceRecords.where((item) {
      if (employeeId != null &&
          employeeId.isNotEmpty &&
          item.employeeId != employeeId) {
        return false;
      }
      if (status != null && item.status != status) return false;
      final itemDay = DateTime(item.date.year, item.date.month, item.date.day);
      if (startDay != null && itemDay.isBefore(startDay)) return false;
      if (endDay != null && itemDay.isAfter(endDay)) return false;
      return true;
    }).toList();

    final safePage = (offset ?? 1) < 1 ? 1 : (offset ?? 1);
    final safeLimit = (limit ?? 10) <= 0 ? 10 : (limit ?? 10);
    final paged = filtered
        .skip((safePage - 1) * safeLimit)
        .take(safeLimit)
        .toList();

    return Right(
      BasePagination(
        data: paged,
        total: filtered.length,
        limit: safeLimit,
        currentPage: safePage,
        totalPage: (filtered.length / safeLimit).ceil(),
        count: paged.length,
      ),
    );
  }

  @override
  Future<Either<BaseException, AttendanceRecord>> getAttendanceDetailById(
    AttendanceRecord att,
  ) async {
    getAttendanceDetailByIdCallCount++;
    if (shouldFail) return Left(NetworkException(failMessage));
    final found = attendanceRecords.firstWhere(
      (item) => item.id == att.id,
      orElse: () => att,
    );
    return Right(found);
  }

  @override
  Future<Either<BaseException, bool>> adjustAttendanceRecord(
    AttendanceRecord att,
  ) async {
    adjustAttendanceRecordCallCount++;
    if (throwOnMutate) throw Exception('Unexpected adjust error');
    if (shouldFail) return Left(NetworkException(failMessage));

    final idx = attendanceRecords.indexWhere((item) => item.id == att.id);
    if (idx >= 0) {
      attendanceRecords[idx] = att;
    } else {
      attendanceRecords.insert(0, att);
    }
    return const Right(true);
  }
}

// =============================================================================
// TEST APP WRAPPER BUILDER
// =============================================================================

Widget createTestApp({
  required Widget child,
  AuthProvider? authProvider,
  EmployeeProvider? employeeProvider,
  ShiftProvider? shiftProvider,
  Map<String, WidgetBuilder>? routes,
  Size screenSize = const Size(390, 844),
}) {
  return MultiProvider(
    providers: [
      if (authProvider != null)
        ChangeNotifierProvider<AuthProvider>.value(value: authProvider)
      else
        ChangeNotifierProvider(
          create: (_) => AuthProvider(repository: FakeAuthRepository()),
        ),
      if (employeeProvider != null)
        ChangeNotifierProvider<EmployeeProvider>.value(value: employeeProvider)
      else
        ChangeNotifierProvider(
          create: (_) => EmployeeProvider(repository: FakeEmployeeRepository()),
        ),
      if (shiftProvider != null)
        ChangeNotifierProvider<ShiftProvider>.value(value: shiftProvider)
      else
        ChangeNotifierProvider(
          create: (_) => ShiftProvider(repository: FakeShiftRepository()),
        ),
    ],
    child: MaterialApp(
      navigatorKey: gNavigatorKey,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      locale: const Locale('in', 'ID'),
      supportedLocales: const [Locale('in', 'ID')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ],
      routes: routes ?? {},
      home: MediaQuery(
        data: MediaQueryData(size: screenSize),
        child: child,
      ),
    ),
  );
}
