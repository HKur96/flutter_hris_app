import 'package:flutter/material.dart';
import 'package:flutter_hris_app/core/config/enum.dart';
import 'package:flutter_hris_app/core/utils/indonesia_time_helper.dart';
import 'package:flutter_hris_app/modules/auth/domain/entity/user.dart';
import 'package:flutter_hris_app/modules/dashboard/presentation/screen/employee_dashboard_screen.dart';
import 'package:flutter_hris_app/modules/presence/data/model/presence_history_model.dart';
import 'package:flutter_hris_app/modules/presence/domain/entity/employee_presence_models.dart';
import 'package:flutter_hris_app/modules/presence/presentation/provider/presence_provider.dart';
import 'package:flutter_hris_app/modules/presence/presentation/screen/employee_presence_screen.dart';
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

  // Hero card memakai Timer.periodic 1 detik (jam berjalan), sehingga
  // pumpAndSettle tidak akan pernah settle. Pump frame manual saja.
  Future<void> pumpFrames(WidgetTester tester, [int times = 15]) async {
    for (var i = 0; i < times; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  User makeUser({String employeeId = 'emp-1'}) => User(
    id: 'user-1',
    name: 'Budi Santoso',
    employeeId: employeeId,
    email: 'budi@test.id',
    role: Role.employee,
    isActive: true,
    storeName: 'Sixbox Store',
    createdAt: DateTime(2026, 1, 1),
    updatedAt: DateTime(2026, 1, 1),
  );

  group(
    'IndonesiaTimeZoneHelper & Multi-Timezone PresenceHistoryModel Tests',
    () {
      test('mengonversi waktu ke WIB (UTC+7), WITA (UTC+8), dan WIT (UTC+9) secara akurat', () {
        final utcSample = DateTime.utc(2026, 12, 9, 1, 30, 45);

        expect(
          IndonesiaTimeZoneHelper.formatHmWithZone(
            utcSample,
            IndonesiaTimeZone.wib,
          ),
          '08:30 WIB',
        );
        expect(
          IndonesiaTimeZoneHelper.formatHmWithZone(
            utcSample,
            IndonesiaTimeZone.wita,
          ),
          '09:30 WITA',
        );
        expect(
          IndonesiaTimeZoneHelper.formatHmWithZone(
            utcSample,
            IndonesiaTimeZone.wit,
          ),
          '10:30 WIT',
        );
        expect(
          IndonesiaTimeZoneHelper.formatHmsWithZone(
            utcSample,
            IndonesiaTimeZone.wit,
          ),
          '10:30:45 WIT',
        );
      });

      test('PresenceHistoryModel.fromJson mendeteksi offset +07:00, +08:00, dan +09:00', () {
        final wibModel = PresenceHistoryModel.fromJson({
          'id': 'h-wib',
          'work_date': '2026-12-09',
          'shift_name': 'Shift Pagi',
          'shift_start_time': '08:00',
          'shift_end_time': '16:00',
          'check_in': '2026-12-09T08:15:00+07:00',
          'status': 'PRESENT',
        });
        final witaModel = PresenceHistoryModel.fromJson({
          'id': 'h-wita',
          'work_date': '2026-12-09',
          'shift_name': 'Shift Pagi',
          'check_in': '2026-12-09T09:15:00+08:00',
          'status': 'PRESENT',
        });
        final witModel = PresenceHistoryModel.fromJson({
          'id': 'h-wit',
          'work_date': '2026-12-09',
          'shift_name': 'Shift Pagi',
          'check_in': '2026-12-09T10:15:00+09:00',
          'status': 'LATE',
        });

        expect(wibModel.recordedTimeZone, IndonesiaTimeZone.wib);
        expect(wibModel.clockInInZone(IndonesiaTimeZone.wib), '08:15');
        expect(witaModel.recordedTimeZone, IndonesiaTimeZone.wita);
        expect(witaModel.clockInInZone(IndonesiaTimeZone.wita), '09:15');
        expect(witModel.recordedTimeZone, IndonesiaTimeZone.wit);
        expect(witModel.clockInInZone(IndonesiaTimeZone.wit), '10:15');
      });

      test('detectTimeZoneFromCoordinates mendeteksi WIB, WITA, dan WIT otomatis dari koordinat GPS', () {
        // WIB: Jakarta & Palangka Raya
        expect(
          IndonesiaTimeZoneHelper.detectTimeZoneFromCoordinates(
            latitude: -6.2088,
            longitude: 106.8456,
          ),
          IndonesiaTimeZone.wib,
        );
        expect(
          IndonesiaTimeZoneHelper.detectTimeZoneFromCoordinates(
            latitude: -2.2161,
            longitude: 113.9135,
          ),
          IndonesiaTimeZone.wib,
        );

        // WITA: Denpasar Bali, Makassar, Manado
        expect(
          IndonesiaTimeZoneHelper.detectTimeZoneFromCoordinates(
            latitude: -8.6705,
            longitude: 115.2126,
          ),
          IndonesiaTimeZone.wita,
        );
        expect(
          IndonesiaTimeZoneHelper.detectTimeZoneFromCoordinates(
            latitude: -5.1477,
            longitude: 119.4327,
          ),
          IndonesiaTimeZone.wita,
        );
        expect(
          IndonesiaTimeZoneHelper.detectTimeZoneFromCoordinates(
            latitude: 1.4748,
            longitude: 124.8421,
          ),
          IndonesiaTimeZone.wita,
        );

        // WIT: Ternate, Ambon, Jayapura
        expect(
          IndonesiaTimeZoneHelper.detectTimeZoneFromCoordinates(
            latitude: 0.7893,
            longitude: 127.3770,
          ),
          IndonesiaTimeZone.wit,
        );
        expect(
          IndonesiaTimeZoneHelper.detectTimeZoneFromCoordinates(
            latitude: -3.6954,
            longitude: 128.1814,
          ),
          IndonesiaTimeZone.wit,
        );
        expect(
          IndonesiaTimeZoneHelper.detectTimeZoneFromCoordinates(
            latitude: -2.5916,
            longitude: 140.6690,
          ),
          IndonesiaTimeZone.wit,
        );
      });
    },
  );

  group('EmployeeDashboardScreen Hero & EmployeePresenceScreen Tests', () {
    testWidgets(
      'Mobile Dashboard merender Hero Check-In/Out aktual dari PresenceProvider',
      (tester) async {
        const mobileSize = Size(390, 844);
        await setViewport(tester, mobileSize);

        await tester.pumpWidget(
          createTestApp(
            screenSize: mobileSize,
            child: Scaffold(
              body: EmployeeDashboardScreen(
                user: makeUser(),
                initialHeroState: EmployeePresenceHeroState.notCheckedIn,
              ),
            ),
          ),
        );
        await pumpFrames(tester);

        // State A -> Check-In (GPS dari MockGeolocatorPlatform) -> State B -> Check-Out -> State C
        expect(find.text('Presensi Hari Ini'), findsOneWidget);
        expect(find.text('Check-In Sekarang'), findsOneWidget);
        expect(
          find.textContaining('Jadwal Shift Hari Ini: Shift Pagi'),
          findsOneWidget,
        );

        await tester.tap(find.text('Check-In Sekarang'));
        await pumpFrames(tester, 20);
        expect(find.text('Check-Out Sekarang'), findsOneWidget);
        expect(find.textContaining('Sudah Check-In'), findsOneWidget);

        await tester.tap(find.text('Check-Out Sekarang'));
        await pumpFrames(tester, 20);
        expect(find.text('Presensi Hari Ini Selesai'), findsOneWidget);
        expect(find.text('0j 0m'), findsOneWidget);

        // Unmount agar Timer.periodic jam pada hero card ter-cancel.
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump();
      },
    );

    testWidgets(
      'Mobile Dashboard menampilkan blocked error saat akun belum terhubung ke karyawan',
      (tester) async {
        const mobileSize = Size(390, 844);
        await setViewport(tester, mobileSize);

        await tester.pumpWidget(
          createTestApp(
            screenSize: mobileSize,
            child: Scaffold(
              body: EmployeeDashboardScreen(
                user: makeUser(employeeId: ''),
                initialHeroState: EmployeePresenceHeroState.notCheckedIn,
              ),
            ),
          ),
        );
        await pumpFrames(tester);

        expect(
          find.textContaining('Akun Anda belum terhubung ke data karyawan'),
          findsOneWidget,
        );

        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump();
      },
    );

    testWidgets(
      'Mobile Presence merender Riwayat, BottomSheet Detail, dan Jadwal Shift Saya tanpa overflow',
      (tester) async {
        const mobileSize = Size(390, 844);
        await setViewport(tester, mobileSize);

        await tester.pumpWidget(
          createTestApp(
            screenSize: mobileSize,
            child: const EmployeePresenceScreen(
              initialTimeZone: IndonesiaTimeZone.wib,
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Presensi'), findsOneWidget);
        expect(find.text('Riwayat Presensi'), findsOneWidget);
        expect(find.text('Jadwal Shift Saya'), findsOneWidget);

        // Buka Detail Presensi (Bottom Sheet pada Mobile)
        await tester.ensureVisible(find.text('Detail').first);
        await tester.pumpAndSettle();
        await tester.tap(find.text('Detail').first);
        await tester.pumpAndSettle();

        expect(find.text('Detail Presensi'), findsOneWidget);
        expect(find.text('Lokasi GPS Check-In'), findsOneWidget);
        expect(find.text('Tutup'), findsOneWidget);

        await tester.tap(find.text('Tutup'));
        await tester.pumpAndSettle();
        expect(find.text('Detail Presensi'), findsNothing);

        // Pindah ke tab Jadwal Shift Saya
        await tester.ensureVisible(find.text('Jadwal Shift Saya'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Jadwal Shift Saya'));
        await tester.pumpAndSettle();
        expect(find.text('Hari Ini'), findsOneWidget);
        expect(find.text('Lintas Hari'), findsOneWidget);
      },
    );

    testWidgets(
      'Web merender DataTable Riwayat, filter status, Dialog Detail, dan Jadwal Shift',
      (tester) async {
        const desktopSize = Size(1280, 900);
        await setViewport(tester, desktopSize);

        await tester.pumpWidget(
          createTestApp(
            screenSize: desktopSize,
            child: const EmployeePresenceScreen(),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(DataTable), findsOneWidget);

        // Filter status LATE (tombol filter ada di toolbar sebelum badge di DataTable)
        await tester.tap(find.text('LATE').first);
        await tester.pumpAndSettle();
        expect(find.text('Macet arah studio'), findsOneWidget);
        expect(find.text('Cuti tahunan disetujui'), findsNothing);

        // Buka modal Detail pada Web (Dialog)
        await tester.ensureVisible(find.text('Detail').first);
        await tester.pumpAndSettle();
        await tester.tap(find.text('Detail').first);
        await tester.pumpAndSettle();

        expect(find.byType(Dialog), findsOneWidget);
        expect(find.text('Detail Presensi'), findsOneWidget);
        expect(find.text('-6.208812, 106.845604'), findsOneWidget);

        await tester.tap(find.text('Tutup'));
        await tester.pumpAndSettle();
        expect(find.byType(Dialog), findsNothing);

        // Pindah ke Jadwal Shift Saya dengan data dari PresenceProvider
        await tester.tap(find.text('Jadwal Shift Saya'));
        await tester.pumpAndSettle();
        expect(find.text('7 Hari Ke Depan'), findsOneWidget);
        expect(find.text('Shift Malam'), findsOneWidget);
      },
    );

    testWidgets(
      'Web Riwayat Presensi menampilkan empty state saat repository mengembalikan daftar kosong',
      (tester) async {
        const desktopSize = Size(1280, 800);
        await setViewport(tester, desktopSize);

        final emptyHistoryProvider = PresenceProvider(
          repository: FakePresenceRepository(initialHistories: const []),
        );
        await tester.pumpWidget(
          createTestApp(
            screenSize: desktopSize,
            presenceProvider: emptyHistoryProvider,
            child: const EmployeePresenceScreen(),
          ),
        );
        await tester.pumpAndSettle();

        expect(
          find.textContaining('Belum ada riwayat presensi'),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'Web Jadwal Shift Saya menampilkan empty state saat repository mengembalikan daftar kosong',
      (tester) async {
        const desktopSize = Size(1280, 800);
        await setViewport(tester, desktopSize);

        final emptyPresenceProvider = PresenceProvider(
          repository: FakePresenceRepository(initialAssignments: const []),
        );
        await tester.pumpWidget(
          createTestApp(
            screenSize: desktopSize,
            presenceProvider: emptyPresenceProvider,
            child: const EmployeePresenceScreen(),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('Jadwal Shift Saya'));
        await tester.pumpAndSettle();
        expect(find.textContaining('Tidak ada jadwal'), findsOneWidget);
      },
    );

    testWidgets(
      'EmployeeShell menampilkan EmployeePresenceView saat navigasi Presensi dipilih',
      (tester) async {
        const mobileSize = Size(390, 844);
        await setViewport(tester, mobileSize);

        await tester.pumpWidget(
          createTestApp(screenSize: mobileSize, child: const EmployeeShell()),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('Presensi'));
        await tester.pumpAndSettle();

        expect(find.text('Riwayat Presensi'), findsOneWidget);
        expect(find.text('Jadwal Shift Saya'), findsOneWidget);
      },
    );
  });
}
