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
import 'package:flutter_hris_app/core/config/base_exception.dart';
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

// =============================================================================
// TEST APP WRAPPER BUILDER
// =============================================================================

Widget createTestApp({
  required Widget child,
  AuthProvider? authProvider,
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
