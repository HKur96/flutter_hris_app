import 'package:flutter/material.dart';
import 'package:flutter_hris_app/core/components/app_primary_button.dart';
import 'package:flutter_hris_app/core/components/app_text_field.dart';
import 'package:flutter_hris_app/core/config/app_constants.dart';
import 'package:flutter_hris_app/core/config/extension.dart';
import 'package:flutter_hris_app/core/helper/validator.dart';
import 'package:flutter_hris_app/core/theme/app_theme.dart';
import 'package:flutter_hris_app/modules/auth/presentation/provider/auth_provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();

  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  Future<void> _handleSubmitLogin() async {
    final authProvider = context.read<AuthProvider>();
    if (authProvider.isLoadingLogin) return;
    if (_formKey.currentState?.validate() != true) return;

    final user = await authProvider.login(
      _emailController.text.trim(),
      _passwordController.text,
    );

    if (user == null || !mounted) return;

    final targetRoute = user.isEmployee
        ? AppConstants.kRouteEmployeeShell
        : AppConstants.kRouteAdminShell;

    Navigator.of(context).pushNamedAndRemoveUntil(targetRoute, (_) => false);
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surfaceContainerLow,
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: LayoutBuilder(
            builder: (context, constraints) {
              if (constraints.maxWidth < 600) {
                return _buildMobileView();
              }
              return _buildWideView();
            },
          ),
        ),
      ),
    );
  }

  Widget _buildMobileView() {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.gutterLg,
        vertical: AppSpacing.section,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: _buildContent(),
      ),
    );
  }

  Widget _buildWideView() {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.gutterLg,
          vertical: AppSpacing.section,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Centered Crisp Login Card (max-w 420px)
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Container(
                padding: const EdgeInsets.all(AppSpacing.section),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                  border: Border.all(color: AppColors.outlineVariant),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: _buildContent(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildContent() {
    return [
      Text('Masuk ke Akun Anda', style: AppTypography.headlineLg),
      const SizedBox(height: AppSpacing.gutterXs),
      Text(
        'Gunakan email dan kata sandi yang terdaftar.',
        style: AppTypography.bodyMd.copyWith(color: AppColors.onSurfaceVariant),
      ),
      const SizedBox(height: AppSpacing.gutterXl),

      // Alert Banner (Error or Session Warning)
      Selector<AuthProvider, String?>(
        selector: (_, p) => p.errorMessage,
        builder: (context, errorMessage, _) {
          if (errorMessage == null || errorMessage.isEmpty) {
            return const SizedBox.shrink();
          }

          return Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.gutterLg),
            child: _AlertBanner(message: errorMessage),
          );
        },
      ),

      // Field Email
      AppTextField(
        label: 'Email',
        controller: _emailController,
        hintText: 'nama@perusahaan.com',
        keyboardType: TextInputType.emailAddress,
        validator: (val) => Validators.emailValidator(val?.trim()),
      ),
      const SizedBox(height: AppSpacing.gutterLg),

      // Field Kata Sandi
      AppTextField(
        label: 'Kata Sandi',
        controller: _passwordController,
        hintText: 'Masukkan kata sandi',
        isPassword: true,
        textInputAction: TextInputAction.done,
        validator: (val) => Validators.regularValidator('Kata sandi', val),
        onSubmitted: (_) => _handleSubmitLogin(),
      ),
      SizedBox(
        height: (context.isMobile) ? AppSpacing.cardPad : AppSpacing.gutterLg,
      ),

      // Submit Button
      Selector<AuthProvider, bool>(
        selector: (_, p) => p.isLoadingLogin,
        builder: (_, isLoading, _) {
          return AppPrimaryButton(
            label: 'Masuk',
            isFullWidth: true,
            isLoading: isLoading,
            onPressed: _handleSubmitLogin,
          );
        },
      ),
    ];
  }
}

class _AlertBanner extends StatelessWidget {
  final String message;

  const _AlertBanner({required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.gutterMd),
      decoration: BoxDecoration(
        color: AppColors.statusDangerBg,
        borderRadius: BorderRadius.circular(AppSpacing.radiusDefault),
        border: Border.all(color: AppColors.statusDangerBorder),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Icon(
              Icons.error_outline,
              color: AppColors.statusDanger,
              size: 16,
            ),
          ),
          const SizedBox(width: AppSpacing.gutterSm),
          Expanded(
            child: Text(
              message,
              style: GoogleFonts.inter(
                fontSize: 12,
                fontWeight: FontWeight.w400,
                color: AppColors.statusDanger,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
