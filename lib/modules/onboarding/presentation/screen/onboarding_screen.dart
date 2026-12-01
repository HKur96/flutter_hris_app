// ignore_for_file: unused_element_parameter

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_hris_app/core/config/app_constants.dart';
import 'package:flutter_hris_app/core/config/enum.dart';
import 'package:flutter_hris_app/core/config/extension.dart';
import 'package:flutter_hris_app/core/shared/app_secure_storage.dart';
import 'package:flutter_hris_app/core/theme/app_theme.dart';
import 'package:flutter_hris_app/modules/auth/presentation/provider/auth_provider.dart';
import 'package:flutter_hris_app/modules/onboarding/presentation/widget/first_step_widget.dart';
import 'package:flutter_hris_app/modules/onboarding/presentation/widget/fourth_step_widget.dart';
import 'package:flutter_hris_app/modules/onboarding/presentation/widget/second_step_widget.dart';
import 'package:flutter_hris_app/modules/onboarding/presentation/widget/third_step_widget.dart';
import 'package:flutter_hris_app/modules/onboarding/presentation/widget/wizard_step_footer.dart';
import 'package:provider/provider.dart';

typedef OnboardingScreen = OnboardingWizardPageView;

class OnboardingWizardPageView extends StatefulWidget {
  final VoidCallback? onComplete;

  const OnboardingWizardPageView({super.key, this.onComplete});

  /// Memformat [TimeOfDay] ke format 24-jam baku `HH:mm` agar independen dari locale.
  static String formatTime24h(TimeOfDay time) {
    final h = time.hour.toString().padLeft(2, '0');
    final m = time.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  /// Mengembalikan nama industri kustom saat memilih [IndustryType.lainnya] dan terisi.
  static String resolveIndustryName(IndustryType industry, String customText) {
    final trimmed = customText.trim();
    if (industry == IndustryType.lainnya && trimmed.isNotEmpty) {
      return trimmed;
    }
    return industry.title;
  }

  @override
  State<OnboardingWizardPageView> createState() =>
      _OnboardingWizardPageViewState();
}

class _OnboardingWizardPageViewState extends State<OnboardingWizardPageView> {
  final GlobalKey<FormState> _formKey = GlobalKey();

  late final PageController _pageController;

  // Index halaman aktif (0..3)
  final _pageIndexNotifier = ValueNotifier<int>(0);

  // Step 1 State
  final _storeNameController = TextEditingController();
  final _industryNotifier = ValueNotifier<IndustryType>(
    IndustryType.manufacturing,
  );
  final _customController = TextEditingController();

  // Step 2 State
  final _isShiftNotifier = ValueNotifier<bool>(false);
  final _startTimeNotifier = ValueNotifier<TimeOfDay>(
    const TimeOfDay(hour: 9, minute: 0),
  );
  final _endTimeNotifier = ValueNotifier<TimeOfDay>(
    const TimeOfDay(hour: 17, minute: 0),
  );
  final _breakTimeDuration = ValueNotifier<int>(60);

  // Step 3 State
  final _compTypeNotifier = ValueNotifier<CompensationType>(
    CompensationType.performance,
  );

  // Menyimpan pengaturan & penyelesaian
  final _isCompletingNotifier = ValueNotifier<bool>(false);
  final _completeErrorNotifier = ValueNotifier<String?>(null);

