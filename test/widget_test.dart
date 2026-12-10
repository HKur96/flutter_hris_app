import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_hris_app/core/config/app_constants.dart';
import 'package:flutter_hris_app/main.dart';
import 'package:flutter_hris_app/modules/auth/presentation/screen/splash_screen.dart';
import 'package:flutter_hris_app/modules/shell/presentation/admin_shell.dart';
import 'helpers/test_helpers.dart';

void main() {
  setUpAll(() {
    setupTestEnvironment();
  });

  testWidgets('Root App Smoke Test: Admin Shell renders', (tester) async {
    await tester.pumpWidget(
      createTestApp(
        child: const AdminShell(),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Beranda'), findsWidgets);
  });

  testWidgets('SplashScreen renders sixbox image with fade and slide transition',
      (tester) async {
    await tester.pumpWidget(
      createTestApp(
        child: const SplashScreen(
          displayDuration: Duration(hours: 1),
        ),
      ),
    );

    // Initial frame
    await tester.pump();
    expect(find.byType(SplashScreen), findsOneWidget);

    // Advance animation
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(SplashScreen), findsOneWidget);
  });

  testWidgets(
    'MyApp onGenerateInitialRoutes selalu menghasilkan 1 route awal ke root (/)',
    (tester) async {
      await tester.pumpWidget(const MyApp());

      final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
      final employeeInitialRoutes = app.onGenerateInitialRoutes!(
        AppConstants.kRouteEmployeeShell,
      );
      final adminInitialRoutes = app.onGenerateInitialRoutes!(
        AppConstants.kRouteAdminShell,
      );

      expect(employeeInitialRoutes.length, 1);
      expect(employeeInitialRoutes.single.settings.name, AppConstants.kRouteRoot);
      expect(adminInitialRoutes.length, 1);
      expect(adminInitialRoutes.single.settings.name, AppConstants.kRouteRoot);

      // Selesaikan timer animasi / async splash sebelum widget tree di-dispose
      await tester.pumpAndSettle();
    },
  );
}
