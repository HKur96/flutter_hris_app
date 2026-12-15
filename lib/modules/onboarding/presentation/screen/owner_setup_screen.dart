import 'package:flutter/material.dart';
import 'package:flutter_hris_app/core/components/app_text_field.dart';
import 'package:flutter_hris_app/core/config/app_constants.dart';
import 'package:flutter_hris_app/core/helper/validator.dart';
import 'package:flutter_hris_app/core/shared/builder/responsive_builder.dart';
import 'package:flutter_hris_app/core/theme/app_theme.dart';
import 'package:flutter_hris_app/modules/auth/presentation/provider/auth_provider.dart';
import 'package:provider/provider.dart';

class OwnerSetupScreen extends StatefulWidget {
  const OwnerSetupScreen({super.key});

  @override
  State<OwnerSetupScreen> createState() => _OwnerSetupScreenState();
}

class _OwnerSetupScreenState extends State<OwnerSetupScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey();

  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  // ValueNotifiers untuk setiap state UI
  final _obscurePasswordNotifier = ValueNotifier<bool>(true);
  final _obscureConfirmPasswordNotifier = ValueNotifier<bool>(true);

  final _bannerErrorNotifier = ValueNotifier<String?>(null);

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();

    _obscurePasswordNotifier.dispose();
    _obscureConfirmPasswordNotifier.dispose();
    _bannerErrorNotifier.dispose();
    super.dispose();
  }

  Future<void> _handleSubmit() async {
    _bannerErrorNotifier.value = null;
    if (!_formKey.currentState!.validate()) return;
    final user = await context.read<AuthProvider>().setupInitialOwner(
      _emailController.text,
      _passwordController.text,
    );

    if (user != null && mounted) {
      Navigator.of(context).pushReplacementNamed(AppConstants.kRouteOnboarding);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Form(
        key: _formKey,
        child: ResponsiveBuilder(
          mobile: _buildMobileView(),
          tablet: _buildWideView(),
          desktop: _buildWideView(),
        ),
      ),
    );
  }

  Widget _buildWideView() {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.gutterLg,
          vertical: AppSpacing.pageMargin,
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // 2. Centered Setup Card
              Container(
                padding: const EdgeInsets.all(AppSpacing.section),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                  border: Border.all(color: AppColors.outlineVariant),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [..._buildContent()],
                ),
              ),
              const SizedBox(height: AppSpacing.gutterXl),

              // 3. Footer Caption
              Text(
                'Sistem manajemen SDM & kompensasi terpadu untuk bisnis Anda.',
                textAlign: TextAlign.center,
                style: AppTypography.labelSm,
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _buildContent() {
    return [
      // Card Header
      Text('Selamat Datang di Sixbox HRIS', style: AppTypography.headlineLg),
      const SizedBox(height: AppSpacing.gutterSm),
      Text(
        'Inisialisasi akun Pemilik Usaha untuk memulai toko.',
        style: AppTypography.bodyMd.copyWith(color: AppColors.onSurfaceVariant),
      ),
      const SizedBox(height: AppSpacing.gutterXl),

      // API Error Banner
      ValueListenableBuilder<String?>(
        valueListenable: _bannerErrorNotifier,
        builder: (context, bannerError, _) {
          if (bannerError == null) {
            return const SizedBox.shrink();
          }
          return Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.gutterLg),
            child: Container(
              padding: const EdgeInsets.all(AppSpacing.gutterMd),
              decoration: BoxDecoration(
                color: AppColors.error,
                borderRadius: BorderRadius.circular(AppSpacing.radiusDefault),
                border: Border.all(
                  color: AppColors.error.withValues(alpha: 0.3),
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.error_outline,
                    color: AppColors.error,
                    size: 18,
                  ),
                  const SizedBox(width: AppSpacing.gutterSm),
                  Expanded(
                    child: Text(
                      bannerError,
                      style: AppTypography.bodyMd.copyWith(
                        color: AppColors.onError,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),

      // Input: Email Utama Owner
      AppTextField(
        label: 'Email Utama Owner',
        controller: _emailController,
        hintText: 'owner@enamkotak.co.id',
        keyboardType: TextInputType.emailAddress,
        validator: (val) => Validators.regularValidator('Email owner', val),
      ),
      const SizedBox(height: AppSpacing.gutterLg),

      // Input: Kata Sandi
      ValueListenableBuilder<bool>(
        valueListenable: _obscurePasswordNotifier,
        builder: (context, obscure, child) {
          return AppTextField(
            label: 'Kata Sandi',
            controller: _passwordController,
            hintText: 'Minimal 8 karakter',
            obscureText: obscure,
            isPassword: true,
            validator: (val) => Validators.regularValidator('Kata sandi', val),
          );
        },
      ),
      const SizedBox(height: AppSpacing.gutterLg),

      // Input: Ulangi Kata Sandi
      ValueListenableBuilder<bool>(
        valueListenable: _obscureConfirmPasswordNotifier,
        builder: (context, obscure, child) {
          return AppTextField(
            label: 'Ulangi Kata Sandi',
            controller: _confirmPasswordController,
            hintText: 'Ketik ulang kata sandi',
            obscureText: obscure,
            isPassword: true,
            validator: (val) =>
                Validators.regularValidator('Konfirmasi kata sandi', val),
            onSubmitted: (value) => _handleSubmit(),
          );
        },
      ),
      const SizedBox(height: AppSpacing.gutterLg + AppSpacing.gutterSm),

      // Primary CTA Button
      Selector<AuthProvider, bool>(
        selector: (_, p) => p.isLoadingLogin,
        builder: (context, isLoading, _) {
          return SizedBox(
            height: 44,
            child: ElevatedButton(
              onPressed: isLoading ? null : _handleSubmit,
              style: ButtonStyle(
                backgroundColor: WidgetStateProperty.resolveWith((states) {
                  if (states.contains(WidgetState.disabled)) {
                    return AppColors.primary.withValues(alpha: 0.7);
                  }
                  if (states.contains(WidgetState.hovered)) {
                    return AppColors.primaryLight;
                  }
                  return AppColors.primary;
                }),
                foregroundColor: WidgetStateProperty.all(AppColors.onPrimary),
                elevation: WidgetStateProperty.all(0),
                padding: WidgetStateProperty.all(
                  const EdgeInsets.symmetric(
                    horizontal: AppSpacing.gutterXl,
                    vertical: AppSpacing.gutterMd,
                  ),
                ),
                shape: WidgetStateProperty.all(
                  RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(
                      AppSpacing.radiusDefault,
                    ),
                  ),
                ),
              ),
              child: Text(
                isLoading ? 'Menyiapkan akun Anda' : 'Buat akun',
                style: AppTypography.labelLg.copyWith(
                  color: AppColors.onPrimary,
                ),
              ),
            ),
          );
        },
      ),
    ];
  }

  Widget _buildMobileView() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: AppSpacing.gutterLg),
            const SizedBox(height: AppSpacing.gutterLg),
            const SizedBox(height: AppSpacing.gutterLg),
            const SizedBox(height: AppSpacing.gutterLg),
            const SizedBox(height: AppSpacing.gutterLg),
            ..._buildContent(),
          ],
        ),
      ),
    );
  }
}
