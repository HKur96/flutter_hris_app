import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_hris_app/core/config/app_constants.dart';
import 'package:flutter_hris_app/core/config/enum.dart';
import 'package:flutter_hris_app/core/shared/app_secure_storage.dart';
import 'package:flutter_hris_app/modules/auth/domain/entity/user.dart';
import 'package:flutter_hris_app/modules/auth/presentation/provider/auth_provider.dart';
import 'package:flutter_hris_app/modules/onboarding/presentation/screen/onboarding_screen.dart';
import 'package:flutter_hris_app/modules/onboarding/presentation/widget/second_step_widget.dart';
import 'package:flutter_hris_app/modules/onboarding/presentation/widget/wizard_step_footer.dart';
import '../../helpers/test_helpers.dart';

void main() {
  setUpAll(() {
    setupTestEnvironment();
  });

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
  });

  Future<void> setDesktopViewport(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1280, 960);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  Future<void> tapButton(WidgetTester tester, String label) async {
    final finder = find.text(label);
    final verticalScrollables = <ScrollableState>[];
    tester.element(finder).visitAncestorElements((ancestor) {
      if (ancestor is StatefulElement && ancestor.state is ScrollableState) {
        final scrollable = ancestor.state as ScrollableState;
        if (scrollable.position.axis == Axis.vertical) {
          verticalScrollables.add(scrollable);
        }
      }
      return true;
    });
    for (final scrollable in verticalScrollables) {
      final targetRenderObject = tester.element(finder).renderObject;
      if (targetRenderObject != null) {
        await scrollable.position.ensureVisible(
          targetRenderObject,
          alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
        );
        await tester.pumpAndSettle();
      }
    }
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  group('OnboardingScreen Widget Tests (_handleCompleteOnboarding & Wizard)', () {
    testWidgets(
      'Validasi Step 1 mencegah lanjut ke Step 2 jika Nama Usaha kosong',
      (tester) async {
        await setDesktopViewport(tester);
        final fakeRepo = FakeAuthRepository();
        final authProvider = AuthProvider(repository: fakeRepo);

        await tester.pumpWidget(
          createTestApp(
            authProvider: authProvider,
            screenSize: const Size(1280, 960),
            child: const OnboardingScreen(),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Langkah 1 dari 4: Profil Bisnis'), findsOneWidget);

        await tapButton(tester, 'Lanjutkan ke Jam Kerja');

        expect(find.text('Nama usaha / toko wajib diisi'), findsOneWidget);
        expect(find.text('Langkah 1 dari 4: Profil Bisnis'), findsOneWidget);
        expect(
          find.text('Langkah 2 dari 4: Jam Kerja & Fitur Shift'),
          findsNothing,
        );
      },
    );

    testWidgets(
      'Alur sukses Step 1 -> 4 memanggil initStoreSetup dengan payload benar, simpan storage lokal, dan panggil onComplete',
      (tester) async {
        await setDesktopViewport(tester);
        final fakeRepo = FakeAuthRepository();
        final authProvider = AuthProvider(repository: fakeRepo);
        var onCompleteCalled = false;

        await tester.pumpWidget(
          createTestApp(
            authProvider: authProvider,
            screenSize: const Size(1280, 960),
            child: OnboardingScreen(
              onComplete: () => onCompleteCalled = true,
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Step 1: Isi nama usaha & pilih industri F&B
        await tester.enterText(
          find.widgetWithText(TextFormField, 'Contoh: CV Enam Kotak Mandiri'),
          '  Sixbox Roastery  ',
        );
        await tapButton(tester, IndustryType.fnb.title);
        await tapButton(tester, 'Lanjutkan ke Jam Kerja');

        // Step 2: Jam Kerja Reguler (default)
        expect(
          find.text('Langkah 2 dari 4: Jam Kerja & Fitur Shift'),
          findsOneWidget,
        );
        await tapButton(tester, 'Lanjutkan ke Sistem Upah');

        // Step 3: Pilih Gaji Pokok Tetap
        expect(
          find.text('Langkah 3 dari 4: Sistem Penggajian'),
          findsOneWidget,
        );
        await tapButton(tester, CompensationType.fixed.title);
        await tapButton(tester, 'Selesaikan & Masuk ke Dashboard');

        // Step 4: Ringkasan & selesaikan onboarding
        expect(
          find.text('Langkah 4 dari 4: Pengaturan Selesai'),
          findsOneWidget,
        );
        expect(find.text('Sixbox Roastery'), findsOneWidget);
        expect(find.text(IndustryType.fnb.title), findsOneWidget);
        expect(find.text('Jam Kerja Reguler'), findsOneWidget);
        expect(find.text('Gaji Pokok Tetap'), findsOneWidget);

        await tapButton(tester, 'Lanjut ke Dashboard');

        expect(fakeRepo.initStoreSetupCallCount, 1);
        expect(fakeRepo.lastInitStoreSetupPayload, {
          'storeName': 'Sixbox Roastery',
          'isShift': false,
          'industry': IndustryType.fnb.title,
          'defaultStartTime': '09:00',
          'defaultEndTime': '17:00',
          'breakTimeMinutes': 60,
        });
        expect(await AppSecureStorage().readOnboardingCompleted(), isTrue);
        expect(onCompleteCalled, isTrue);
      },
    );

    testWidgets(
      'Opsi Lainnya + Sistem Shift Bergantian mengirim nama industri kustom dan menavigasi ke AdminShell',
      (tester) async {
        await setDesktopViewport(tester);
        final fakeRepo = FakeAuthRepository();
        final authProvider = AuthProvider(repository: fakeRepo);

        await tester.pumpWidget(
          createTestApp(
            authProvider: authProvider,
            screenSize: const Size(1280, 960),
            routes: {
              AppConstants.kRouteAdminShell: (_) => const Scaffold(
                    body: Center(child: Text('Admin Shell Route')),
                  ),
            },
            child: const OnboardingScreen(),
          ),
        );
        await tester.pumpAndSettle();

        // Step 1: Pilih Lainnya -> validasi wajib jika kosong -> isi industri kustom
        await tester.enterText(
          find.widgetWithText(TextFormField, 'Contoh: CV Enam Kotak Mandiri'),
          'Sablon Nusantara',
        );
        await tapButton(tester, IndustryType.lainnya.title);
        await tapButton(tester, 'Lanjutkan ke Jam Kerja');
        expect(find.text('Sektor industri wajib diisi'), findsOneWidget);

        await tester.enterText(
          find.widgetWithText(
            TextFormField,
            'Contoh: Percetakan, Laundry, Agensi, dll.',
          ),
          'Sablon Kaos',
        );
        await tapButton(tester, 'Lanjutkan ke Jam Kerja');

        // Step 2: Pilih Sistem Shift Bergantian
        await tapButton(tester, 'Sistem Shift Bergantian');
        expect(
          find.textContaining('Jadwal shift spesifik (Pagi/Siang/Malam)'),
          findsOneWidget,
        );
        await tapButton(tester, 'Lanjutkan ke Sistem Upah');

        // Step 3: Default performance compensation
        await tapButton(tester, 'Lanjut: Tambah Barang Pertama');

        // Step 4: Pastikan summary menampilkan industri kustom & sistem shift
        expect(find.text('Sablon Nusantara'), findsOneWidget);
        expect(find.text('Sablon Kaos'), findsOneWidget);
        expect(find.text('Sistem Shift Bergantian'), findsOneWidget);

        await tapButton(tester, 'Lanjut ke Dashboard');

        expect(fakeRepo.initStoreSetupCallCount, 1);
        expect(fakeRepo.lastInitStoreSetupPayload?['industry'], 'Sablon Kaos');
        expect(fakeRepo.lastInitStoreSetupPayload?['isShift'], isTrue);
        expect(await AppSecureStorage().readOnboardingCompleted(), isTrue);
        expect(find.text('Admin Shell Route'), findsOneWidget);
      },
    );

    testWidgets(
      'Gagal initStoreSetup dengan errorMessage menampilkan error banner dan tidak menyelesaikan onboarding',
      (tester) async {
        await setDesktopViewport(tester);
        final fakeRepo = FakeAuthRepository()
          ..shouldFail = true
          ..failMessage = 'Server sedang bermasalah';
        final authProvider = AuthProvider(repository: fakeRepo);
        var onCompleteCalled = false;

        await tester.pumpWidget(
          createTestApp(
            authProvider: authProvider,
            screenSize: const Size(1280, 960),
            child: OnboardingScreen(
              onComplete: () => onCompleteCalled = true,
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.enterText(
          find.widgetWithText(TextFormField, 'Contoh: CV Enam Kotak Mandiri'),
          'Toko Gagal',
        );
        await tapButton(tester, 'Lanjutkan ke Jam Kerja');
        await tapButton(tester, 'Lanjutkan ke Sistem Upah');
        await tapButton(tester, 'Lanjut: Tambah Barang Pertama');

        await tapButton(tester, 'Lanjut ke Dashboard');

        expect(find.text('Server sedang bermasalah'), findsOneWidget);
        expect(await AppSecureStorage().readOnboardingCompleted(), isFalse);
        expect(onCompleteCalled, isFalse);
      },
    );

    testWidgets(
      'Exception dari repository tetap memblokir penyelesaian dan tampilkan pesan error',
      (tester) async {
        await setDesktopViewport(tester);
        final fakeRepo = FakeAuthRepository()..throwOnInitStoreSetup = true;
        final authProvider = AuthProvider(repository: fakeRepo);
        var onCompleteCalled = false;

        await tester.pumpWidget(
          createTestApp(
            authProvider: authProvider,
            screenSize: const Size(1280, 960),
            child: OnboardingScreen(
              onComplete: () => onCompleteCalled = true,
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.enterText(
          find.widgetWithText(TextFormField, 'Contoh: CV Enam Kotak Mandiri'),
          'Toko Exception',
        );
        await tapButton(tester, 'Lanjutkan ke Jam Kerja');
        await tapButton(tester, 'Lanjutkan ke Sistem Upah');
        await tapButton(tester, 'Lanjut: Tambah Barang Pertama');

        await tapButton(tester, 'Lanjut ke Dashboard');

        expect(
          find.textContaining('Unexpected repository error'),
          findsOneWidget,
        );
        expect(await AppSecureStorage().readOnboardingCompleted(), isFalse);
        expect(onCompleteCalled, isFalse);
      },
    );

    testWidgets(
      'Gagal initStoreSetup tanpa errorMessage tetap memblokir penyelesaian dan tampilkan pesan fallback',
      (tester) async {
        await setDesktopViewport(tester);
        final authProvider = _SilentFailAuthProvider(
          repository: FakeAuthRepository(),
        );
        var onCompleteCalled = false;

        await tester.pumpWidget(
          createTestApp(
            authProvider: authProvider,
            screenSize: const Size(1280, 960),
            child: OnboardingScreen(
              onComplete: () => onCompleteCalled = true,
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.enterText(
          find.widgetWithText(TextFormField, 'Contoh: CV Enam Kotak Mandiri'),
          'Toko Silent Fail',
        );
        await tapButton(tester, 'Lanjutkan ke Jam Kerja');
        await tapButton(tester, 'Lanjutkan ke Sistem Upah');
        await tapButton(tester, 'Lanjut: Tambah Barang Pertama');

        await tapButton(tester, 'Lanjut ke Dashboard');

        expect(
          find.text('Gagal menyimpan pengaturan usaha. Silakan coba lagi.'),
          findsOneWidget,
        );
        expect(await AppSecureStorage().readOnboardingCompleted(), isFalse);
        expect(onCompleteCalled, isFalse);
      },
    );

    testWidgets(
      'Menampilkan status loading selama _handleCompleteOnboarding berlangsung',
      (tester) async {
        await setDesktopViewport(tester);
        final fakeRepo = FakeAuthRepository()
          ..artificialDelay = const Duration(milliseconds: 250);
        final authProvider = AuthProvider(repository: fakeRepo);
        var onCompleteCalled = false;

        await tester.pumpWidget(
          createTestApp(
            authProvider: authProvider,
            screenSize: const Size(1280, 960),
            child: OnboardingScreen(
              onComplete: () => onCompleteCalled = true,
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.enterText(
          find.widgetWithText(TextFormField, 'Contoh: CV Enam Kotak Mandiri'),
          'Toko Loading',
        );
        await tapButton(tester, 'Lanjutkan ke Jam Kerja');
        await tapButton(tester, 'Lanjutkan ke Sistem Upah');
        await tapButton(tester, 'Lanjut: Tambah Barang Pertama');

        final completeButton = find.text('Lanjut ke Dashboard');
        await tester.ensureVisible(completeButton);
        await tester.tap(completeButton);
        await tester.pump();

        expect(find.byType(CircularProgressIndicator), findsOneWidget);
        expect(onCompleteCalled, isFalse);

        await tester.pumpAndSettle();
        expect(onCompleteCalled, isTrue);
      },
    );

    testWidgets(
      'Tinggi PageView dibatasi maksimal 80% tinggi layar dan konten dapat di-scroll tanpa overflow',
      (tester) async {
        const mobileScreenSize = Size(390, 700);
        tester.view.physicalSize = mobileScreenSize;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final fakeRepo = FakeAuthRepository();
        final authProvider = AuthProvider(repository: fakeRepo);

        await tester.pumpWidget(
          createTestApp(
            authProvider: authProvider,
            screenSize: mobileScreenSize,
            child: const OnboardingScreen(),
          ),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);

        final pageViewSize = tester.getSize(find.byType(PageView));
        expect(
          pageViewSize.height,
          lessThanOrEqualTo(mobileScreenSize.height * 0.8),
        );

        // Pastikan konten di dalam PageView dapat di-scroll vertikal & tetap bisa di-scroll ke tombol lanjut
        expect(
          find.descendant(
            of: find.byType(PageView),
            matching: find.byType(CustomScrollView),
          ),
          findsWidgets,
        );

        await tester.enterText(
          find.widgetWithText(TextFormField, 'Contoh: CV Enam Kotak Mandiri'),
          'Toko Layar Pendek',
        );
        await tester.drag(
          find.descendant(
            of: find.byType(PageView),
            matching: find.byType(CustomScrollView),
          ),
          const Offset(0, -350),
        );
        await tester.pumpAndSettle();
        await tapButton(tester, 'Lanjutkan ke Jam Kerja');

        expect(
          find.text('Langkah 2 dari 4: Jam Kerja & Fitur Shift'),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'Wide view pada layar tinggi 750px tidak mengalami RenderFlex overflow dan tetap bisa di-scroll',
      (tester) async {
        const wideShortScreen = Size(1280, 750);
        tester.view.physicalSize = wideShortScreen;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final fakeRepo = FakeAuthRepository();
        final authProvider = AuthProvider(repository: fakeRepo);

        await tester.pumpWidget(
          createTestApp(
            authProvider: authProvider,
            screenSize: wideShortScreen,
            child: const OnboardingScreen(),
          ),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);

        await tester.enterText(
          find.widgetWithText(TextFormField, 'Contoh: CV Enam Kotak Mandiri'),
          'Toko Web Pendek',
        );
        await tester.drag(
          find.descendant(
            of: find.byType(PageView),
            matching: find.byType(CustomScrollView),
          ),
          const Offset(0, -250),
        );
        await tester.pumpAndSettle();
        await tapButton(tester, 'Lanjutkan ke Jam Kerja');

        expect(
          find.text('Langkah 2 dari 4: Jam Kerja & Fitur Shift'),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'WizardStepFooter selalu berada di bawah PageView pada setiap langkah',
      (tester) async {
        await setDesktopViewport(tester);
        final fakeRepo = FakeAuthRepository();
        final authProvider = AuthProvider(repository: fakeRepo);

        await tester.pumpWidget(
          createTestApp(
            authProvider: authProvider,
            screenSize: const Size(1280, 960),
            child: const OnboardingScreen(),
          ),
        );
        await tester.pumpAndSettle();

        // Step 1: Footer tidak menampilkan tombol Kembali
        expect(find.text('Kembali'), findsNothing);
        expect(find.text('Lanjutkan ke Jam Kerja'), findsOneWidget);

        await tester.enterText(
          find.widgetWithText(TextFormField, 'Contoh: CV Enam Kotak Mandiri'),
          'Toko Footer Bawah',
        );
        await tapButton(tester, 'Lanjutkan ke Jam Kerja');

        expect(find.byType(SecondStepWidget), findsOneWidget);
        expect(find.text('Kembali'), findsOneWidget);

        final pageViewRect = tester.getRect(find.byType(PageView));
        final footerRect = tester.getRect(find.byType(WizardStepFooter));
        expect(footerRect.top, greaterThanOrEqualTo(pageViewRect.bottom));
      },
    );
  });
}

class _SilentFailAuthProvider extends AuthProvider {
  _SilentFailAuthProvider({required super.repository});

  @override
  Future<User?> initStoreSetup({
    required String storeName,
    required String defaultStartTime,
    required String defaultEndTime,
    required int breakTimeMinutes,
    required bool isShift,
    required String industry,
  }) async {
    return null;
  }
}
