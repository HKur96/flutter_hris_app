import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_hris_app/core/helper/navigator_observer_helper.dart';
import 'package:flutter_hris_app/modules/auth/data/repository/auth_repository_impl.dart';
import 'package:flutter_hris_app/modules/auth/presentation/provider/auth_provider.dart';
import 'package:flutter_hris_app/modules/auth/presentation/screen/login_screen.dart';
import 'package:flutter_hris_app/modules/auth/presentation/screen/splash_screen.dart';
import 'package:flutter_hris_app/core/config/app_constants.dart';
import 'package:flutter_hris_app/core/config/global.dart';
import 'package:flutter_hris_app/modules/employee/data/repository/employee_repository_impl.dart';
import 'package:flutter_hris_app/modules/employee/presentation/provider/employee_provider.dart';
import 'package:flutter_hris_app/modules/onboarding/presentation/screen/onboarding_screen.dart';
import 'package:flutter_hris_app/modules/onboarding/presentation/screen/owner_setup_screen.dart';
import 'package:flutter_hris_app/modules/presence/data/repository/presence_repository_impl.dart';
import 'package:flutter_hris_app/modules/presence/presentation/provider/presence_provider.dart';
import 'package:flutter_hris_app/modules/piece_rate/data/repository/piece_rate_repository_impl.dart';
import 'package:flutter_hris_app/modules/piece_rate/presentation/provider/piece_rate_provider.dart';
import 'package:flutter_hris_app/modules/overtime/data/repository/overtime_repository_impl.dart';
import 'package:flutter_hris_app/modules/overtime/presentation/provider/overtime_provider.dart';
import 'package:flutter_hris_app/modules/shift/data/repository/shift_repository_impl.dart';
import 'package:flutter_hris_app/modules/shift/presentation/provider/shift_provider.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'package:requests_inspector/requests_inspector.dart';

import 'core/config/admin_routes.dart';
import 'core/config/employee_routes.dart';
import 'core/theme/app_theme.dart';
import 'modules/shell/presentation/admin_shell.dart';
import 'modules/shell/presentation/employee_shell.dart';

final routeObserver = NavigatorObserverHelper();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  runApp(RequestsInspector(enabled: kDebugMode, child: const MyApp()));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: MultiProvider(
        providers: [
          ChangeNotifierProvider(
            create: (_) => AuthProvider(repository: AuthRepositoryImpl()),
          ),
          ChangeNotifierProvider(
            create: (_) =>
                EmployeeProvider(repository: EmployeeRepositoryImpl()),
          ),
          ChangeNotifierProvider(
            create: (_) => ShiftProvider(repository: ShiftRepositoryImpl()),
          ),
          ChangeNotifierProvider(
            create: (_) =>
                PresenceProvider(repository: PresenceRepositoryImpl()),
          ),
          ChangeNotifierProvider(
            create: (_) =>
                PieceRateProvider(repository: PieceRateRepositoryImpl()),
          ),
          ChangeNotifierProvider(
            create: (_) =>
                OvertimeProvider(OvertimeRepositoryImpl()),
          ),
        ],
        child: MaterialApp(
          title: 'Sixbox HRIS',
          debugShowCheckedModeBanner: false,
          navigatorKey: gNavigatorKey,
          theme: AppTheme.lightTheme,
          locale: const Locale('in', 'ID'),
          supportedLocales: const [Locale('in', 'ID')],
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
          ],
          navigatorObservers: <NavigatorObserver>[routeObserver],
          initialRoute: AppConstants.kRouteRoot,
          onGenerateInitialRoutes: (_) => [
            MaterialPageRoute<void>(
              settings: const RouteSettings(name: AppConstants.kRouteRoot),
              builder: (_) => const SplashScreen(),
            ),
          ],
          routes: {
            AppConstants.kRouteRoot: (context) => const SplashScreen(),
            AppConstants.kRouteOwnerSetup: (context) =>
                const OwnerSetupScreen(),
            AppConstants.kRouteOnboarding: (context) =>
                const OnboardingScreen(),
            AppConstants.kRouteSplash: (context) => const SplashScreen(),
            AppConstants.kRouteLogin: (context) => const LoginScreen(),
            AppConstants.kRouteAdminShell: (context) => const AdminShell(),
            AppConstants.kRouteEmployeeShell: (context) =>
                const EmployeeShell(),
            ...AdminRoutes.routes,
            ...EmployeeRoutes.routes,
          },
        ),
      ),
    );
  }
}
