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
import 'package:flutter_hris_app/modules/piece_rate/domain/entity/piece_rate_enums.dart';
import 'package:flutter_hris_app/modules/piece_rate/domain/entity/piece_rate_entry.dart';
import 'package:flutter_hris_app/modules/piece_rate/domain/entity/piece_rate_item.dart';
import 'package:flutter_hris_app/modules/piece_rate/domain/repository/piece_rate_repository.dart';
import 'package:flutter_hris_app/modules/piece_rate/presentation/provider/piece_rate_provider.dart';
import 'package:flutter_hris_app/modules/presence/domain/entity/presence_history.dart';
import 'package:flutter_hris_app/modules/presence/domain/repository/presence_repository.dart';
import 'package:flutter_hris_app/modules/presence/presentation/provider/presence_provider.dart';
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
  final double latitude;
  final double longitude;

  MockGeolocatorPlatform({this.latitude = -6.2088, this.longitude = 106.8456});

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
      longitude: longitude,
      latitude: latitude,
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
    return Right(
      SetupStatus(
        needsSetup: false,
        hasOwner: true,
        totalUsers: 1,
        activeOwners: 1,
        isOnboardingCompleted: onboardingCompletedFlag,
        message: 'Setup complete',
      ),
    );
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
    return Right(
      User(
        id: 'mock-1',
        name: 'Budi Santoso',
        employeeId: 'emp-1',
        email: 'budi.santoso@tokoberkah.com',
        role: Role.owner,
        isActive: true,
        storeName: 'PT Berkah Makmur Sejahtera',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),
    );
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
    required CompensationType? compensationType,
    required int page,
    required int limit,
    required int offset,
  }) async {
    getEmployeesCallCount++;
    if (shouldFail) return Left(NetworkException(failMessage));

    final query = keyword.trim().toLowerCase();
    final filtered = employees.where((emp) {
      if (query.isNotEmpty) {
        final match =
            emp.name.toLowerCase().contains(query) ||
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
        status: dto.isActive
            ? EmploymentStatus.active
            : EmploymentStatus.inactive,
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
        final match =
            user.email.toLowerCase().contains(query) ||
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
      employeeNik: 'SBX-0014',
      shiftId: 'shift-malam',
      shiftName: 'Shift Malam',
      startTime: '22:00',
      endTime: '06:00',
      isOvernight: true,
      employeeId: 'emp-1',
      employeeName: 'Budi Santoso',
    ),
    ShiftAssignment(
      id: 'ros-2',
      date: DateTime(2026, 12, 3),
      employeeNik: 'SBX-0018',
      shiftId: 'shift-pagi',
      shiftName: 'Shift Pagi',
      startTime: '08:00',
      endTime: '16:00',
      isOvernight: false,
      employeeId: 'emp-2',
      employeeName: 'Siti Aminah',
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
      startTime: '22:00',
      endTime: '06:00',
      clockIn: DateTime(2026, 12, 3, 21, 58),
      clockOut: DateTime(2026, 12, 4, 6, 2),
      durationMinutes: 484,
      status: AttendanceStatus.present,
    ),
    AttendanceRecord(
      id: 'att-2',
      employeeId: 'emp-2',
      employeeName: 'Siti Aminah',
      employeeNik: 'SBX-0018',
      date: DateTime(2026, 12, 3),
      shiftName: 'Shift Pagi',
      startTime: '08:00',
      endTime: '16:00',
      clockIn: DateTime(2026, 12, 3, 8, 12),
      clockOut: DateTime(2026, 12, 3, 16, 5),
      durationMinutes: 473,
      status: AttendanceStatus.late,
    ),
    AttendanceRecord(
      id: 'att-3',
      employeeId: 'emp-3',
      employeeName: 'Dewi Kartika',
      employeeNik: 'SBX-0021',
      date: DateTime(2026, 12, 3),
      shiftName: 'Shift Pagi',
      startTime: '08:00',
      endTime: '16:00',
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
    required String? keyword,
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
          employeeNik: item.employeeNik,
          shiftId: item.shiftId,
          shiftName: item.shiftName,
          startTime: item.startTime,
          endTime: item.endTime,
          isOvernight: item.isOvernight,
          employeeId: item.employeeId,
          employeeName: item.employeeName,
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
    required String? keyword,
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

/// Fake Presence Repository untuk pengujian modul presensi karyawan.
class FakePresenceRepository implements PresenceRepository {
  final List<ShiftAssignment> assignments;
  final List<PresenceHistory> histories;
  bool shouldFail = false;
  String failMessage = 'Gagal memproses data presensi';

  FakePresenceRepository({
    List<ShiftAssignment>? initialAssignments,
    List<PresenceHistory>? initialHistories,
  }) : assignments = List<ShiftAssignment>.from(
         initialAssignments ?? defaultAssignments(),
       ),
       histories = List<PresenceHistory>.from(
         initialHistories ?? defaultHistories(),
       );

  static List<ShiftAssignment> defaultAssignments() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return [
      ShiftAssignment(
        id: 'pres-sched-1',
        date: today,
        employeeNik: 'SBX-0014',
        shiftId: 'shift-pagi',
        shiftName: 'Shift Pagi',
        startTime: '08:00',
        endTime: '16:00',
        isOvernight: false,
        employeeId: 'emp-1',
        employeeName: 'Budi Santoso',
      ),
      ShiftAssignment(
        id: 'pres-sched-2',
        date: today.add(const Duration(days: 2)),
        employeeNik: 'SBX-0014',
        shiftId: 'shift-malam',
        shiftName: 'Shift Malam',
        startTime: '22:00',
        endTime: '06:00',
        isOvernight: true,
        employeeId: 'emp-1',
        employeeName: 'Budi Santoso',
      ),
    ];
  }

  static List<PresenceHistory> defaultHistories() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final twoDaysAgo = today.subtract(const Duration(days: 2));
    final threeDaysAgo = today.subtract(const Duration(days: 3));

    return [
      PresenceHistory(
        id: 'hist-1',
        employeeId: 'emp-1',
        date: yesterday,
        shiftId: 'shift-pagi',
        shiftName: 'Shift Pagi',
        shiftHours: '08:00 – 16:00',
        checkIn: DateTime(yesterday.year, yesterday.month, yesterday.day, 8, 2),
        checkOut: DateTime(
          yesterday.year,
          yesterday.month,
          yesterday.day,
          16,
          15,
        ),
        checkInLat: -6.208812,
        checkInLng: 106.845604,
        checkOutLat: -6.208805,
        checkOutLng: 106.845610,
        durationMinutes: 493,
        source: 'GPS',
        status: AttendanceStatus.present,
        note: 'Beres stok gudang pagi',
      ),
      PresenceHistory(
        id: 'hist-2',
        employeeId: 'emp-1',
        date: twoDaysAgo,
        shiftId: 'shift-pagi',
        shiftName: 'Shift Pagi',
        shiftHours: '08:00 – 16:00',
        checkIn: DateTime(
          twoDaysAgo.year,
          twoDaysAgo.month,
          twoDaysAgo.day,
          8,
          25,
        ),
        checkOut: DateTime(
          twoDaysAgo.year,
          twoDaysAgo.month,
          twoDaysAgo.day,
          16,
          10,
        ),
        checkInLat: -6.208812,
        checkInLng: 106.845604,
        checkOutLat: -6.208805,
        checkOutLng: 106.845610,
        durationMinutes: 465,
        source: 'GPS',
        status: AttendanceStatus.late,
        note: 'Macet arah studio',
      ),
      PresenceHistory(
        id: 'hist-3',
        employeeId: 'emp-1',
        date: threeDaysAgo,
        shiftId: 'shift-pagi',
        shiftName: 'Shift Pagi',
        shiftHours: '08:00 – 16:00',
        status: AttendanceStatus.leave,
        note: 'Cuti tahunan disetujui',
      ),
    ];
  }

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  @override
  Future<Either<BaseException, PresenceHistory>> getTodayAttendance(
    DateTime workDate,
  ) async {
    if (shouldFail) return Left(NetworkException(failMessage));
    for (final h in histories) {
      if (_isSameDay(h.date, workDate)) return Right(h);
    }
    return Right(
      PresenceHistory(
        id: '',
        employeeId: 'emp-1',
        date: DateTime(workDate.year, workDate.month, workDate.day),
        shiftName: '',
      ),
    );
  }

  @override
  Future<Either<BaseException, ShiftAssignment>> getTodayShiftAssignment(
    DateTime workDate,
  ) async {
    if (shouldFail) return Left(NetworkException(failMessage));
    ShiftAssignment? today;
    ShiftAssignment? overnightYesterday;
    final yesterday = workDate.subtract(const Duration(days: 1));
    for (final a in assignments) {
      if (_isSameDay(a.date, workDate)) {
        today ??= a;
      } else if (a.isOvernight && _isSameDay(a.date, yesterday)) {
        overnightYesterday ??= a;
      }
    }
    final found = today ?? overnightYesterday;
    if (found != null) return Right(found);
    return Right(
      ShiftAssignment(
        id: '',
        date: DateTime(workDate.year, workDate.month, workDate.day),
        employeeNik: '',
        shiftId: '',
        shiftName: '',
        startTime: '',
        endTime: '',
        isOvernight: false,
        employeeId: 'emp-1',
        employeeName: 'Budi Santoso',
      ),
    );
  }

  @override
  Future<Either<BaseException, BasePagination<ShiftAssignment>>>
  getShiftAssignment({
    required String employeeId,
    required DateTime startDate,
    required DateTime endDate,
    required int limit,
    required int offset,
  }) async {
    if (shouldFail) return Left(NetworkException(failMessage));

    final safeLimit = limit <= 0 ? 10 : limit;
    final page = offset <= 1 ? 1 : offset;
    final filtered = assignments.where((item) {
      if (employeeId.isNotEmpty && item.employeeId != employeeId) {
        return false;
      }
      return true;
    }).toList();

    final paged = filtered
        .skip((page - 1) * safeLimit)
        .take(safeLimit)
        .toList();
    final totalPage = filtered.isEmpty
        ? 1
        : ((filtered.length - 1) ~/ safeLimit) + 1;

    return Right(
      BasePagination(
        data: paged,
        total: filtered.length,
        limit: safeLimit,
        currentPage: page,
        totalPage: totalPage,
        count: paged.length,
      ),
    );
  }

  @override
  Future<Either<BaseException, BasePagination<PresenceHistory>>>
  getPresenceHistory({
    required String? employeeId,
    required String? shiftId,
    required PresenceHistoryStatus? status,
    required DateTime? startDate,
    required DateTime? endDate,
    required int limit,
    required int offset,
  }) async {
    if (shouldFail) return Left(NetworkException(failMessage));

    final safeLimit = limit <= 0 ? 10 : limit;
    final page = offset <= 1 ? 1 : offset;
    final filtered = histories.where((item) {
      if (employeeId != null &&
          employeeId.isNotEmpty &&
          item.employeeId.isNotEmpty &&
          item.employeeId != employeeId) {
        return false;
      }
      if (status != null && item.status.name != status.name) {
        return false;
      }
      return true;
    }).toList();

    final paged = filtered
        .skip((page - 1) * safeLimit)
        .take(safeLimit)
        .toList();
    final totalPage = filtered.isEmpty
        ? 1
        : ((filtered.length - 1) ~/ safeLimit) + 1;

    return Right(
      BasePagination(
        data: paged,
        total: filtered.length,
        limit: safeLimit,
        currentPage: page,
        totalPage: totalPage,
        count: paged.length,
      ),
    );
  }

  @override
  Future<Either<BaseException, PresenceHistory>> getPresenceDetailById(
    String id,
  ) async {
    if (shouldFail) return Left(NetworkException(failMessage));
    final found = histories.firstWhere(
      (h) => h.id == id,
      orElse: () => PresenceHistory(
        id: id,
        date: DateTime.now(),
        shiftName: 'Shift Pagi',
        shiftHours: '08:00 – 16:00',
        status: AttendanceStatus.present,
      ),
    );
    return Right(found);
  }

  @override
  Future<Either<BaseException, PresenceHistory>> checkIn({
    required double lat,
    required double long,
    required bool isMockLocation,
    bool rejectMock = false,
    required String? notes,
  }) async {
    if (shouldFail) return Left(NetworkException(failMessage));
    final now = DateTime.now();
    final created = PresenceHistory(
      id: 'pres-${now.microsecondsSinceEpoch}',
      employeeId: 'emp-1',
      date: DateTime(now.year, now.month, now.day),
      shiftId: 'shift-pagi',
      shiftName: 'Shift Pagi',
      shiftHours: '08:00 – 16:00',
      checkIn: now,
      checkOut: null,
      checkInLat: lat,
      checkInLng: long,
      source: 'GPS',
      status: AttendanceStatus.present,
      note: notes,
      isToday: true,
    );
    histories.insert(0, created);
    return Right(created);
  }

  @override
  Future<Either<BaseException, PresenceHistory>> checkout({
    required double lat,
    required double long,
    required bool isMockLocation,
    bool rejectMock = false,
    required String? notes,
  }) async {
    if (shouldFail) return Left(NetworkException(failMessage));
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final idx = histories.indexWhere(
      (h) =>
          h.isPendingCheckOut ||
          (h.date.year == today.year &&
              h.date.month == today.month &&
              h.date.day == today.day),
    );
    final checkInAt = idx >= 0
        ? (histories[idx].checkIn ?? now)
        : now.subtract(const Duration(hours: 8));
    final durationMinutes = now.difference(checkInAt).inMinutes;
    final completed = PresenceHistory(
      id: idx >= 0 ? histories[idx].id : 'pres-${now.microsecondsSinceEpoch}',
      employeeId: 'emp-1',
      date: today,
      shiftId: 'shift-pagi',
      shiftName: 'Shift Pagi',
      shiftHours: '08:00 – 16:00',
      checkIn: checkInAt,
      checkOut: now,
      checkInLat: idx >= 0 ? histories[idx].checkInLat : lat,
      checkInLng: idx >= 0 ? histories[idx].checkInLng : long,
      checkOutLat: lat,
      checkOutLng: long,
      durationMinutes: durationMinutes < 0 ? 0 : durationMinutes,
      source: 'GPS',
      status: AttendanceStatus.present,
      note: notes ?? (idx >= 0 ? histories[idx].note : null),
      isToday: true,
    );
    if (idx >= 0) {
      histories[idx] = completed;
    } else {
      histories.insert(0, completed);
    }
    return Right(completed);
  }

  @override
  Future<Either<BaseException, PresenceHistory>> manualAttendanceCreation({
    required String employeeId,
    required DateTime workDate,
    required String? shiftId,
    required PresenceHistoryStatus status,
    required String? notes,
  }) async {
    if (shouldFail) return Left(NetworkException(failMessage));
    final created = PresenceHistory(
      id: 'pres-manual-${workDate.millisecondsSinceEpoch}',
      employeeId: employeeId,
      date: workDate,
      shiftId: shiftId,
      shiftName: 'Shift Pagi',
      shiftHours: '08:00 – 16:00',
      checkIn: workDate,
      source: 'Manual',
      status: AttendanceStatus.fromValue(status.name),
      note: notes,
    );
    histories.insert(0, created);
    return Right(created);
  }

  @override
  Future<Either<BaseException, PresenceHistory>> adjustAttendanceRecord({
    PresenceHistoryStatus? status,
    String? notes,
  }) async {
    if (shouldFail) return Left(NetworkException(failMessage));
    return Right(
      PresenceHistory(
        id: 'pres-adj',
        date: DateTime.now(),
        shiftName: 'Shift Pagi',
        shiftHours: '08:00 – 16:00',
        status: AttendanceStatus.fromValue(
          (status ?? PresenceHistoryStatus.present).name,
        ),
        note: notes,
      ),
    );
  }
}

/// Fake Piece Rate Repository untuk pengujian modul Produksi Borongan.
class FakePieceRateRepository implements PieceRateRepository {
  final List<PieceRateItem> items;
  final List<PieceRateEntry> entries;
  bool shouldFail = false;
  String failMessage = 'Gagal memuat data borongan';

  FakePieceRateRepository({
    List<PieceRateItem>? initialItems,
    List<PieceRateEntry>? initialEntries,
  }) : items = List<PieceRateItem>.from(initialItems ?? defaultItems),
       entries = List<PieceRateEntry>.from(initialEntries ?? defaultEntries);

  static final List<PieceRateItem> defaultItems = [
    const PieceRateItem(
      id: 'item-tas-ransel',
      code: 'TAS-RANSEL-01',
      name: 'Tas Ransel Kulit',
      description: 'Tas ransel custom kulit sapi asli',
      rate: 45000,
      unit: 'pcs',
      isActive: true,
    ),
    const PieceRateItem(
      id: 'item-tote-bag',
      code: 'TOTE-KANVAS-02',
      name: 'Tote Bag Kanvas',
      description: 'Tote bag kanvas premium full resleting',
      rate: 30000,
      unit: 'pcs',
      isActive: true,
    ),
    const PieceRateItem(
      id: 'item-dompet',
      code: 'DMPT-KULIT-03',
      name: 'Dompet Kulit Lipat',
      description: 'Dompet kulit lipat bifold jahitan tangan',
      rate: 15000,
      unit: 'pcs',
      isActive: false,
    ),
  ];

  static final List<PieceRateEntry> defaultEntries = _buildDefaultEntries();

  static List<PieceRateEntry> _buildDefaultEntries() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return [
      PieceRateEntry(
        id: 'entry-1',
        employeeId: 'emp-1',
        employeeName: 'Budi Santoso',
        employeeNik: 'SBX-0014',
        employeeCompensationType: CompensationType.hybrid,
        itemId: 'item-tas-ransel',
        itemName: 'Tas Ransel Kulit',
        itemCode: 'TAS-RANSEL-01',
        itemUnit: 'pcs',
        workDate: today,
        quantity: 24,
        rate: 45000,
        totalAmount: 1080000,
        notes: 'Batch pagi selesai',
      ),
      PieceRateEntry(
        id: 'entry-2',
        employeeId: 'emp-2',
        employeeName: 'Siti Aminah',
        employeeNik: 'SBX-0018',
        employeeCompensationType: CompensationType.performance,
        itemId: 'item-tote-bag',
        itemName: 'Tote Bag Kanvas',
        itemCode: 'TOTE-KANVAS-02',
        itemUnit: 'pcs',
        workDate: today.subtract(const Duration(days: 1)),
        quantity: 36,
        rate: 30000,
        totalAmount: 1080000,
      ),
    ];
  }

  static const Map<String, (String, String, CompensationType)> _employeeInfo = {
    'emp-1': ('Budi Santoso', 'SBX-0014', CompensationType.hybrid),
    'emp-2': ('Siti Aminah', 'SBX-0018', CompensationType.performance),
    'emp-3': ('Dewi Kartika', 'SBX-0021', CompensationType.fixed),
  };

  BasePagination<T> _page<T>(List<T> all, int page, int limit) {
    final total = all.length;
    final start = (page - 1) * limit;
    final slice = start >= total
        ? <T>[]
        : all.sublist(start, start + limit > total ? total : start + limit);
    return BasePagination<T>(
      data: slice,
      total: total,
      limit: limit,
      currentPage: page,
      totalPage: total == 0 ? 0 : (total + limit - 1) ~/ limit,
      count: slice.length,
    );
  }

  @override
  Future<Either<BaseException, BasePagination<PieceRateItem>>> getItems({
    required String search,
    required bool? isActive,
    required int page,
    required int limit,
  }) async {
    if (shouldFail) return Left(NetworkException(failMessage));
    final q = search.trim().toLowerCase();
    final filtered = items.where((item) {
      if (isActive != null && item.isActive != isActive) return false;
      if (q.isEmpty) return true;
      return item.name.toLowerCase().contains(q) ||
          item.code.toLowerCase().contains(q) ||
          item.description.toLowerCase().contains(q);
    }).toList();
    return Right(_page(filtered, page, limit));
  }

  @override
  Future<Either<BaseException, PieceRateItem>> createItem(
    PieceRateItem item,
  ) async {
    if (shouldFail) return Left(NetworkException(failMessage));
    final created = item.copyWith(id: 'item-${items.length + 1}');
    items.insert(0, created);
    return Right(created);
  }

  @override
  Future<Either<BaseException, PieceRateItem>> updateItem(
    PieceRateItem item,
  ) async {
    if (shouldFail) return Left(NetworkException(failMessage));
    final index = items.indexWhere((e) => e.id == item.id);
    if (index < 0) return Left(DataException('Piece rate item not found'));
    items[index] = item;
    return Right(item);
  }

  @override
  Future<Either<BaseException, String>> deleteItem(String id) async {
    if (shouldFail) return Left(NetworkException(failMessage));
    if (entries.any((e) => e.itemId == id)) {
      return Left(
        DataException(
          'Cannot delete item because work entries exist. Deactivate it instead by setting is_active to false.',
        ),
      );
    }
    items.removeWhere((e) => e.id == id);
    return Right(id);
  }

  @override
  Future<Either<BaseException, PieceRateEntryPage>> getEntries({
    required String? employeeId,
    required String? itemId,
    required DateTime? startDate,
    required DateTime? endDate,
    required String search,
    required int page,
    required int limit,
  }) async {
    if (shouldFail) return Left(NetworkException(failMessage));
    final q = search.trim().toLowerCase();
    final filtered = entries.where((entry) {
      if (employeeId != null && entry.employeeId != employeeId) return false;
      if (itemId != null && entry.itemId != itemId) return false;
      if (startDate != null &&
          entry.workDate.isBefore(
            DateTime(startDate.year, startDate.month, startDate.day),
          )) {
        return false;
      }
      if (endDate != null &&
          entry.workDate.isAfter(
            DateTime(endDate.year, endDate.month, endDate.day, 23, 59, 59),
          )) {
        return false;
      }
      if (q.isEmpty) return true;
      return entry.employeeName.toLowerCase().contains(q) ||
          entry.employeeNik.toLowerCase().contains(q) ||
          entry.itemName.toLowerCase().contains(q) ||
          entry.itemCode.toLowerCase().contains(q) ||
          (entry.notes ?? '').toLowerCase().contains(q);
    }).toList()..sort((a, b) => b.workDate.compareTo(a.workDate));
    return Right(
      PieceRateEntryPage(
        pagination: _page(filtered, page, limit),
        totalQuantity: filtered.fold(0.0, (s, e) => s + e.quantity),
        totalAmount: filtered.fold(0.0, (s, e) => s + e.totalAmount),
      ),
    );
  }

  PieceRateEntry _entryFromDraft(String id, BulkEntryDraft draft) {
    PieceRateItem? item;
    for (final candidate in items) {
      if (candidate.id == draft.itemId) item = candidate;
    }
    final info = _employeeInfo[draft.employeeId];
    final rate = draft.rate ?? item?.rate ?? 0;
    return PieceRateEntry(
      id: id,
      employeeId: draft.employeeId,
      employeeName: info?.$1 ?? 'Karyawan',
      employeeNik: info?.$2 ?? '',
      employeeCompensationType: info?.$3 ?? CompensationType.fixed,
      itemId: draft.itemId,
      itemName: item?.name ?? '',
      itemCode: item?.code ?? '',
      itemUnit: item?.unit ?? 'pcs',
      itemImage: item?.image,
      workDate: draft.workDate,
      quantity: draft.quantity,
      rate: rate,
      totalAmount: draft.quantity * rate,
      notes: draft.notes,
    );
  }

  @override
  Future<Either<BaseException, PieceRateEntry>> createEntry(
    BulkEntryDraft draft,
  ) async {
    if (shouldFail) return Left(NetworkException(failMessage));
    final created = _entryFromDraft('entry-${entries.length + 1}', draft);
    entries.insert(0, created);
    return Right(created);
  }

  @override
  Future<Either<BaseException, int>> bulkCreateEntries(
    List<BulkEntryDraft> drafts,
  ) async {
    if (shouldFail) return Left(NetworkException(failMessage));
    var n = entries.length;
    for (final draft in drafts) {
      entries.insert(0, _entryFromDraft('entry-${++n}', draft));
    }
    return Right(drafts.length);
  }

  @override
  Future<Either<BaseException, PieceRateEntry>> updateEntry(
    String id,
    BulkEntryDraft draft,
  ) async {
    if (shouldFail) return Left(NetworkException(failMessage));
    final index = entries.indexWhere((e) => e.id == id);
    if (index < 0) return Left(DataException('Piece rate entry not found'));
    final updated = _entryFromDraft(id, draft);
    entries[index] = updated;
    return Right(updated);
  }

  @override
  Future<Either<BaseException, String>> deleteEntry(String id) async {
    if (shouldFail) return Left(NetworkException(failMessage));
    entries.removeWhere((e) => e.id == id);
    return Right(id);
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
  PresenceProvider? presenceProvider,
  PieceRateProvider? pieceRateProvider,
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
      if (presenceProvider != null)
        ChangeNotifierProvider<PresenceProvider>.value(value: presenceProvider)
      else
        ChangeNotifierProvider(
          create: (_) => PresenceProvider(repository: FakePresenceRepository()),
        ),
      if (pieceRateProvider != null)
        ChangeNotifierProvider<PieceRateProvider>.value(
          value: pieceRateProvider,
        )
      else
        ChangeNotifierProvider(
          create: (_) =>
              PieceRateProvider(repository: FakePieceRateRepository()),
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
