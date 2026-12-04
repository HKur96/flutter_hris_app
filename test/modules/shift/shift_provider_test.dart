import 'package:flutter/material.dart';
import 'package:flutter_hris_app/modules/shift/data/model/shift_model.dart';
import 'package:flutter_hris_app/modules/shift/data/repository/shift_repository_impl.dart';
import 'package:flutter_hris_app/modules/shift/domain/entity/shift.dart';
import 'package:flutter_hris_app/modules/shift/presentation/provider/shift_provider.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/test_helpers.dart';

void main() {
  group('ShiftModel & ShiftRepositoryImpl Query Tests', () {
    test('ShiftModel.fromJson mem-parsing HH:mm, HH:mm:ss, dan ISO tanpa locale', () {
      final model = ShiftModel.fromJson({
        'id': 'sh-1',
        'name': 'Shift Pagi',
        'start_time': '08:00:00',
        'end_time': '2026-12-03T16:30:00Z',
        'break_minutes': 60,
        'late_tolerance_minutes': 15,
        'is_active': true,
      });

      expect(model.id, 'sh-1');
      expect(model.name, 'Shift Pagi');
      expect(model.startTime, const TimeOfDay(hour: 8, minute: 0));
      expect(model.endTime, const TimeOfDay(hour: 16, minute: 30));
      expect(model.breakMinutes, 60);
      expect(model.lateToleranceMinutes, 15);
      expect(model.isActive, isTrue);
    });

    test('ShiftModel.parseTimeOfDay menolak format tidak valid', () {
      expect(() => ShiftModel.parseTimeOfDay('25:99'), throwsFormatException);
      expect(() => ShiftModel.parseTimeOfDay('invalid'), throwsFormatException);
    });

    test('buildGetShiftsQuery memetakan filter status dengan benar', () {
      final allEmpty = ShiftRepositoryImpl.buildGetShiftsQuery(
        keyword: '  pagi ',
        status: '',
        limit: 10,
        offset: 0,
      );
      expect(allEmpty.containsKey('is_active'), isFalse);
      expect(allEmpty['search'], 'pagi');

      final allEnum = ShiftRepositoryImpl.buildGetShiftsQuery(
        keyword: '',
        status: 'all',
        limit: 10,
        offset: 0,
      );
      expect(allEnum.containsKey('is_active'), isFalse);

      final activeEnum = ShiftRepositoryImpl.buildGetShiftsQuery(
        keyword: '',
        status: 'active',
        limit: 10,
        offset: 0,
      );
      expect(activeEnum['is_active'], isTrue);

      final aktifLabel = ShiftRepositoryImpl.buildGetShiftsQuery(
        keyword: '',
        status: 'AKTIF',
        limit: 10,
        offset: 0,
      );
      expect(aktifLabel['is_active'], isTrue);

      final inactiveEnum = ShiftRepositoryImpl.buildGetShiftsQuery(
        keyword: '',
        status: 'inactive',
        limit: 10,
        offset: 0,
      );
      expect(inactiveEnum['is_active'], isFalse);
    });
  });

  group('ShiftProvider Unit Tests', () {
    late FakeShiftRepository repo;
    late ShiftProvider provider;

    setUp(() {
      repo = FakeShiftRepository();
      provider = ShiftProvider(repository: repo);
    });

    test('getShifts mendukung limit <= 10 dan navigasi pagination', () async {
      await provider.getShifts(page: 1, limit: 2);

      expect(provider.hasLoadedShifts, isTrue);
      expect(provider.shiftLimit, 2);
      expect(provider.shiftCurrentPage, 1);
      expect(provider.shiftTotal, 3);
      expect(provider.totalPages, 2);
      expect(provider.shifts.length, 2);
      expect(provider.hasPreviousPage, isFalse);
      expect(provider.hasNextPage, isTrue);

      // previousPage pada halaman 1 tidak memanggil repository lagi
      final callsBeforePrev = repo.getShiftsCallCount;
      await provider.previousPage();
      expect(repo.getShiftsCallCount, callsBeforePrev);

      await provider.nextPage();
      expect(provider.shiftCurrentPage, 2);
      expect(provider.shifts.length, 1);
      expect(provider.hasPreviousPage, isTrue);
      expect(provider.hasNextPage, isFalse);

      // nextPage pada halaman terakhir tidak memanggil repository lagi
      final callsBeforeNext = repo.getShiftsCallCount;
      await provider.nextPage();
      expect(repo.getShiftsCallCount, callsBeforeNext);
    });

    test('loadMoreShifts menambah data secara append tanpa duplikasi', () async {
      await provider.getShifts(page: 1, limit: 2);
      expect(provider.shifts.length, 2);
      expect(provider.hasMoreShifts, isTrue);

      await provider.loadMoreShifts();
      expect(provider.shiftCurrentPage, 2);
      expect(provider.shifts.length, 3);
      expect(provider.hasMoreShifts, isFalse);
    });

    test('addShift mengembalikan bool, membuat referensi list baru, mereset error, dan notify 1x', () async {
      repo.shouldFail = true;
      await provider.getShifts(page: 1);
      expect(provider.shiftsError, isNotNull);

      repo.shouldFail = false;
      final beforeList = provider.shifts;
      var notifyCount = 0;
      provider.addListener(() => notifyCount++);

      final created = await provider.addShift(
        const Shift(
          id: 'temp',
          name: 'Shift Sore',
          startTime: TimeOfDay(hour: 14, minute: 0),
          endTime: TimeOfDay(hour: 22, minute: 0),
          breakMinutes: 45,
          lateToleranceMinutes: 10,
        ),
      );

      expect(created, isTrue);
      expect(provider.shiftsError, isNull);
      expect(identical(beforeList, provider.shifts), isFalse);
      expect(provider.shifts.any((s) => s.name == 'Shift Sore'), isTrue);
      expect(provider.shiftTotal, 1);
      expect(notifyCount, 1);
    });

    test('editShift memperbarui item dengan referensi list baru dan menangani kegagalan', () async {
      await provider.getShifts(page: 1);
      final target = provider.shifts.first;
      final beforeList = provider.shifts;
      var notifyCount = 0;
      provider.addListener(() => notifyCount++);

      final ok = await provider.editShift(
        target.copyWith(name: 'Shift Pagi Revisi', isActive: false),
      );

      expect(ok, isTrue);
      expect(identical(beforeList, provider.shifts), isFalse);
      expect(provider.shifts.first.name, 'Shift Pagi Revisi');
      expect(provider.shifts.first.isActive, isFalse);
      expect(notifyCount, 1);

      repo.throwOnMutate = true;
      final failed = await provider.editShift(target);
      expect(failed, isFalse);
      expect(provider.shiftsError, contains('Unexpected update error'));
      expect(notifyCount, 2);
    });
  });
}
