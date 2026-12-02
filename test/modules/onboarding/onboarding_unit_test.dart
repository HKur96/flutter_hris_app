import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_hris_app/core/config/enum.dart';
import 'package:flutter_hris_app/core/shared/app_secure_storage.dart';
import 'package:flutter_hris_app/modules/auth/domain/entity/user.dart';
import 'package:flutter_hris_app/modules/auth/presentation/provider/auth_provider.dart';
import 'package:flutter_hris_app/modules/onboarding/presentation/screen/onboarding_screen.dart';
import '../../helpers/test_helpers.dart';

void main() {
  setUpAll(() {
    setupTestEnvironment();
  });

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
  });

  group('Onboarding Setup Helper Unit Tests', () {
    test('formatTime24h memformat jam dan menit dengan padding nol 24-jam', () {
      expect(
        OnboardingWizardPageView.formatTime24h(
          const TimeOfDay(hour: 0, minute: 0),
        ),
        '00:00',
      );
      expect(
        OnboardingWizardPageView.formatTime24h(
          const TimeOfDay(hour: 9, minute: 5),
        ),
        '09:05',
      );
      expect(
        OnboardingWizardPageView.formatTime24h(
          const TimeOfDay(hour: 17, minute: 30),
        ),
        '17:30',
      );
      expect(
        OnboardingWizardPageView.formatTime24h(
          const TimeOfDay(hour: 23, minute: 59),
        ),
        '23:59',
      );
    });

    test('resolveIndustryName mengembalikan title baku untuk industri non-lainnya',
        () {
      expect(
        OnboardingWizardPageView.resolveIndustryName(
          IndustryType.manufacturing,
          'Teks Diabaikan',
        ),
        IndustryType.manufacturing.title,
      );
      expect(
        OnboardingWizardPageView.resolveIndustryName(
          IndustryType.retail,
          '',
        ),
        IndustryType.retail.title,
      );
      expect(
        OnboardingWizardPageView.resolveIndustryName(
          IndustryType.fnb,
          '   ',
        ),
        IndustryType.fnb.title,
      );
    });

    test(
        'resolveIndustryName mengembalikan teks kustom (trimmed) saat IndustryType.lainnya terisi',
        () {
      expect(
        OnboardingWizardPageView.resolveIndustryName(
          IndustryType.lainnya,
          '  Percetakan & Sablon  ',
        ),
        'Percetakan & Sablon',
      );
      expect(
        OnboardingWizardPageView.resolveIndustryName(
          IndustryType.lainnya,
          '   ',
        ),
        'Lainnya',
      );
    });
  });

  group('AuthProvider.initStoreSetup Unit Tests', () {
    test('berhasil mengirim payload ke repository dan mengembalikan User',
        () async {
      final fakeRepo = FakeAuthRepository();
      final authProvider = AuthProvider(repository: fakeRepo);

      final loadingStates = <bool>[];
      authProvider.addListener(() {
        loadingStates.add(authProvider.isLoading);
      });

      final user = await authProvider.initStoreSetup(
        storeName: 'CV Enam Kotak',
        defaultStartTime: '08:30',
        defaultEndTime: '17:30',
        breakTimeMinutes: 60,
        isShift: true,
        industry: 'Percetakan',
      );

      expect(user, isNotNull);
      expect(user?.storeName, 'CV Enam Kotak');
      expect(user?.isShift, isTrue);
      expect(authProvider.errorMessage, isNull);
      expect(authProvider.isLoading, isFalse);
      expect(loadingStates, containsAllInOrder([true, false]));
      expect(fakeRepo.initStoreSetupCallCount, 1);
      expect(fakeRepo.lastInitStoreSetupPayload, {
        'storeName': 'CV Enam Kotak',
        'isShift': true,
        'industry': 'Percetakan',
        'defaultStartTime': '08:30',
        'defaultEndTime': '17:30',
        'breakTimeMinutes': 60,
      });
    });

    test('gagal saat repository mengembalikan Left dan mengisi errorMessage',
        () async {
      final fakeRepo = FakeAuthRepository()
        ..shouldFail = true
        ..failMessage = 'Koneksi ke server gagal';
      final authProvider = AuthProvider(repository: fakeRepo);

      final user = await authProvider.initStoreSetup(
        storeName: 'CV Enam Kotak',
        defaultStartTime: '09:00',
        defaultEndTime: '17:00',
        breakTimeMinutes: 60,
        isShift: false,
        industry: IndustryType.retail.title,
      );

      expect(user, isNull);
      expect(authProvider.errorMessage, 'Koneksi ke server gagal');
      expect(authProvider.isLoading, isFalse);
    });

    test('mengembalikan null dan mereset isLoading saat terjadi exception',
        () async {
      final fakeRepo = FakeAuthRepository()..throwOnInitStoreSetup = true;
      final authProvider = AuthProvider(repository: fakeRepo);

      final user = await authProvider.initStoreSetup(
        storeName: 'CV Enam Kotak',
        defaultStartTime: '09:00',
        defaultEndTime: '17:00',
        breakTimeMinutes: 60,
        isShift: false,
        industry: IndustryType.fnb.title,
      );

      expect(user, isNull);
      expect(authProvider.errorMessage, contains('Unexpected repository error'));
      expect(authProvider.isLoading, isFalse);
    });

    test(
        'mengembalikan null dan tidak menimpa user saat repository gagal meski user sebelumnya sudah login',
        () async {
      final fakeRepo = FakeAuthRepository()
        ..shouldFail = true
        ..failMessage = 'Validasi gagal';
      final authProvider = AuthProvider(repository: fakeRepo);
      authProvider.setUser(
        User(
          id: 'owner-1',
          name: 'Owner',
          employeeId: 'emp-owner',
          email: 'owner@sixbox.id',
          role: Role.owner,
          isActive: true,
          storeName: 'Toko Lama',
          isShift: false,
          createdAt: DateTime(2026, 1, 1),
          updatedAt: DateTime(2026, 1, 1),
        ),
      );

      final result = await authProvider.initStoreSetup(
        storeName: 'Toko Baru Gagal',
        defaultStartTime: '09:00',
        defaultEndTime: '17:00',
        breakTimeMinutes: 60,
        isShift: true,
        industry: IndustryType.retail.title,
      );

      expect(result, isNull);
      expect(authProvider.errorMessage, 'Validasi gagal');
      expect(authProvider.user?.storeName, 'Toko Lama');
      expect(authProvider.user?.isShift, isFalse);
      expect(authProvider.isLoading, isFalse);
    });

    test(
        'memperbarui storeName dan isShift pada AuthProvider.user dan AppSecureStorage saat sukses',
        () async {
      final fakeRepo = FakeAuthRepository();
      final authProvider = AuthProvider(repository: fakeRepo);
      authProvider.setUser(
        User(
          id: 'owner-1',
          name: 'Owner',
          employeeId: 'emp-owner',
          email: 'owner@sixbox.id',
          role: Role.owner,
          isActive: true,
          storeName: 'Toko Lama',
          isShift: false,
          createdAt: DateTime(2026, 1, 1),
          updatedAt: DateTime(2026, 1, 1),
        ),
      );

      final result = await authProvider.initStoreSetup(
        storeName: 'Sixbox Roastery Baru',
        defaultStartTime: '08:00',
        defaultEndTime: '16:00',
        breakTimeMinutes: 30,
        isShift: true,
        industry: IndustryType.fnb.title,
      );

      expect(result, isNotNull);
      expect(authProvider.user?.storeName, 'Sixbox Roastery Baru');
      expect(authProvider.user?.isShift, isTrue);

      final savedUser = await AppSecureStorage().readUser();
      expect(savedUser?.storeName, 'Sixbox Roastery Baru');
      expect(savedUser?.isShift, isTrue);
    });
  });
}