  static const List<String> _stepHeaderLabels = [
    'Langkah 1 dari 4: Profil Bisnis',
    'Langkah 2 dari 4: Jam Kerja & Fitur Shift',
    'Langkah 3 dari 4: Sistem Penggajian',
    'Langkah 4 dari 4: Pengaturan Selesai',
  ];

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: 0);
  }

  @override
  void dispose() {
    _pageController.dispose();
    _pageIndexNotifier.dispose();
    _storeNameController.dispose();
    _customController.dispose();
    _industryNotifier.dispose();
    _isShiftNotifier.dispose();
    _startTimeNotifier.dispose();
    _endTimeNotifier.dispose();
    _breakTimeDuration.dispose();
    _compTypeNotifier.dispose();
    _isCompletingNotifier.dispose();
    _completeErrorNotifier.dispose();
    super.dispose();
  }

  void _animateToPage(int index) {
    _pageIndexNotifier.value = index;
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
    );
  }

  void _handleStep1Next() {
    if (_formKey.currentState?.validate() != true) return;

    _animateToPage(1);
  }

  Future<void> _handleCompleteOnboarding() async {
    _completeErrorNotifier.value = null;
    final storeName = _storeNameController.text.trim();
    if (storeName.isEmpty) {
      _completeErrorNotifier.value = 'Nama usaha / toko wajib diisi.';
      return;
    }

    _isCompletingNotifier.value = true;
    try {
      final authProvider = context.read<AuthProvider>();
      final isShift = _isShiftNotifier.value;
      final industryName = OnboardingWizardPageView.resolveIndustryName(
        _industryNotifier.value,
        _customController.text,
      );

      // 1. Simpan inisialisasi profil usaha & pola kerja via API (POST /api/v1/auth/store)
      final success = await authProvider.initStoreSetup(
        storeName: storeName,
        isShift: isShift,
        industry: industryName,
        breakTimeMinutes: _breakTimeDuration.value,
        defaultStartTime: OnboardingWizardPageView.formatTime24h(
          _startTimeNotifier.value,
        ),
        defaultEndTime: OnboardingWizardPageView.formatTime24h(
          _endTimeNotifier.value,
        ),
      );

      if (!mounted) return;

      if (!success) {
        _completeErrorNotifier.value =
            authProvider.errorMessage ??
            'Gagal menyimpan pengaturan usaha. Silakan coba lagi.';
        return;
      }

      // 2. Tandai onboarding selesai di storage lokal
      await AppSecureStorage().writeOnboardingCompleted(true);

      if (!mounted) return;

      if (widget.onComplete != null) {
        widget.onComplete!.call();
      } else {
        Navigator.of(context)
            .pushReplacementNamed(AppConstants.kRouteAdminShell);
      }
    } catch (e) {
      if (!mounted) return;
      _completeErrorNotifier.value =
          'Terjadi kesalahan saat menyimpan pengaturan: $e';
    } finally {
      if (mounted) {
        _isCompletingNotifier.value = false;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surfaceContainerLow,
      body: Form(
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
    );
  }

  /// Header persisten + indikator progres 4 segmen
  Widget _buildPersistentHeader(int pageIndex) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Flexible(
              child: Text(
                _stepHeaderLabels[pageIndex],
                textAlign: TextAlign.end,
                style: AppTypography.labelSm,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.gutterLg),
        Row(
          children: List.generate(4, (index) {
            final isActive = index <= pageIndex;
            return Expanded(
              child: Padding(
                padding: EdgeInsets.only(
                  right: index < 3 ? AppSpacing.gutterSm : 0,
                ),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  height: 4,
                  decoration: BoxDecoration(
                    color: isActive
                        ? AppColors.primary
                        : AppColors.outlineVariant,
                    borderRadius: BorderRadius.circular(9999),
                  ),
                ),
              ),
            );
          }),
        ),
      ],
    );
  }

  Widget _buildContent() {
    // Auto-Sizing PageView untuk 4 Langkah
    return _ExpandablePageView(
      controller: _pageController,
      physics: const NeverScrollableScrollPhysics(),
      extraHeight: 0,
      // minHeight: 600,
      onPageChanged: (index) {
        _pageIndexNotifier.value = index;
      },
      children: [
        FirstStepWidget(
          storeNameController: _storeNameController,
          customController: _customController,
          industryNotifier: _industryNotifier,
          onNextStep: _handleStep1Next,
        ),
        SecondStepWidget(
          isShiftNotifier: _isShiftNotifier,
          startTimeNotifier: _startTimeNotifier,
          endTimeNotifier: _endTimeNotifier,
          breakTimeDuration: _breakTimeDuration,
          onPreviousStep: () => _animateToPage(0),
          onNextStep: () => _animateToPage(2),
        ),
        ThirdStepWidget(
          compTypeNotifier: _compTypeNotifier,
          onPreviousStep: () => _animateToPage(1),
          onNextStep: () => _animateToPage(3),
        ),
        FourthStepWidget(
          compTypeNotifier: _compTypeNotifier,
          isShiftNotifier: _isShiftNotifier,
          storeNameController: _storeNameController,
          industryNotifier: _industryNotifier,
          customController: _customController,
          onPreviousStep: () => _animateToPage(2),
          onComplete: _handleCompleteOnboarding,
          isCompletingNotifier: _isCompletingNotifier,
          errorNotifier: _completeErrorNotifier,
        ),
      ],
    );
  }

  Widget _buildMobileView() {
    return Padding(
      padding: AppSpacing.screenPadding,
      child: Column(
        children: [
          ..._buildHeader(),
          Expanded(child: _buildContent()),
          const SizedBox(height: AppSpacing.gutterMd),
          _buildFooter(),
        ],
      ),
    );
  }

  Widget _buildWideView() {
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: 720, maxHeight: context.dh * 0.8),
        child: Container(
          padding: EdgeInsets.all(
            context.isMobile ? AppSpacing.gutterXl : AppSpacing.cardPad,
          ),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
            border: Border.all(color: AppColors.outlineVariant),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withValues(alpha: 0.03),
                offset: const Offset(0, 4),
                blurRadius: 12,
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ..._buildHeader(),
              Expanded(child: _buildContent()),
              const SizedBox(height: AppSpacing.gutterMd),
              _buildFooter(),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _buildHeader() {
    return [
      ValueListenableBuilder<int>(
        valueListenable: _pageIndexNotifier,
        builder: (context, pageIndex, _) {
          return _buildPersistentHeader(pageIndex);
        },
      ),
      const SizedBox(height: AppSpacing.section),
    ];
  }

  Widget _buildFooter() {
    return ListenableBuilder(
      listenable: Listenable.merge([
        _pageIndexNotifier,
        _compTypeNotifier,
        _isCompletingNotifier,
      ]),
      builder: (context, _) {
        final pageIndex = _pageIndexNotifier.value;
        final isCompleting = _isCompletingNotifier.value;

        return switch (pageIndex) {
          0 => WizardStepFooter(
            primaryLabel: 'Lanjutkan ke Jam Kerja',
            onPrimaryPressed: _handleStep1Next,
          ),
          1 => WizardStepFooter(
            secondaryLabel: 'Kembali',
            onSecondaryPressed: () => _animateToPage(0),
            primaryLabel: 'Lanjutkan ke Sistem Upah',
            onPrimaryPressed: () => _animateToPage(2),
          ),
          2 => WizardStepFooter(
            secondaryLabel: 'Kembali',
            onSecondaryPressed: () => _animateToPage(1),
            primaryLabel: _compTypeNotifier.value == CompensationType.fixed
                ? 'Selesaikan & Masuk ke Dashboard'
                : 'Lanjut: Tambah Barang Pertama',
            onPrimaryPressed: () => _animateToPage(3),
          ),
          _ => WizardStepFooter(
            secondaryLabel: 'Kembali',
            onSecondaryPressed: isCompleting ? () {} : () => _animateToPage(2),
            primaryLabel: isCompleting
                ? 'Menyimpan Pengaturan...'
                : 'Lanjut ke Dashboard',
            isLoading: isCompleting,
            onPrimaryPressed: _handleCompleteOnboarding,
          ),
        };
      },
    );
  }
}

