import 'package:flutter/material.dart';
import 'package:flutter_hris_app/core/config/enum.dart';
import 'package:flutter_hris_app/modules/employee/domain/entity/employee.dart';
import 'package:flutter_hris_app/modules/employee/presentation/provider/employee_provider.dart';
import 'package:flutter_hris_app/modules/employee/presentation/screen/employee_detail_screen.dart';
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

  Employee sampleEmployee({
    bool hasUser = true,
    String? userId = 'usr-3',
    CompensationType compensationType = CompensationType.hybrid,
    int baseSalary = 2200000,
    EmploymentStatus status = EmploymentStatus.active,
  }) {
    return Employee(
      id: 'emp-1',
      nik: 'SBX-0014',
      name: 'Budi Santoso',
      email: 'budi.santoso@sixboxtailor.id',
      phone: '0812-8890-1122',
      department: 'Produksi',
      position: 'Penjahit Senior',
      joinDate: DateTime(2024, 3, 14),
      status: status,
      baseSalary: baseSalary,
      compensationType: compensationType,
      createdAt: DateTime(2024, 3, 14),
      updatedAt: DateTime(2024, 3, 14),
      hasUser: hasUser,
      userId: userId,
    );
  }

  group('EmployeeDetailScreen & EmployeeDetailView Tests', () {
    testWidgets(
      'Mobile merender detail karyawan State B (linked account) dan modal konfirmasi nonaktif',
      (tester) async {
        const mobileSize = Size(390, 844);
        await setViewport(tester, mobileSize);

        await tester.pumpWidget(
          createTestApp(
            screenSize: mobileSize,
            child: EmployeeDetailScreen(employee: sampleEmployee()),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Detail Karyawan'), findsOneWidget);
        expect(find.text('Edit Data'), findsOneWidget);
        expect(find.text('Budi Santoso'), findsOneWidget);
        expect(find.text('NIK: SBX-0014'), findsOneWidget);
        expect(find.text('Skema Penggajian'), findsOneWidget);
        expect(find.text('Hybrid'), findsOneWidget);
        expect(find.text('Akun Akses Aplikasi'), findsOneWidget);
        expect(find.text('Edit'), findsOneWidget);
        expect(find.text('Nonaktifkan Akun'), findsOneWidget);
        expect(find.text('Nonaktifkan Karyawan'), findsOneWidget);

        // Buka dialog konfirmasi nonaktifkan karyawan
        await tester.ensureVisible(find.text('Nonaktifkan Karyawan'));
        await tester.tap(find.text('Nonaktifkan Karyawan'));
        await tester.pumpAndSettle();

        expect(find.text('Nonaktifkan Karyawan?'), findsOneWidget);
        expect(find.text('Batal'), findsOneWidget);
        expect(find.text('Ya, Nonaktifkan'), findsOneWidget);

        await tester.tap(find.text('Ya, Nonaktifkan'));
        await tester.pumpAndSettle();

        expect(find.text('Aktifkan Karyawan'), findsOneWidget);
      },
    );

    testWidgets(
      'Mobile merender State A (belum ada akun) dan memanggil callback buat akun',
      (tester) async {
        const mobileSize = Size(390, 844);
        await setViewport(tester, mobileSize);
        Employee? createdForEmployee;

        await tester.pumpWidget(
          createTestApp(
            screenSize: mobileSize,
            child: EmployeeDetailScreen(
              employee: sampleEmployee(hasUser: false, userId: null),
              onCreateEmployeeAccount: (emp) => createdForEmployee = emp,
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(
          find.text('Karyawan ini belum memiliki akun untuk login ke aplikasi.'),
          findsOneWidget,
        );
        expect(find.text('+ Buatkan Akun Login'), findsOneWidget);

        await tester.ensureVisible(find.text('+ Buatkan Akun Login'));
        await tester.tap(find.text('+ Buatkan Akun Login'));
        await tester.pumpAndSettle();

        expect(createdForEmployee?.nik, 'SBX-0014');
      },
    );

    testWidgets(
      'Web / Desktop merender layout 2 kolom dengan aksi web dan navigasi dari EmployeeManagementScreen',
      (tester) async {
        const desktopSize = Size(1280, 900);
        await setViewport(tester, desktopSize);

        await tester.pumpWidget(
          createTestApp(
            screenSize: desktopSize,
            child: const EmployeeManagementScreen(),
          ),
        );
        await tester.pumpAndSettle();

        await tester.ensureVisible(find.text('Detail').first);
        await tester.tap(find.text('Detail').first);
        await tester.pumpAndSettle();

        expect(find.text('Kembali ke Karyawan'), findsOneWidget);
        expect(find.text('Budi Santoso'), findsOneWidget);
        expect(find.text('NIK: SBX-0014'), findsOneWidget);
        expect(find.text('Skema Penggajian'), findsOneWidget);
        expect(find.text('Hybrid (Tetap + Borongan)'), findsOneWidget);
        expect(find.text('Akun Akses Aplikasi'), findsOneWidget);
        expect(find.text('Edit'), findsOneWidget);
        expect(find.text('Nonaktifkan Akun'), findsOneWidget);

        // Kembali ke daftar karyawan
        await tester.tap(find.text('Kembali ke Karyawan'));
        await tester.pumpAndSettle();
        expect(find.byType(DataTable), findsOneWidget);
      },
    );

    testWidgets(
      'RBAC canManage false menyembunyikan seluruh tombol mutasi pada detail karyawan',
      (tester) async {
        const desktopSize = Size(1280, 900);
        await setViewport(tester, desktopSize);

        await tester.pumpWidget(
          createTestApp(
            screenSize: desktopSize,
            child: EmployeeDetailScreen(
              employee: sampleEmployee(hasUser: false, userId: null),
              canManage: false,
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Edit Data'), findsNothing);
        expect(find.text('Nonaktifkan Karyawan'), findsNothing);
        expect(find.text('+ Buatkan Akun Login'), findsNothing);
      },
    );

    testWidgets(
      'Kembali (onBack) dari detail Web tidak memicu getEmployees ulang',
      (tester) async {
        const desktopSize = Size(1280, 900);
        await setViewport(tester, desktopSize);
        final webRepo = FakeEmployeeRepository();
        final webProvider = EmployeeProvider(repository: webRepo);

        await tester.pumpWidget(
          createTestApp(
            employeeProvider: webProvider,
            screenSize: desktopSize,
            child: const EmployeeManagementScreen(),
          ),
        );
        await tester.pumpAndSettle();
        expect(webRepo.getEmployeesCallCount, 1);

        await tester.ensureVisible(find.text('Detail').first);
        await tester.tap(find.text('Detail').first);
        await tester.pumpAndSettle();

        await tester.tap(find.text('Kembali ke Karyawan'));
        await tester.pumpAndSettle();
        expect(webRepo.getEmployeesCallCount, 1);
      },
    );

    testWidgets(
      'Kembali (onBack) dari detail Mobile tidak memicu getEmployees ulang',
      (tester) async {
        const mobileSize = Size(390, 844);
        await setViewport(tester, mobileSize);
        final mobileRepo = FakeEmployeeRepository();
        final mobileProvider = EmployeeProvider(repository: mobileRepo);

        await tester.pumpWidget(
          createTestApp(
            employeeProvider: mobileProvider,
            screenSize: mobileSize,
            child: const EmployeeManagementScreen(),
          ),
        );
        await tester.pumpAndSettle();
        expect(mobileRepo.getEmployeesCallCount, 1);

        await tester.tap(find.text('Budi Santoso'));
        await tester.pumpAndSettle();
        expect(find.text('Detail Karyawan'), findsOneWidget);

        await tester.tap(find.byTooltip('Kembali ke karyawan'));
        await tester.pumpAndSettle();
        expect(mobileRepo.getEmployeesCallCount, 1);
      },
    );

    testWidgets(
      'showCreateUserForm memvalidasi kata sandi dan memanggil createUser saat disubmit',
      (tester) async {
        const desktopSize = Size(1280, 900);
        await setViewport(tester, desktopSize);
        final repo = FakeEmployeeRepository();
        final provider = EmployeeProvider(repository: repo);
        final initialUserCount = repo.users.length;

        await tester.pumpWidget(
          createTestApp(
            employeeProvider: provider,
            screenSize: desktopSize,
            child: EmployeeDetailScreen(
              employee: sampleEmployee(hasUser: false, userId: null),
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.ensureVisible(find.text('+ Buatkan Akun Login'));
        await tester.tap(find.text('+ Buatkan Akun Login'));
        await tester.pumpAndSettle();

        expect(find.text('Buat Akun Login'), findsOneWidget);

        // Validasi password minimal 6 karakter
        await tester.tap(find.text('Buat Akun'));
        await tester.pumpAndSettle();
        expect(find.text('Kata sandi minimal 6 karakter'), findsOneWidget);

        // Isi password valid dan submit
        await tester.enterText(
          find.byWidgetPredicate(
            (w) =>
                w is TextField &&
                w.decoration?.hintText == 'Min. 6 karakter',
          ),
          'secret123',
        );
        await tester.tap(find.text('Buat Akun'));
        await tester.pumpAndSettle();

        expect(find.text('Buat Akun Login'), findsNothing);
        expect(repo.users.length, initialUserCount + 1);
        expect(repo.users.first.employeeId, 'emp-1');
        expect(repo.users.first.role, Role.employee);
      },
    );
  });
}
