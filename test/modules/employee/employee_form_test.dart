import 'package:flutter/material.dart';
import 'package:flutter_hris_app/modules/employee/presentation/screen/employee_form_screen.dart';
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

  group('Employee Form Tests (Mobile Page vs Web Dialog)', () {
    testWidgets(
      'Mobile membuka EmployeeFormScreen baru, memvalidasi duplikat NIK, toggle Borongan, dan menyimpan karyawan + akun',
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

        // Tap tombol Tambah Karyawan -> membuka halaman baru (bukan Dialog)
        await tester.tap(find.text('Tambah Karyawan'));
        await tester.pumpAndSettle();

        expect(find.byType(EmployeeFormScreen), findsOneWidget);
        expect(find.byType(EmployeeFormDialog), findsNothing);
        expect(find.text('Tambah Karyawan'), findsOneWidget);
        expect(find.text('Sekaligus buat akun login'), findsOneWidget);

        // Uji conditional Sistem Penggajian -> Borongan
        await tester.ensureVisible(find.text('Borongan (Performance)'));
        await tester.tap(find.text('Borongan (Performance)'));
        await tester.pumpAndSettle();
        expect(
          find.textContaining('Mode Borongan tidak menggunakan gaji pokok'),
          findsOneWidget,
        );
        expect(find.text('Gaji Pokok (Rp)'), findsNothing);

        // Kembali ke Fixed
        await tester.ensureVisible(find.text('Gaji Tetap (Fixed)'));
        await tester.tap(find.text('Gaji Tetap (Fixed)'));
        await tester.pumpAndSettle();
        expect(find.textContaining('Gaji Pokok (Rp)'), findsOneWidget);

        // Isi field dengan NIK duplikat terlebih dahulu
        final fields = find.byType(TextFormField);
        await tester.enterText(fields.at(0), 'SBX-0014');
        await tester.enterText(fields.at(1), 'Rina Marlina');
        await tester.enterText(fields.at(2), 'rina.marlina@sixboxtailor.id');
        await tester.enterText(fields.at(3), '0812-3456-7890');
        await tester.enterText(fields.at(4), 'Penjahit');
        await tester.enterText(fields.at(6), '3000000');
        await tester.enterText(fields.at(7), 'Sixbox2026');

        await tester.tap(find.text('Simpan Karyawan'));
        await tester.pumpAndSettle();
        expect(find.text('NIK sudah digunakan karyawan lain.'), findsOneWidget);

        // Perbaiki NIK dan simpan
        await tester.enterText(fields.at(0), 'SBX-0029');
        await tester.tap(find.text('Simpan Karyawan'));
        await tester.pumpAndSettle();

        expect(find.byType(EmployeeFormScreen), findsNothing);
        expect(find.text('Rina Marlina'), findsOneWidget);

        // Cek akun login otomatis ditambahkan
        await tester.tap(find.text('Akun Login'));
        await tester.pumpAndSettle();
        expect(find.text('rina.marlina@sixboxtailor.id'), findsOneWidget);
      },
    );

    testWidgets(
      'Web / Desktop membuka showDialog untuk Tambah dan Edit Karyawan serta menampilkan peringatan INACTIVE',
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

        // Tap Tambah Karyawan -> membuka showDialog (EmployeeFormDialog)
        await tester.tap(find.text('Tambah Karyawan'));
        await tester.pumpAndSettle();

        expect(find.byType(EmployeeFormDialog), findsOneWidget);
        expect(find.byType(EmployeeFormScreen), findsNothing);
        expect(find.text('Tambah Karyawan Baru'), findsOneWidget);
        expect(
          find.text('Sekaligus buat akun login untuk karyawan ini'),
          findsOneWidget,
        );

        // Tutup dialog lewat Batal
        await tester.tap(find.text('Batal'));
        await tester.pumpAndSettle();
        expect(find.byType(EmployeeFormDialog), findsNothing);

        // Tap Edit pada baris pertama -> Edit Data Karyawan
        await tester.ensureVisible(find.text('Edit').first);
        await tester.tap(find.text('Edit').first);
        await tester.pumpAndSettle();

        expect(find.byType(EmployeeFormDialog), findsOneWidget);
        expect(find.text('Edit Data Karyawan'), findsOneWidget);
        expect(find.text('Status Kepegawaian'), findsOneWidget);
        expect(
          find.text('Sekaligus buat akun login untuk karyawan ini'),
          findsNothing,
        );

        // Ubah status ke INACTIVE -> muncul warning banner
        await tester.tap(find.text('ACTIVE').last);
        await tester.pumpAndSettle();
        await tester.tap(find.text('INACTIVE').last);
        await tester.pumpAndSettle();
        expect(
          find.text(
            'Menonaktifkan karyawan juga akan menonaktifkan akun login terkait.',
          ),
          findsOneWidget,
        );

        // Simpan edit
        await tester.tap(find.text('Simpan Karyawan'));
        await tester.pumpAndSettle();
        expect(find.byType(EmployeeFormDialog), findsNothing);
        expect(find.text('Data Budi Santoso berhasil diperbarui'), findsOneWidget);
      },
    );
  });
}
