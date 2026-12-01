import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:integration_test/integration_test.dart';
import 'package:provider/provider.dart';

import 'package:flutter_hris_app/core/config/app_constants.dart';
import 'package:flutter_hris_app/core/config/enum.dart';
import 'package:flutter_hris_app/core/config/global.dart';
import 'package:flutter_hris_app/core/shared/app_secure_storage.dart';
import 'package:flutter_hris_app/core/theme/app_theme.dart';
import 'package:flutter_hris_app/modules/auth/domain/entity/user.dart';
import 'package:flutter_hris_app/modules/auth/presentation/provider/auth_provider.dart';
import 'package:flutter_hris_app/modules/auth/presentation/screen/splash_screen.dart';
import 'package:flutter_hris_app/modules/onboarding/presentation/screen/onboarding_screen.dart';
import 'package:flutter_hris_app/modules/onboarding/presentation/screen/owner_setup_screen.dart';
import 'package:flutter_hris_app/modules/shell/presentation/admin_shell.dart';
import 'package:flutter_hris_app/modules/shell/presentation/employee_shell.dart';
import '../test/helpers/test_helpers.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    setupTestEnvironment();
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
  });

  Widget buildIntegrationApp(AuthProvider authProvider) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<AuthProvider>.value(value: authProvider),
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
        initialRoute: AppConstants.kRouteRoot,
        routes: {
          AppConstants.kRouteRoot: (_) => const SplashScreen(
                animationDuration: Duration(milliseconds: 50),
                displayDuration: Duration(milliseconds: 50),
              ),
          AppConstants.kRouteOwnerSetup: (_) => const OwnerSetupScreen(),
          AppConstants.kRouteOnboarding: (_) => const OnboardingScreen(),
          AppConstants.kRouteAdminShell: (_) => const AdminShell(),
          AppConstants.kRouteEmployeeShell: (_) => const EmployeeShell(),
        },
      ),
    );
  }

  Future<void> tapText(WidgetTester tester, String label) async {
    final finder = find.text(label);
    await Scrollable.ensureVisible(
      tester.element(finder),
      alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
    );
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  group('Onboarding End-to-End Integration Tests', () {
    testWidgets(
      'Splash -> Onboarding (4 langkah) -> _handleCompleteOnboarding -> AdminShell',
      (tester) async {
        final fakeRepo = FakeAuthRepository()
          ..onboardingCompletedFlag = false;
        fakeRepo.users['owner@sixbox.id'] = User(
          id: 'owner-1',
          name: 'Owner Sixbox',
          employeeId: 'emp-owner-1',
          email: 'owner@sixbox.id',
          role: Role.owner,
          isActive: true,
          storeName: 'Default Store',
          createdAt: DateTime(2026, 1, 1),
          updatedAt: DateTime(2026, 1, 1),
        );

        final authProvider = AuthProvider(repository: fakeRepo);
        await authProvider.login('owner@sixbox.id', 'secret123');

        await tester.pumpWidget(buildIntegrationApp(authProvider));
        await tester.pumpAndSettle();

        // Splash mengarahkan ke OnboardingScreen karena isOnboardingCompleted = false
        expect(find.byType(OnboardingScreen), findsOneWidget);
        expect(find.text('Langkah 1 dari 4: Profil Bisnis'), findsOneWidget);

        // Step 1: Isi nama usaha & pilih industri Retail
        await tester.enterText(
          find.widgetWithText(TextFormField, 'Contoh: CV Enam Kotak Mandiri'),
          'Sixbox Mart Pusat',
        );
        await tapText(tester, IndustryType.retail.title);
        await tapText(tester, 'Lanjutkan ke Jam Kerja');

        // Step 2: Pilih durasi istirahat 30 menit (Reguler)
        expect(
          find.text('Langkah 2 dari 4: Jam Kerja & Fitur Shift'),
          findsOneWidget,
        );
        final dropdownFinder = find.byType(DropdownButton<int>);
        await Scrollable.ensureVisible(
          tester.element(dropdownFinder),
          alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
        );
        await tester.pumpAndSettle();
        await tester.tap(dropdownFinder);
        await tester.pumpAndSettle();
        await tester.tap(find.text('30 menit').last);
        await tester.pumpAndSettle();
        await tapText(tester, 'Lanjutkan ke Sistem Upah');

        // Step 3: Pilih Sistem Hybrid
        expect(
          find.text('Langkah 3 dari 4: Sistem Penggajian'),
          findsOneWidget,
        );
        await tapText(tester, CompensationType.hybrid.title);
        await tapText(tester, 'Lanjut: Tambah Barang Pertama');

        // Step 4: Verifikasi ringkasan & selesaikan onboarding
        expect(
          find.text('Langkah 4 dari 4: Pengaturan Selesai'),
          findsOneWidget,
        );
        expect(find.text('Sixbox Mart Pusat'), findsOneWidget);
        expect(find.text(IndustryType.retail.title), findsOneWidget);
        expect(find.text('Jam Kerja Reguler'), findsOneWidget);
        expect(find.text('Sistem Hybrid'), findsOneWidget);

        await tapText(tester, 'Lanjut ke Dashboard');

        // Terverifikasi masuk AdminShell & storage lokal terupdate
        expect(find.byType(AdminShell), findsOneWidget);
        expect(find.text('Beranda'), findsWidgets);
        expect(fakeRepo.initStoreSetupCallCount, 1);
        expect(fakeRepo.lastInitStoreSetupPayload, {
          'storeName': 'Sixbox Mart Pusat',
          'isShift': false,
          'industry': IndustryType.retail.title,
          'defaultStartTime': '09:00',
          'defaultEndTime': '17:00',
          'breakTimeMinutes': 30,
        });
        expect(await AppSecureStorage().readOnboardingCompleted(), isTrue);
      },
    );

    testWidgets(
      'Gagal simpan onboarding saat API error lalu berhasil masuk AdminShell setelah retry',
      (tester) async {
        final fakeRepo = FakeAuthRepository()
          ..onboardingCompletedFlag = false
          ..failMessage = 'Timeout koneksi server';

        final authProvider = AuthProvider(repository: fakeRepo)
          ..setUser(
            User(
              id: 'owner-2',
              name: 'Owner Retry',
              employeeId: 'emp-owner-2',
              email: 'retry@sixbox.id',
              role: Role.owner,
              isActive: true,
              storeName: 'Default Store',
              createdAt: DateTime(2026, 1, 1),
              updatedAt: DateTime(2026, 1, 1),
            ),
          );

        await tester.pumpWidget(buildIntegrationApp(authProvider));
        await tester.pumpAndSettle();

        expect(find.byType(OnboardingScreen), findsOneWidget);

        // Lengkapi Step 1 -> Step 4
        await tester.enterText(
          find.widgetWithText(TextFormField, 'Contoh: CV Enam Kotak Mandiri'),
          'Konveksi Maju',
        );
        await tapText(tester, 'Lanjutkan ke Jam Kerja');
        await tapText(tester, 'Lanjutkan ke Sistem Upah');
        await tapText(tester, 'Lanjut: Tambah Barang Pertama');

        // Percobaan 1: API gagal saat submit onboarding
        fakeRepo.shouldFail = true;
        await tapText(tester, 'Lanjut ke Dashboard');

        expect(find.byType(OnboardingScreen), findsOneWidget);
        expect(find.byType(AdminShell), findsNothing);
        expect(find.text('Timeout koneksi server'), findsOneWidget);
        expect(await AppSecureStorage().readOnboardingCompleted(), isFalse);

        // Percobaan 2: Koneksi pulih -> Retry berhasil masuk AdminShell
        fakeRepo.shouldFail = false;
        await tapText(tester, 'Lanjut ke Dashboard');

        expect(find.byType(AdminShell), findsOneWidget);
        expect(fakeRepo.initStoreSetupCallCount, 2);
        expect(await AppSecureStorage().readOnboardingCompleted(), isTrue);
      },
    );
  });
}