/// Helper Widget untuk membungkus PageView agar tinggi otomatis mengikuti child aktif
/// dengan batas maksimal 80% tinggi layar dan konten dapat di-scroll agar tidak overflow.
class _ExpandablePageView extends StatefulWidget {
  final List<Widget> children;
  final PageController controller;
  final ScrollPhysics? physics;
  final ValueChanged<int>? onPageChanged;
  final double extraHeight;
  final double minHeight;
  final double? maxHeight;

  const _ExpandablePageView({
    required this.children,
    required this.controller,
    this.physics,
    this.onPageChanged,
    this.extraHeight = 32.0,
    this.minHeight = 500.0,
    this.maxHeight,
  });

  @override
  State<_ExpandablePageView> createState() => _ExpandablePageViewState();
}

class _ExpandablePageViewState extends State<_ExpandablePageView> {
  late final ValueNotifier<List<double>> _heightsNotifier;
  late final ValueNotifier<int> _currentPageNotifier;

  @override
  void initState() {
    super.initState();
    _heightsNotifier = ValueNotifier<List<double>>(
      List.filled(widget.children.length, 0.0),
    );
    _currentPageNotifier = ValueNotifier<int>(widget.controller.initialPage);
  }

  @override
  void dispose() {
    _heightsNotifier.dispose();
    _currentPageNotifier.dispose();
    super.dispose();
  }

