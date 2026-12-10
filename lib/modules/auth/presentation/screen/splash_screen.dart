import 'package:flutter/material.dart';
import 'package:flutter_hris_app/modules/auth/presentation/provider/auth_provider.dart';
import 'package:flutter_hris_app/core/config/app_constants.dart';
import 'package:flutter_hris_app/core/theme/app_colors.dart';
import 'package:provider/provider.dart';

class SplashScreen extends StatefulWidget {
  final Duration animationDuration;
  final Duration displayDuration;

  const SplashScreen({
    super.key,
    this.animationDuration = const Duration(milliseconds: 1400),
    this.displayDuration = const Duration(milliseconds: 2500),
  });

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fadeAnimation;
  late final Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: widget.animationDuration,
    );

    // Animasi Geser: bergerak nyata dari arah bawah layar (Offset 2.2) menuju tengah layar (Offset.zero)
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0.0, 2.2),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));

    // Animasi Fade In: transparansi 0.0 -> 1.0 secara bertahap saat logo bergerak naik
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.75, curve: Curves.easeIn),
      ),
    );

    _controller.forward();
    _handleNavigation();
  }

  bool get _isCurrentRoute => ModalRoute.of(context)?.isCurrent ?? true;

  Future<void> _handleNavigation() async {
    final setupStatus = await context.read<AuthProvider>().checkSetupStatus();

    if (!mounted || !_isCurrentRoute) return;

    if (setupStatus == null || setupStatus.needsSetup) {
      Navigator.of(context).pushReplacementNamed(AppConstants.kRouteOwnerSetup);
      return;
    }

    if (!setupStatus.isOnboardingCompleted) {
      Navigator.of(context).pushReplacementNamed(AppConstants.kRouteOnboarding);
      return;
    }

    final authProvider = context.read<AuthProvider>();
    final user = await authProvider.refreshProfile();

    if (!mounted || !_isCurrentRoute) return;

    final targetRoute = user?.isEmployee == true
        ? AppConstants.kRouteEmployeeShell
        : AppConstants.kRouteAdminShell;

    Navigator.of(context).pushReplacementNamed(targetRoute);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          // Tap di layar untuk memutar ulang animasi saat melihat preview
          if (_controller.isCompleted) {
            _controller.reset();
            _controller.forward();
          }
        },
        child: Center(
          child: FadeTransition(
            opacity: _fadeAnimation,
            child: SlideTransition(
              position: _slideAnimation,
              child: Image.asset(
                'assets/images/sixbox.png',
                width: 180,
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) {
                  return const Icon(
                    Icons.business_rounded,
                    size: 96,
                    color: AppColors.primary,
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}
