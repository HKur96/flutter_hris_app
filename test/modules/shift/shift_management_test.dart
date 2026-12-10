import 'package:flutter/material.dart';
import 'package:flutter_hris_app/core/config/enum.dart';
import 'package:flutter_hris_app/modules/auth/domain/entity/user.dart';
import 'package:flutter_hris_app/modules/auth/presentation/provider/auth_provider.dart';
import 'package:flutter_hris_app/modules/employee/presentation/provider/employee_provider.dart';
import 'package:flutter_hris_app/modules/shift/presentation/provider/shift_provider.dart';
import 'package:flutter_hris_app/modules/shift/presentation/widget/roster_tab.dart';
import 'package:flutter_hris_app/core/theme/app_theme.dart';
import 'package:flutter_hris_app/modules/shell/presentation/admin_shell.dart';
import 'package:flutter_hris_app/modules/shift/domain/entity/shift_enums.dart';
import 'package:flutter_hris_app/modules/shift/presentation/screen/shift_management_screen.dart';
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

  group('ShiftManagementScreen Tests', () {
    testWidgets(
      'Mobile merender 3 sub-tab Shift & Presensi tanpa overflow dan mendukung aksi lokal',
      (tester) async {
        const mobileSize = Size(390, 844);
        await setViewport(tester, mobileSize);

        await tester.pumpWidget(
          createTestApp(
            screenSize: mobileSize,
            child: const ShiftManagementScreen(),
          ),
        );
        await tester.pumpAndSettle();

        // Tab 1: Data Presensi
        expect(find.text('Shift & Presensi'), findsOneWidget);
        expect(find.text('Manual'), findsOneWidget);
        expect(find.text('Budi Santoso'), findsOneWidget);
        expect(find.text('PRESENT'), findsOneWidget);
        expect(find.text('LATE'), findsOneWidget);
        expect(find.text('ABSENT'), findsOneWidget);

        // Pindah ke Tab 2: Penugasan Shift
        await tester.tap(find.text('Penugasan Shift'));
        await tester.pumpAndSettle();

        expect(find.text('Bulk Shift'), findsOneWidget);
        expect(find.text('Kam'), findsOneWidget);
        expect(find.text('03'), findsOneWidget);
        expect(
          find.text('Shift Malam · 22:00–06:00 · Lintas Hari'),
          findsOneWidget,
        );

        // Hapus satu penugasan pada mobile
        await tester.tap(find.text('Hapus').first);
        await tester.pumpAndSettle();
        expect(find.text('Budi Santoso'), findsNothing);

        // Pindah ke Tab 3: Master Shift (scroll tab bar horizontal jika perlu pada layar sempit)
        await tester.ensureVisible(find.text('Master Shift'));
        await tester.tap(find.text('Master Shift'));
        await tester.pumpAndSettle();

        expect(find.text('Buat Shift'), findsOneWidget);
        expect(find.text('Shift Pagi'), findsOneWidget);
        expect(find.text('Shift Malam'), findsOneWidget);
        expect(find.text('Lintas Hari'), findsOneWidget);
        expect(find.text('Shift Lembur Sabtu'), findsOneWidget);

        // Toggle aktifkan Shift Lembur Sabtu (tunggu SnackBar sebelumnya tertutup)
        await tester.pump(const Duration(seconds: 5));
        await tester.pumpAndSettle();
        await tester.ensureVisible(find.text('Aktifkan'));
        await tester.tap(find.text('Aktifkan'));
        await tester.pumpAndSettle();
        // Semua shift kini aktif; tidak ada lagi tombol Aktifkan
        // (teks 'Nonaktif' tetap ada sebagai chip filter status).
        expect(find.text('Aktifkan'), findsNothing);
      },
    );

    testWidgets(
      'Web Data Presensi mendukung switcher is_shift dan simulasi kosong',
      (tester) async {
        const desktopSize = Size(1280, 900);
        await setViewport(tester, desktopSize);

        await tester.pumpWidget(
          createTestApp(
            screenSize: desktopSize,
            child: const ShiftManagementScreen(
              initialTab: ShiftSubTab.attendance,
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(DataTable), findsOneWidget);
        expect(find.text('Catat Presensi Manual'), findsOneWidget);
        expect(find.text('Penugasan Shift'), findsOneWidget);
        expect(find.text('Master Shift'), findsOneWidget);

        // Switch is_shift -> Nonaktif (Reguler)
        await tester.tap(find.text('Nonaktif (Reguler)'));
        await tester.pumpAndSettle();

        expect(find.text('Penugasan Shift'), findsNothing);
        expect(find.text('Master Shift'), findsNothing);
        expect(
          find.text(
            'Mode Jam Reguler: 08:30 – 17:30 · Istirahat 45 menit (Fitur shift dinonaktifkan)',
          ),
          findsOneWidget,
        );
        expect(find.text('Jam Reguler'), findsWidgets);

        // Simulasi Kosong
        await tester.tap(find.text('Simulasi Kosong'));
        await tester.pumpAndSettle();

        expect(
          find.text('Belum ada catatan presensi pada tanggal/filter ini.'),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'Web Penugasan Shift & Master Shift membuka modal Bulk Shift dan Buat/Edit Shift',
      (tester) async {
        const desktopSize = Size(1280, 900);
        await setViewport(tester, desktopSize);

        await tester.pumpWidget(
          createTestApp(
            screenSize: desktopSize,
            child: const ShiftManagementScreen(initialTab: ShiftSubTab.roster),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(DataTable), findsOneWidget);
        expect(find.text('Kam, 03 Des 2026'), findsWidgets);

        // Buka modal Bulk Shift
        await tester.tap(find.text('Bulk Shift'));
        await tester.pumpAndSettle();

        expect(find.text('Tugaskan Shift (Bulk)'), findsOneWidget);

        await tester.tap(find.text('Batal'));
        await tester.pumpAndSettle();

        // Pindah ke Master Shift & buka modal Buat Shift Baru
        await tester.tap(find.text('Master Shift'));
        await tester.pumpAndSettle();

        await tester.tap(find.text('Buat Shift Baru'));
        await tester.pumpAndSettle();

        expect(
          find.text('Durasi Kotor: 0 jam · Durasi Kerja Bersih: 0 jam'),
          findsOneWidget,
        );

        await tester.enterText(
          find.byWidgetPredicate(
            (w) =>
                w is TextField &&
                w.decoration?.hintText == 'Contoh: Shift Pagi',
          ),
          'Shift Subuh',
        );
        await tester.tap(find.text('Simpan Shift'));
        await tester.pumpAndSettle();

        expect(find.text('Shift Subuh'), findsOneWidget);

        // Edit shift yang sudah ada harus memanggil editShift (bukan addShift)
        await tester.ensureVisible(find.text('Edit').first);
        await tester.tap(find.text('Edit').first);
        await tester.pumpAndSettle();
        expect(find.text('Edit Shift'), findsOneWidget);

        await tester.enterText(
          find.byWidgetPredicate(
            (w) =>
                w is TextField &&
                w.decoration?.hintText == 'Contoh: Shift Pagi',
          ),
          'Shift Pagi Diubah',
        );
        await tester.tap(find.text('Simpan Shift'));
        await tester.pumpAndSettle();

        expect(find.text('Shift Pagi Diubah'), findsOneWidget);
        expect(find.text('Shift Pagi'), findsNothing);
      },
    );

    testWidgets(
      'Create dan Edit di Master Shift memanggil createShift lalu updateShiftById',
      (tester) async {
        const desktopSize = Size(1280, 900);
        await setViewport(tester, desktopSize);

        final shiftRepo = FakeShiftRepository();
        final shiftProvider = ShiftProvider(repository: shiftRepo);

        await tester.pumpWidget(
          createTestApp(
            shiftProvider: shiftProvider,
            screenSize: desktopSize,
            child: const ShiftManagementScreen(initialTab: ShiftSubTab.master),
          ),
        );
        await tester.pumpAndSettle();

        // Buat shift baru -> memanggil createShift
        await tester.tap(find.text('Buat Shift Baru'));
        await tester.pumpAndSettle();
        await tester.enterText(
          find.byWidgetPredicate(
            (w) =>
                w is TextField &&
                w.decoration?.hintText == 'Contoh: Shift Pagi',
          ),
          'Shift Sore Baru',
        );
        await tester.tap(find.text('Simpan Shift'));
        await tester.pumpAndSettle();
        expect(shiftRepo.createShiftCallCount, 1);
        expect(shiftRepo.updateShiftCallCount, 0);

        // Edit shift pertama -> memanggil updateShiftById
        await tester.ensureVisible(find.text('Edit').first);
        await tester.tap(find.text('Edit').first);
        await tester.pumpAndSettle();
        await tester.enterText(
          find.byWidgetPredicate(
            (w) =>
                w is TextField &&
                w.decoration?.hintText == 'Contoh: Shift Pagi',
          ),
          'Shift Pagi Edit',
        );
        await tester.tap(find.text('Simpan Shift'));
        await tester.pumpAndSettle();
        expect(shiftRepo.createShiftCallCount, 1);
        expect(shiftRepo.updateShiftCallCount, 1);
      },
    );

    testWidgets(
      'Mobile Reguler tetap memberi jarak antar kartu presensi walau daftar shift kosong',
      (tester) async {
        const mobileSize = Size(390, 844);
        await setViewport(tester, mobileSize);

        await tester.pumpWidget(
          createTestApp(
            screenSize: mobileSize,
            child: const ShiftManagementScreen(initialIsShift: false),
          ),
        );
        await tester.pumpAndSettle();

        Finder borderedCardOf(String name) => find
            .ancestor(
              of: find.text(name),
              matching: find.byWidgetPredicate(
                (w) =>
                    w is Container &&
                    w.decoration is BoxDecoration &&
                    (w.decoration as BoxDecoration).border != null,
              ),
            )
            .first;

        final budiBottom = tester
            .getBottomLeft(borderedCardOf('Budi Santoso'))
            .dy;
        final sitiTop = tester.getTopLeft(borderedCardOf('Siti Aminah')).dy;

        expect(sitiTop - budiBottom, AppSpacing.gutterMd);
      },
    );

    testWidgets(
      'AdminShell menampilkan modul ShiftManagementView pada menu Shift & Presensi',
      (tester) async {
        const desktopSize = Size(1280, 900);
        await setViewport(tester, desktopSize);

        final repo = FakeAuthRepository();
        repo.users['owner@sixbox.id'] = User(
          id: 'owner-1',
          name: 'Ahmad Wijaya',
          employeeId: 'emp-owner',
          email: 'owner@sixbox.id',
          role: Role.owner,
          isActive: true,
          storeName: 'Sixbox Tailor Studio',
          isShift: true,
          createdAt: DateTime(2026, 1, 1),
          updatedAt: DateTime(2026, 1, 1),
        );
        final authProvider = AuthProvider(repository: repo);
        await authProvider.login('owner@sixbox.id', 'secret123');

        await tester.pumpWidget(
          createTestApp(
            authProvider: authProvider,
            screenSize: desktopSize,
            child: const AdminShell(),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('Shift & Presensi').first);
        await tester.pumpAndSettle();
        expect(find.text('Shift & Presensi'), findsWidgets);
        expect(find.text('Bulk Shift'), findsOneWidget);

        await tester.tap(find.text('Data Presensi'));
        await tester.pumpAndSettle();
        expect(find.text('Catat Presensi Manual'), findsOneWidget);
      },
    );

    testWidgets(
      '_BulkShiftDialog memuat master shift dan karyawan aktif otomatis lalu mengirim bulkShiftAssignment',
      (tester) async {
        const desktopSize = Size(1280, 900);
        await setViewport(tester, desktopSize);

        final shiftRepo = FakeShiftRepository();
        final empRepo = FakeEmployeeRepository();
        final shiftProvider = ShiftProvider(repository: shiftRepo);
        final empProvider = EmployeeProvider(repository: empRepo);

        // Simulasikan Master Shift terfilter "Malam" dan halaman Employee kosong/terfilter
        await shiftProvider.getShifts(keyword: 'Malam', page: 1);
        expect(shiftProvider.hasLoadedShiftOptions, isFalse);
        expect(empProvider.hasLoadedEmployeeOptions, isFalse);

        await tester.pumpWidget(
          createTestApp(
            shiftProvider: shiftProvider,
            employeeProvider: empProvider,
            screenSize: desktopSize,
            child: Scaffold(
              body: Builder(
                builder: (ctx) => Center(
                  child: ElevatedButton(
                    onPressed: () => showBulkShiftModal(ctx),
                    child: const Text('Buka Bulk'),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('Buka Bulk'));
        await tester.pumpAndSettle();

        // Modal otomatis mengambil Master Shift aktif (termasuk Shift Pagi meski Master Shift sempat terfilter 'Malam')
        expect(shiftProvider.hasLoadedShiftOptions, isTrue);
        expect(empProvider.hasLoadedEmployeeOptions, isTrue);
        expect(find.byType(DropdownButton<String>), findsOneWidget);

        // Buka dropdown Pilih Shift dan pilih Shift Pagi (sebelumnya tidak ada di filter Master Shift)
        await tester.tap(find.byType(DropdownButton<String>));
        await tester.pumpAndSettle();
        expect(find.textContaining('Shift Pagi'), findsWidgets);
        await tester.tap(find.textContaining('Shift Pagi').last);
        await tester.pumpAndSettle();

        expect(find.text('Budi Santoso'), findsOneWidget);
        expect(find.text('Dewi Kartika'), findsOneWidget);
        // Karyawan nonaktif tidak masuk daftar opsi aktif
        expect(find.text('Rudi Hermawan'), findsNothing);

        // Pilih Budi Santoso lalu simpan
        await tester.tap(find.text('Budi Santoso'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Simpan Penugasan'));
        await tester.pumpAndSettle();

        // Dialog tertutup dan mengembalikan 7 hari assignment (04..10 Des)
        expect(find.text('Tugaskan Shift (Bulk)'), findsNothing);
      },
    );

    testWidgets(
      '_BulkShiftDialog checkbox Pilih Semua tidak tercentang saat daftar karyawan kosong',
      (tester) async {
        const desktopSize = Size(1280, 900);
        await setViewport(tester, desktopSize);

        final emptyEmpRepo = FakeEmployeeRepository(initialEmployees: []);
        final empProvider = EmployeeProvider(repository: emptyEmpRepo);

        await tester.pumpWidget(
          createTestApp(
            employeeProvider: empProvider,
            screenSize: desktopSize,
            child: Scaffold(
              body: Builder(
                builder: (ctx) => ElevatedButton(
                  onPressed: () => showBulkShiftModal(ctx),
                  child: const Text('Buka Bulk'),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('Buka Bulk'));
        await tester.pumpAndSettle();

        expect(find.text('Belum ada data karyawan aktif.'), findsOneWidget);
        final checkbox = tester.widget<Checkbox>(find.byType(Checkbox).first);
        expect(checkbox.value, isFalse);
      },
    );

    testWidgets(
      'Catat Presensi Manual memuat karyawan tanpa error dan mengkorelasikan shift dari ShiftAssignment',
      (tester) async {
        const desktopSize = Size(1280, 900);
        await setViewport(tester, desktopSize);

        final shiftRepo = FakeShiftRepository();
        final empRepo = FakeEmployeeRepository();
        final shiftProvider = ShiftProvider(repository: shiftRepo);
        final empProvider = EmployeeProvider(repository: empRepo);

        // Muat assignment agar Budi Santoso memiliki Shift Malam pada 3 Des 2026
        await shiftProvider.getShiftAssignments(page: 1);

        await tester.pumpWidget(
          createTestApp(
            shiftProvider: shiftProvider,
            employeeProvider: empProvider,
            screenSize: desktopSize,
            child: const ShiftManagementScreen(
              initialTab: ShiftSubTab.attendance,
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(empProvider.hasLoadedEmployeeOptions, isTrue);

        await tester.tap(find.text('Catat Presensi Manual'));
        await tester.pumpAndSettle();

        expect(find.text('Simpan Presensi'), findsOneWidget);

        // Simpan catatan presensi untuk Budi Santoso (default employee pertama: emp-1)
        await tester.tap(find.text('Simpan Presensi'));
        await tester.pumpAndSettle();

        // Budi Santoso berkorelasi dengan ShiftAssignment-nya pada 03 Des 2026 -> Shift Malam (22:00 – 06:00).
        // Record tersimpan tampil di samping att-1 Budi yang juga Shift Malam pada tanggal yang sama.
        expect(find.text('Shift Malam'), findsWidgets);
        expect(find.text('22:00 - 06:00'), findsWidgets);
      },
    );

    testWidgets(
      'Mobile Penugasan Shift tetap menampilkan strip tanggal saat tanggal dipilih kosong dan mem-fetch ulang',
      (tester) async {
        const mobileSize = Size(390, 844);
        await setViewport(tester, mobileSize);

        final shiftRepo = FakeShiftRepository();
        final shiftProvider = ShiftProvider(repository: shiftRepo);

        await tester.pumpWidget(
          createTestApp(
            shiftProvider: shiftProvider,
            screenSize: mobileSize,
            child: const ShiftManagementScreen(initialTab: ShiftSubTab.roster),
          ),
        );
        await tester.pumpAndSettle();

        final callsBeforeTap = shiftRepo.getShiftAssignmentsCallCount;
        // Ketuk tanggal 05 (tidak ada assignment pada 5 Des)
        await tester.tap(find.text('05'));
        await tester.pumpAndSettle();

        expect(
          shiftRepo.getShiftAssignmentsCallCount,
          greaterThan(callsBeforeTap),
        );
        expect(
          find.text('Belum ada karyawan yang ditugaskan pada tanggal ini.'),
          findsOneWidget,
        );
        // Strip tanggal tetap tampil sehingga user bisa pindah ke tanggal lain
        expect(find.text('03'), findsOneWidget);
      },
    );
  });
}