  void _updateHeight(int index, double height) {
    if (_heightsNotifier.value[index] != height) {
      final updated = List<double>.from(_heightsNotifier.value);
      updated[index] = height;
      _heightsNotifier.value = updated;
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenCap =
        widget.maxHeight ?? (MediaQuery.sizeOf(context).height * 0.8);

    return LayoutBuilder(
      builder: (context, constraints) {
        final maxAllowedHeight = constraints.hasBoundedHeight
            ? math.min(screenCap, constraints.maxHeight)
            : screenCap;
        final effectiveMinHeight = widget.minHeight.clamp(
          0.0,
          maxAllowedHeight,
        );

        return ValueListenableBuilder<List<double>>(
          valueListenable: _heightsNotifier,
          builder: (context, heights, _) {
            return ValueListenableBuilder<int>(
              valueListenable: _currentPageNotifier,
              builder: (context, currentPage, _) {
                final measuredHeight = heights[currentPage];
                final currentHeight = measuredHeight > 0
                    ? (measuredHeight + widget.extraHeight).clamp(
                        effectiveMinHeight,
                        maxAllowedHeight,
                      )
                    : effectiveMinHeight;

                return ConstrainedBox(
                  constraints: BoxConstraints(maxHeight: maxAllowedHeight),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    curve: Curves.easeOutCubic,
                    height: currentHeight,
                    child: PageView.builder(
                      controller: widget.controller,
                      physics: widget.physics,
                      itemCount: widget.children.length,
                      onPageChanged: (index) {
                        _currentPageNotifier.value = index;
                        widget.onPageChanged?.call(index);
                      },
                      itemBuilder: (context, index) {
                        return CustomScrollView(
                          primary: false,
                          slivers: [
                            SliverFillRemaining(
                              hasScrollBody: false,
                              child: _SizeReportingWidget(
                                onSizeChange: (size) =>
                                    _updateHeight(index, size.height),
                                child: widget.children[index],
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                );
              },
            );
          },
        );
      },
    );
  }
}

class _SizeReportingWidget extends StatefulWidget {
  final Widget child;
  final ValueChanged<Size> onSizeChange;

  const _SizeReportingWidget({required this.child, required this.onSizeChange});

  @override
  State<_SizeReportingWidget> createState() => _SizeReportingWidgetState();
}

class _SizeReportingWidgetState extends State<_SizeReportingWidget> {
  Size? _oldSize;

  void _reportSize() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final size = context.size;
      if (size != null && _oldSize != size) {
        _oldSize = size;
        widget.onSizeChange(size);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    _reportSize();
    return NotificationListener<SizeChangedLayoutNotification>(
      onNotification: (_) {
        _reportSize();
        return true;
      },
      child: SizeChangedLayoutNotifier(child: widget.child),
    );
  }
}
