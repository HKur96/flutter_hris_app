import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import 'package:flutter_hris_app/core/auth/auth_provider.dart';
import 'package:flutter_hris_app/core/auth/auth_repository.dart';
import 'package:flutter_hris_app/core/auth/user.dart';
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

  FakeAuthRepository();

  @override
  Future<Either<BaseException, User>> loginUser(
    String email,
    String password,
  ) async {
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
