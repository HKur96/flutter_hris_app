import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_hris_app/core/config/enum.dart';
import 'package:flutter_hris_app/core/theme/app_colors.dart';
import 'package:flutter_hris_app/core/theme/app_spacing.dart';
import 'package:flutter_hris_app/core/theme/app_typography.dart';
import 'package:flutter_hris_app/modules/auth/presentation/provider/auth_provider.dart';
import 'package:flutter_hris_app/core/config/app_constants.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

final GlobalKey<NavigatorState> gNavigatorKey = GlobalKey<NavigatorState>();

/// Menyetel apakah screen akan berorientasi Portrait atau Landscape.
void gSetDeviceOrientations({bool isLandscape = false}) {
  SystemChrome.setPreferredOrientations(
    isLandscape
        ? [
            DeviceOrientation.landscapeLeft,
            DeviceOrientation.landscapeRight,
            // DeviceOrientation.portraitUp,
            // DeviceOrientation.portraitDown,
          ]
        : [DeviceOrientation.portraitUp],
  );
}

/// Dialog Konfirmasi Logout Destruktif mirip _showSoftDeleteDialog
void showLogoutConfirmationDialog(BuildContext context) {
  final user = context.read<AuthProvider>().user;
  showDialog(
    context: context,
    builder: (dialogCtx) => AlertDialog(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: Color(0xFFE5EEFF)),
      ),
      titlePadding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
      contentPadding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
      actionsPadding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
      title: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: const BoxDecoration(
              color: Color(0xFFFEE2E2),
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: const Icon(
              Icons.logout_rounded,
              color: Color(0xFFDC2626),
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Keluar dari Akun?',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: Color(0xFF0B1C30),
              ),
            ),
          ),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          RichText(
            text: TextSpan(
              text: 'Sesi akun ',
              style: GoogleFonts.inter(
                fontSize: 12.5,
                color: Color(0xFF3F493F),
                height: 1.45,
              ),
              children: [
                TextSpan(
                  text: user?.email ?? 'Anda',
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF0B1C30),
                  ),
                ),
                const TextSpan(
                  text: ' akan ditutup pada perangkat ini. Anda harus masuk kembali untuk mengelola sistem.',
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Catatan Keamanan & Integritas Data
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Color(0xFFEFF4FF),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Color(0xFFE5EEFF)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.security_rounded,
                  size: 16,
                  color: Color(0xFF15803D),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Seluruh data toko, profil karyawan, jadwal shift, dan laporan payroll tetap tersimpan aman di database cloud.',
                    style: GoogleFonts.inter(
                      fontSize: 11,
                      color: Color(0xFF3F493F),
                      height: 1.35,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      actions: [
        Row(
          children: [
            Expanded(
              flex: 5,
              child: SizedBox(
                height: 40,
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Color(0xFF0B1C30),
                    side: const BorderSide(color: Color(0xFFE5EEFF)),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  onPressed: () => Navigator.of(dialogCtx).pop(),
                  child: Text(
                    'Batal',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              flex: 7,
              child: SizedBox(
                height: 40,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFDC2626),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  onPressed: () async {
                    final navigator = Navigator.of(context);
                    Navigator.of(dialogCtx).pop();
                    await context.read<AuthProvider>().logout();
                    navigator.pushNamedAndRemoveUntil(
                      AppConstants.kRouteLogin,
                      (route) => false,
                    );
                  },
                  child: Text(
                    'Ya, Keluar',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    ),
  );
}

Future<bool> showCustomDialog(
  BuildContext context, {
  required String title,
  required String message,
  required DialogType type,
  required String confirmButtonText,
  required Function() onConfirm,
}) async {
  final result = await showDialog<bool>(
    context: context,
    barrierDismissible: true,
    builder: (dialogContext) {
      return Dialog(
        backgroundColor: AppColors.surface,
        insetPadding: const EdgeInsets.all(AppSpacing.gutterLg),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
          side: const BorderSide(color: AppColors.outlineVariant),
        ),
        clipBehavior: Clip.antiAlias,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 440),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.all(AppSpacing.gutterXl),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: AppTypography.titleMd.copyWith(
                        fontSize: 20,
                        height: 28 / 20,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.gutterMd),
                    Text.rich(
                      TextSpan(
                        style: AppTypography.bodyMd.copyWith(
                          color: AppColors.onSurfaceVariant,
                        ),
                        children: [TextSpan(text: message)],
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.gutterXl,
                  vertical: AppSpacing.gutterMd,
                ),
                decoration: const BoxDecoration(
                  color: AppColors.surfaceContainerLow,
                  border: Border(
                    top: BorderSide(color: AppColors.outlineVariant),
                  ),
                ),
                child: Wrap(
                  alignment: WrapAlignment.end,
                  spacing: AppSpacing.gutterSm,
                  runSpacing: AppSpacing.gutterSm,
                  children: [
                    OutlinedButton(
                      onPressed: () => Navigator.of(dialogContext).pop(false),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(0, 40),
                        backgroundColor: AppColors.surface,
                        side: const BorderSide(color: AppColors.outlineVariant),
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.gutterLg,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(
                            AppSpacing.radiusDefault,
                          ),
                        ),
                      ),
                      child: Text(
                        'Batal',
                        style: AppTypography.labelLg.copyWith(
                          color: AppColors.onSurface,
                        ),
                      ),
                    ),
                    ElevatedButton(
                      onPressed: () => Navigator.of(dialogContext).pop(true),
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size(0, 40),
                        elevation: 0,
                        backgroundColor: type == DialogType.confirm
                            ? AppColors.primary
                            : AppColors.error,
                        foregroundColor: AppColors.onPrimary,
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.gutterLg,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(
                            AppSpacing.radiusDefault,
                          ),
                        ),
                      ),
                      child: Text(
                        confirmButtonText,
                        style: AppTypography.labelLg.copyWith(
                          color: AppColors.onPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    },
  );

  return result == true;
}

void showMessage(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}
