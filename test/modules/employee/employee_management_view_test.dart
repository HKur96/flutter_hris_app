import 'package:flutter/material.dart';
import 'package:flutter_hris_app/core/config/enum.dart';
import 'package:flutter_hris_app/modules/auth/domain/entity/user.dart';
import 'package:flutter_hris_app/modules/auth/presentation/provider/auth_provider.dart';
import 'package:flutter_hris_app/modules/employee/domain/entity/employee.dart';
import 'package:flutter_hris_app/modules/employee/domain/entity/employee_user.dart';
import 'package:flutter_hris_app/modules/employee/presentation/provider/employee_provider.dart';
import 'package:flutter_hris_app/modules/employee/presentation/screen/employee_management_view.dart';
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

  group('EmployeeManagementView Tests', () {
    testWidgets(
      'Mobile merender card list, filter chip, pencarian, dan perpindahan tab Akun Login tanpa overflow',
      (tester) async {
        const mobileSize = Size(390, 844);
        await setViewport(tester, mobileSize);

        await tester.pumpWidget(
          createTestApp(
            screenSize: mobileSize,
            child: const EmployeeManagementScreen(),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Karyawan & Akun'), findsOneWidget);
        expect(find.text('Tambah Karyawan'), findsOneWidget);
        expect(find.byType(DataTable), findsNothing);
        expect(find.text('Semua (4)'), findsOneWidget);
        expect(find.text('Budi Santoso'), findsOneWidget);
        expect(find.text('Siti Aminah'), findsOneWidget);

        // Filter chip Borongan
        await tester.ensureVisible(find.text('Borongan').first);
        await tester.tap(find.text('Borongan').first);
        await tester.pumpAndSettle();
        expect(find.text('Siti Aminah'), findsOneWidget);
        expect(find.text('Budi Santoso'), findsNothing);

        // Kembali ke Semua lalu cari NIK
        await tester.ensureVisible(find.text('Semua (4)'));
        await tester.tap(find.text('Semua (4)'));
        await tester.pumpAndSettle();
        await tester.enterText(find.byType(TextField), 'SBX-0021');
        await tester.pumpAndSettle();
        expect(find.text('Dewi Kartika'), findsOneWidget);
        expect(find.text('Budi Santoso'), findsNothing);

        // Pencarian kosong menampilkan empty state
        await tester.enterText(find.byType(TextField), 'TIDAKADA');
        await tester.pumpAndSettle();
        expect(find.text('Belum ada data karyawan'), findsOneWidget);

        // Pindah ke tab Akun Login
        await tester.tap(find.text('Akun Login'));
        await tester.pumpAndSettle();
        expect(find.text('Tambah Karyawan'), findsOneWidget);
        expect(find.text('ahmad.wijaya@sixboxtailor.id'), findsOneWidget);
        expect(find.text('hendra.putra@sixboxtailor.id'), findsOneWidget);
      },
    );

    testWidgets(
      'Desktop merender DataTable karyawan & akun login serta mendukung aksi status akun',
      (tester) async {
        const desktopSize = Size(1280, 900);
        await setViewport(tester, desktopSize);

        final authProvider = AuthProvider(repository: FakeAuthRepository())
          ..setUser(
            User(
              id: 'usr-1',
              name: 'Ahmad Wijaya',
              employeeId: 'emp-owner',
              email: 'ahmad.wijaya@sixboxtailor.id',
              role: Role.owner,
              isActive: true,
              storeName: 'Sixbox Tailor',
              createdAt: DateTime(2026, 1, 1),
              updatedAt: DateTime(2026, 1, 1),
            ),
          );

        await tester.pumpWidget(
          createTestApp(
            authProvider: authProvider,
            screenSize: desktopSize,
            child: const EmployeeManagementScreen(),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Tambah Karyawan'), findsOneWidget);
        expect(find.byType(DataTable), findsOneWidget);
        expect(find.text('Dept: Semua'), findsOneWidget);
        expect(find.text('Budi Santoso'), findsOneWidget);
        expect(find.text('Buat Akun'), findsWidgets); // untuk karyawan tanpa akun tertaut

        // Buka Detail Budi Santoso (inline Web detail view)
        await tester.ensureVisible(find.text('Detail').first);
        await tester.tap(find.text('Detail').first);
        await tester.pumpAndSettle();
        expect(find.text('NIK: SBX-0014'), findsOneWidget);
        expect(find.text('Skema Penggajian'), findsOneWidget);
        expect(find.text('Akun Akses Aplikasi'), findsOneWidget);
        await tester.tap(find.text('Kembali ke Karyawan'));
        await tester.pumpAndSettle();

        // Pindah ke tab Akun Login
        await tester.tap(find.text('Akun Login'));
        await tester.pumpAndSettle();
        expect(find.text('Tambah Karyawan'), findsOneWidget);
        expect(find.text('Akun Anda'), findsOneWidget);

        // Nonaktifkan akun Hendra Putra
        await tester.ensureVisible(find.text('Nonaktifkan').first);
        await tester.tap(find.text('Nonaktifkan').first);
        await tester.pumpAndSettle();
        expect(find.text('Nonaktif'), findsWidgets);
      },
    );

    testWidgets(
      'RBAC canManage false menyembunyikan CTA tambah dan aksi edit',
      (tester) async {
        const desktopSize = Size(1280, 900);
        await setViewport(tester, desktopSize);

        await tester.pumpWidget(
          createTestApp(
            screenSize: desktopSize,
            child: const EmployeeManagementScreen(canManage: false),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Tambah Karyawan'), findsNothing);
        expect(find.text('Edit'), findsNothing);
        expect(find.text('Detail'), findsWidgets);
      },
    );

    List<Employee> generateEmployees(int count) {
      return List.generate(count, (i) {
        final number = i + 1;
        return Employee(
          id: 'emp-$number',
          nik: 'SBX-${number.toString().padLeft(4, '0')}',
          name: 'Karyawan $number',
          email: 'karyawan$number@sixboxtailor.id',
          phone: '08120000$number',
          department: 'Produksi',
          position: 'Penjahit',
          joinDate: DateTime(2026, 1, 1),
          status: EmploymentStatus.active,
          baseSalary: 2500000,
          compensationType: CompensationType.fixed,
          createdAt: DateTime(2026, 1, 1),
          updatedAt: DateTime(2026, 1, 1),
          hasUser: false,
          userId: null,
          role: Role.employee,
        );
      });
    }

    testWidgets(
      'Mobile infinite scroll memuat halaman berikutnya saat digulir ke bawah',
      (tester) async {
        const mobileSize = Size(390, 844);
        await setViewport(tester, mobileSize);
        final provider = EmployeeProvider(
          repository: FakeEmployeeRepository(
            initialEmployees: generateEmployees(15),
          ),
        );

        await tester.pumpWidget(
          createTestApp(
            employeeProvider: provider,
            screenSize: mobileSize,
            child: const EmployeeManagementScreen(),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Karyawan 1'), findsOneWidget);
        expect(find.text('Karyawan 10'), findsOneWidget);
        expect(find.text('Karyawan 11'), findsNothing);

        // Scroll ke bawah sampai memicu loadMoreEmployees
        await tester.drag(
          find.byType(SingleChildScrollView).first,
          const Offset(0, -1500),
        );
        await tester.pumpAndSettle();

        expect(provider.currentPage, 2);
        expect(provider.employees.length, 15);
        expect(find.text('Karyawan 15'), findsOneWidget);
      },
    );

    testWidgets(
      'Web pagination by page berpindah halaman melalui nomor halaman, Berikutnya, dan Sebelumnya',
      (tester) async {
        const desktopSize = Size(1280, 900);
        await setViewport(tester, desktopSize);
        final provider = EmployeeProvider(
          repository: FakeEmployeeRepository(
            initialEmployees: generateEmployees(25),
          ),
        );

        await tester.pumpWidget(
          createTestApp(
            employeeProvider: provider,
            screenSize: desktopSize,
            child: const EmployeeManagementScreen(),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Menampilkan 1–10 dari 25'), findsOneWidget);
        expect(find.text('Karyawan 1'), findsOneWidget);
        expect(find.text('Karyawan 11'), findsNothing);

        // Klik halaman 2
        await tester.ensureVisible(find.text('2'));
        await tester.tap(find.text('2'));
        await tester.pumpAndSettle();
        expect(find.text('Menampilkan 11–20 dari 25'), findsOneWidget);
        expect(find.text('Karyawan 11'), findsOneWidget);
        expect(find.text('Karyawan 1'), findsNothing);

        // Klik Berikutnya -> halaman 3
        await tester.ensureVisible(find.text('Berikutnya'));
        await tester.tap(find.text('Berikutnya'));
        await tester.pumpAndSettle();
        expect(find.text('Menampilkan 21–25 dari 25'), findsOneWidget);
        expect(find.text('Karyawan 25'), findsOneWidget);

        // Klik Sebelumnya -> kembali ke halaman 2
        await tester.ensureVisible(find.text('Sebelumnya'));
        await tester.tap(find.text('Sebelumnya'));
        await tester.pumpAndSettle();
        expect(find.text('Menampilkan 11–20 dari 25'), findsOneWidget);
      },
    );

    List<EmployeeUser> generateUsers(int count) {
      return List.generate(count, (i) {
        final number = i + 1;
        return EmployeeUser(
          id: 'usr-$number',
          name: 'Pengguna $number',
          employeeId: 'emp-$number',
          email: 'akun$number@sixboxtailor.id',
          role: number.isEven ? Role.admin : Role.employee,
          isActive: number % 5 != 0,
          createdAt: DateTime(2026, 1, 1),
          updatedAt: DateTime(2026, 1, 1),
          nik: 'SBX-${number.toString().padLeft(4, '0')}',
          department: 'Produksi',
          position: 'Staf',
          compensationType: CompensationType.fixed,
        );
      });
    }

    testWidgets(
      'Tab Akun Login mobile mendukung pencarian, filter, dan infinite scroll',
      (tester) async {
        const mobileSize = Size(390, 844);
        await setViewport(tester, mobileSize);
        final provider = EmployeeProvider(
          repository: FakeEmployeeRepository(
            initialUsers: generateUsers(15),
          ),
        );

        await tester.pumpWidget(
          createTestApp(
            employeeProvider: provider,
            screenSize: mobileSize,
            child: const EmployeeManagementScreen(),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('Akun Login'));
        await tester.pumpAndSettle();

        expect(find.text('Semua (15)'), findsOneWidget);
        expect(find.text('akun1@sixboxtailor.id'), findsOneWidget);
        expect(find.text('akun11@sixboxtailor.id'), findsNothing);

        // Scroll ke bawah sampai memicu loadMoreUsers
        await tester.drag(
          find.byType(SingleChildScrollView).first,
          const Offset(0, -1500),
        );
        await tester.pumpAndSettle();

        expect(provider.accountsCurrentPage, 2);
        expect(provider.accounts.length, 15);
        expect(find.text('akun15@sixboxtailor.id'), findsOneWidget);

        // Filter chip Nonaktif (hanya akun kelipatan 5: 5, 10, 15)
        await tester.ensureVisible(find.text('Nonaktif').first);
        await tester.tap(find.text('Nonaktif').first);
        await tester.pumpAndSettle();
        expect(provider.accounts.length, 3);
        expect(find.text('akun5@sixboxtailor.id'), findsOneWidget);
        expect(find.text('akun1@sixboxtailor.id'), findsNothing);

        // Reset ke Semua lalu cari email spesifik
        await tester.ensureVisible(find.text('Semua (3)'));
        await tester.tap(find.text('Semua (3)'));
        await tester.pumpAndSettle();
        await tester.enterText(find.byType(TextField), 'akun14');
        await tester.pumpAndSettle();
        expect(find.text('akun14@sixboxtailor.id'), findsOneWidget);
        expect(provider.accounts.length, 1);
      },
    );

    testWidgets(
      'Tab Akun Login web mendukung filter role/status dan pagination per halaman',
      (tester) async {
        const desktopSize = Size(1280, 900);
        await setViewport(tester, desktopSize);
        final provider = EmployeeProvider(
          repository: FakeEmployeeRepository(
            initialUsers: generateUsers(25),
          ),
        );

        await tester.pumpWidget(
          createTestApp(
            employeeProvider: provider,
            screenSize: desktopSize,
            child: const EmployeeManagementScreen(),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('Akun Login'));
        await tester.pumpAndSettle();

        expect(find.text('Menampilkan 1–10 dari 25'), findsOneWidget);
        expect(find.text('akun1@sixboxtailor.id'), findsOneWidget);
        expect(find.text('akun11@sixboxtailor.id'), findsNothing);

        // Klik halaman 2
        await tester.ensureVisible(find.text('2'));
        await tester.tap(find.text('2'));
        await tester.pumpAndSettle();
        expect(find.text('Menampilkan 11–20 dari 25'), findsOneWidget);
        expect(find.text('akun11@sixboxtailor.id'), findsOneWidget);
        expect(find.text('akun1@sixboxtailor.id'), findsNothing);

        // Klik Berikutnya -> halaman 3
        await tester.ensureVisible(find.text('Berikutnya'));
        await tester.tap(find.text('Berikutnya'));
        await tester.pumpAndSettle();
        expect(find.text('Menampilkan 21–25 dari 25'), findsOneWidget);
        expect(find.text('akun25@sixboxtailor.id'), findsOneWidget);

        // Klik Sebelumnya -> kembali ke halaman 2
        await tester.ensureVisible(find.text('Sebelumnya'));
        await tester.tap(find.text('Sebelumnya'));
        await tester.pumpAndSettle();
        expect(find.text('Menampilkan 11–20 dari 25'), findsOneWidget);

        // Filter Role ADMIN (12 akun genap dari 1..25)
        await tester.tap(find.text('Role: Semua'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('ADMIN').last);
        await tester.pumpAndSettle();
        expect(find.text('Menampilkan 1–10 dari 12'), findsOneWidget);
        expect(find.text('akun2@sixboxtailor.id'), findsOneWidget);
        expect(find.text('akun1@sixboxtailor.id'), findsNothing);
      },
    );
  });
}
