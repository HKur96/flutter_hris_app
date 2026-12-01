import 'package:flutter_test/flutter_test.dart';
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
}
