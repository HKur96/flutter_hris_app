import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_hris_app/core/config/app_constants.dart';
import 'package:flutter_hris_app/modules/auth/presentation/provider/auth_provider.dart';
import 'package:flutter_hris_app/modules/auth/presentation/screen/login_screen.dart';
import '../../helpers/test_helpers.dart';

void main() {
  setUpAll(() {
    setupTestEnvironment();
  });

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
  });

  Future<void> setViewport(WidgetTester tester, Size size) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  group('AuthProvider.login Unit Tests', () {
    test('login berhasil mengembalikan User dan mereset loading state',
        () async {
      final fakeRepo = FakeAuthRepository();
      final authProvider = AuthProvider(repository: fakeRepo);

      final loadingStates = <bool>[];
      authProvider.addListener(() {
        loadingStates.add(authProvider.isLoadingLogin);
      });

      final user = await authProvider.login('admin@sixbox.id', 'secret123');

      expect(user, isNotNull);
      expect(authProvider.user?.email, 'admin@sixbox.id');
      expect(authProvider.errorMessage, isNull);
      expect(authProvider.isLoadingLogin, isFalse);
      expect(loadingStates, containsAllInOrder([true, false]));
      expect(fakeRepo.loginCallCount, 1);
    });

    test('login gagal mengembalikan null dan mengisi errorMessage', () async {
      final fakeRepo = FakeAuthRepository()
        ..shouldFail = true
        ..failMessage = 'Email atau kata sandi salah';
      final authProvider = AuthProvider(repository: fakeRepo);

      final user = await authProvider.login('admin@sixbox.id', 'wrong');

      expect(user, isNull);
      expect(authProvider.user, isNull);
      expect(authProvider.errorMessage, 'Email atau kata sandi salah');
      expect(authProvider.isLoadingLogin, isFalse);
    });
  });

  group('LoginScreen Widget Tests', () {
    testWidgets(
      'Menampilkan komponen form login dan toggle visibilitas kata sandi berfungsi',
      (tester) async {
        await setViewport(tester, const Size(1280, 900));
        final authProvider = AuthProvider(repository: FakeAuthRepository());

        await tester.pumpWidget(
          createTestApp(
            authProvider: authProvider,
            screenSize: const Size(1280, 900),
            child: const LoginScreen(),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Masuk ke Akun Anda'), findsOneWidget);
        expect(find.text('Email'), findsOneWidget);
        expect(find.text('Kata Sandi'), findsOneWidget);
        expect(find.text('Masuk'), findsOneWidget);

        // Default kata sandi tertutup
        final passwordFieldBefore = tester.widget<TextField>(
          find.descendant(
            of: find.widgetWithText(TextFormField, 'Masukkan kata sandi'),
            matching: find.byType(TextField),
          ),
        );
        expect(passwordFieldBefore.obscureText, isTrue);

        await tester.tap(find.byIcon(Icons.visibility_off_outlined));
        await tester.pumpAndSettle();

        final passwordFieldAfter = tester.widget<TextField>(
          find.descendant(
            of: find.widgetWithText(TextFormField, 'Masukkan kata sandi'),
            matching: find.byType(TextField),
          ),
        );
        expect(passwordFieldAfter.obscureText, isFalse);
      },
    );

    testWidgets(
      'Validasi form menolak email kosong, format email salah, dan kata sandi kosong',
      (tester) async {
        await setViewport(tester, const Size(390, 844));
        final fakeRepo = FakeAuthRepository();
        final authProvider = AuthProvider(repository: fakeRepo);

        await tester.pumpWidget(
          createTestApp(
            authProvider: authProvider,
            screenSize: const Size(390, 844),
            child: const LoginScreen(),
          ),
        );
        await tester.pumpAndSettle();

        // Submit dalam keadaan kosong
        await tester.tap(find.text('Masuk'));
        await tester.pumpAndSettle();

        expect(find.text('email wajib diisi'), findsOneWidget);
        expect(find.text('Kata sandi wajib diisi'), findsOneWidget);
        expect(fakeRepo.loginCallCount, 0);

        // Isi email dengan format tidak valid
        await tester.enterText(
          find.widgetWithText(TextFormField, 'nama@perusahaan.com'),
          'budi-tanpa-domain',
        );
        await tester.enterText(
          find.widgetWithText(TextFormField, 'Masukkan kata sandi'),
          'password123',
        );
        await tester.tap(find.text('Masuk'));
        await tester.pumpAndSettle();

        expect(find.text('email tidak valid'), findsOneWidget);
        expect(fakeRepo.loginCallCount, 0);
      },
    );

    testWidgets(
      'Login sukses sebagai Admin/Owner menavigasi ke AdminShell tanpa trim password',
      (tester) async {
        await setViewport(tester, const Size(1280, 900));
        final fakeRepo = FakeAuthRepository();
        final authProvider = AuthProvider(repository: fakeRepo);

        await tester.pumpWidget(
          createTestApp(
            authProvider: authProvider,
            screenSize: const Size(1280, 900),
            routes: {
              AppConstants.kRouteAdminShell: (_) => const Scaffold(
                    body: Center(child: Text('Admin Shell Route')),
                  ),
              AppConstants.kRouteEmployeeShell: (_) => const Scaffold(
                    body: Center(child: Text('Employee Shell Route')),
                  ),
            },
            child: const LoginScreen(),
          ),
        );
        await tester.pumpAndSettle();

        await tester.enterText(
          find.widgetWithText(TextFormField, 'nama@perusahaan.com'),
          '  owner@sixbox.id  ',
        );
        await tester.enterText(
          find.widgetWithText(TextFormField, 'Masukkan kata sandi'),
          'pass with space ',
        );
        await tester.tap(find.text('Masuk'));
        await tester.pumpAndSettle();

        expect(fakeRepo.loginCallCount, 1);
        expect(fakeRepo.lastLoginEmail, 'owner@sixbox.id');
        expect(fakeRepo.lastLoginPassword, 'pass with space ');
        expect(find.text('Admin Shell Route'), findsOneWidget);
      },
    );

    testWidgets(
      'Login sukses sebagai Employee menavigasi ke EmployeeShell',
      (tester) async {
        await setViewport(tester, const Size(390, 844));
        final fakeRepo = FakeAuthRepository();
        final authProvider = AuthProvider(repository: fakeRepo);

        await tester.pumpWidget(
          createTestApp(
            authProvider: authProvider,
            screenSize: const Size(390, 844),
            routes: {
              AppConstants.kRouteAdminShell: (_) => const Scaffold(
                    body: Center(child: Text('Admin Shell Route')),
                  ),
              AppConstants.kRouteEmployeeShell: (_) => const Scaffold(
                    body: Center(child: Text('Employee Shell Route')),
                  ),
            },
            child: const LoginScreen(),
          ),
        );
        await tester.pumpAndSettle();

        await tester.enterText(
          find.widgetWithText(TextFormField, 'nama@perusahaan.com'),
          'staff@sixbox.id',
        );
        await tester.enterText(
          find.widgetWithText(TextFormField, 'Masukkan kata sandi'),
          'secret123',
        );
        await tester.tap(find.text('Masuk'));
        await tester.pumpAndSettle();

        expect(find.text('Employee Shell Route'), findsOneWidget);
        expect(find.text('Admin Shell Route'), findsNothing);
      },
    );

    testWidgets(
      'Login gagal menampilkan banner error dan tetap berada di LoginScreen',
      (tester) async {
        await setViewport(tester, const Size(1280, 900));
        final fakeRepo = FakeAuthRepository()
          ..shouldFail = true
          ..failMessage = 'Email atau kata sandi salah.';
        final authProvider = AuthProvider(repository: fakeRepo);

        await tester.pumpWidget(
          createTestApp(
            authProvider: authProvider,
            screenSize: const Size(1280, 900),
            child: const LoginScreen(),
          ),
        );
        await tester.pumpAndSettle();

        await tester.enterText(
          find.widgetWithText(TextFormField, 'nama@perusahaan.com'),
          'owner@sixbox.id',
        );
        await tester.enterText(
          find.widgetWithText(TextFormField, 'Masukkan kata sandi'),
          'salah',
        );
        await tester.tap(find.text('Masuk'));
        await tester.pumpAndSettle();

        expect(find.text('Email atau kata sandi salah.'), findsOneWidget);
        expect(find.byType(LoginScreen), findsOneWidget);
      },
    );

    testWidgets(
      'Menampilkan indikator loading dan mencegah double-submit saat proses login berjalan',
      (tester) async {
        await setViewport(tester, const Size(1280, 900));
        final fakeRepo = FakeAuthRepository()
          ..artificialDelay = const Duration(milliseconds: 250);
        final authProvider = AuthProvider(repository: fakeRepo);

        await tester.pumpWidget(
          createTestApp(
            authProvider: authProvider,
            screenSize: const Size(1280, 900),
            routes: {
              AppConstants.kRouteAdminShell: (_) => const Scaffold(
                    body: Center(child: Text('Admin Shell Route')),
                  ),
            },
            child: const LoginScreen(),
          ),
        );
        await tester.pumpAndSettle();

        await tester.enterText(
          find.widgetWithText(TextFormField, 'nama@perusahaan.com'),
          'owner@sixbox.id',
        );
        await tester.enterText(
          find.widgetWithText(TextFormField, 'Masukkan kata sandi'),
          'secret123',
        );

        await tester.tap(find.text('Masuk'));
        await tester.pump();

        expect(find.byType(CircularProgressIndicator), findsOneWidget);

        // Tap tombol saat loading tidak memicu request kedua
        await tester.tap(find.byType(ElevatedButton));
        await tester.pump();
        expect(fakeRepo.loginCallCount, 1);

        await tester.pumpAndSettle();
        expect(find.text('Admin Shell Route'), findsOneWidget);
      },
    );
  });
}
