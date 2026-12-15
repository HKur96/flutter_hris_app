import 'package:flutter/material.dart';
import 'package:flutter_hris_app/core/config/enum.dart';
import 'package:flutter_hris_app/modules/auth/domain/entity/user.dart';
import 'package:flutter_hris_app/modules/auth/presentation/provider/auth_provider.dart';
import 'package:flutter_hris_app/modules/piece_rate/presentation/screen/my_piece_rate_screen.dart';
import 'package:flutter_hris_app/modules/shell/presentation/admin_shell.dart';
import 'package:flutter_hris_app/modules/shell/presentation/employee_shell.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/test_helpers.dart';

void main() {
  setUpAll(() {
    setupTestEnvironment();
  });

  Future<void> setViewport(WidgetTester tester, Size size) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  Future<AuthProvider> createLoggedInAdminAuth({bool isShift = true}) async {
    final repo = FakeAuthRepository();
    repo.users['owner@sixbox.id'] = User(
      id: 'owner-1',
      name: 'Ahmad Wijaya',
      employeeId: 'emp-owner',
      email: 'owner@sixbox.id',
      role: Role.owner,
      isActive: true,
      storeName: 'Sixbox Tailor Studio',
      isShift: isShift,
      createdAt: DateTime(2026, 1, 1),
      updatedAt: DateTime(2026, 1, 1),
    );
    final authProvider = AuthProvider(repository: repo);
    await authProvider.login('owner@sixbox.id', 'secret123');
    return authProvider;
  }

  group('AdminShell Navigation Tests', () {
    testWidgets(
      'Mobile memakai BottomNavigationBar tanpa Drawer, dan menu Lainnya menampilkan opsi tambahan',
      (tester) async {
        const mobileSize = Size(390, 844);
        await setViewport(tester, mobileSize);
        final authProvider = await createLoggedInAdminAuth(isShift: true);

        await tester.pumpWidget(
          createTestApp(
            authProvider: authProvider,
            screenSize: mobileSize,
            child: const AdminShell(),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(Drawer), findsNothing);
        expect(find.byIcon(Icons.menu), findsNothing);
        expect(find.byType(BottomNavigationBar), findsOneWidget);

        final bottomNav = tester.widget<BottomNavigationBar>(
          find.byType(BottomNavigationBar),
        );
        expect(bottomNav.currentIndex, 0);
        expect(bottomNav.items.length, 5);
        expect(bottomNav.items.map((item) => item.label).toList(), [
          'Beranda',
          'Karyawan',
          'Shift & Presensi',
          'Approval',
          'Lainnya',
        ]);

        // Berpindah ke tab Karyawan
        await tester.tap(find.text('Karyawan'));
        await tester.pumpAndSettle();
        expect(find.text('Karyawan & Akun'), findsOneWidget);
        expect(
          tester
              .widget<BottomNavigationBar>(find.byType(BottomNavigationBar))
              .currentIndex,
          1,
        );

        // Membuka sheet Menu Lainnya dan memilih Payroll
        await tester.tap(find.text('Lainnya'));
        await tester.pumpAndSettle();
        expect(find.text('Menu Lainnya'), findsOneWidget);
        expect(find.text('Borongan'), findsWidgets);
        expect(find.text('Payroll'), findsOneWidget);
        expect(find.text('Pengaturan'), findsOneWidget);

        await tester.tap(find.text('Payroll'));
        await tester.pumpAndSettle();
        expect(find.text('Menu Lainnya'), findsNothing);
        expect(
          tester
              .widget<BottomNavigationBar>(find.byType(BottomNavigationBar))
              .currentIndex,
          4,
        );
      },
    );

    testWidgets(
      'Desktop menampilkan sidebar tanpa BottomNavigationBar dan tanpa Drawer',
      (tester) async {
        const desktopSize = Size(1280, 900);
        await setViewport(tester, desktopSize);
        final authProvider = await createLoggedInAdminAuth(isShift: false);

        await tester.pumpWidget(
          createTestApp(
            authProvider: authProvider,
            screenSize: desktopSize,
            child: const AdminShell(),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(BottomNavigationBar), findsNothing);
        expect(find.byType(Drawer), findsNothing);
        expect(find.byIcon(Icons.menu), findsNothing);
        expect(find.text('Pengaturan'), findsOneWidget);
      },
    );
  });

  group('EmployeeShell Navigation Tests', () {
    testWidgets(
      'Mobile memakai BottomNavigationBar tanpa Drawer dan tombol logout tetap tersedia',
      (tester) async {
        const mobileSize = Size(390, 844);
        await setViewport(tester, mobileSize);
        var logoutTapped = false;

        await tester.pumpWidget(
          createTestApp(
            screenSize: mobileSize,
            child: EmployeeShell(onLogout: () => logoutTapped = true),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(Drawer), findsNothing);
        expect(find.byIcon(Icons.menu), findsNothing);
        expect(find.byType(BottomNavigationBar), findsOneWidget);

        final bottomNav = tester.widget<BottomNavigationBar>(
          find.byType(BottomNavigationBar),
        );
        expect(bottomNav.currentIndex, 0);
        expect(bottomNav.items.map((item) => item.label).toList(), [
          'Beranda',
          'Presensi',
          'Borongan',
          'Lembur',
          'Cuti & Izin',
          'Slip Gaji',
          'Profil',
        ]);

        await tester.tap(find.text('Borongan'));
        await tester.pumpAndSettle();
        expect(
          tester
              .widget<BottomNavigationBar>(find.byType(BottomNavigationBar))
              .currentIndex,
          2,
        );
        expect(find.byType(MyPieceRateView), findsOneWidget);
        expect(find.text('Hasil Borongan Saya'), findsOneWidget);

        await tester.tap(find.text('Cuti & Izin'));
        await tester.pumpAndSettle();
        expect(
          tester
              .widget<BottomNavigationBar>(find.byType(BottomNavigationBar))
              .currentIndex,
          4,
        );

        await tester.tap(find.byIcon(Icons.logout));
        await tester.pumpAndSettle();
        expect(logoutTapped, isTrue);
      },
    );

    testWidgets(
      'Desktop menampilkan sidebar tanpa BottomNavigationBar dan tanpa Drawer',
      (tester) async {
        const desktopSize = Size(1280, 900);
        await setViewport(tester, desktopSize);

        await tester.pumpWidget(
          createTestApp(screenSize: desktopSize, child: const EmployeeShell()),
        );
        await tester.pumpAndSettle();

        expect(find.byType(BottomNavigationBar), findsNothing);
        expect(find.byType(Drawer), findsNothing);
        expect(find.byIcon(Icons.menu), findsNothing);
        expect(find.text('Cuti & Izin'), findsOneWidget);
        expect(find.text('Hasil Borongan'), findsOneWidget);
        expect(find.text('Keluar'), findsOneWidget);
      },
    );
  });
}
