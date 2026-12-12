import 'package:flutter/material.dart';
import 'package:flutter_hris_app/modules/employee/presentation/provider/employee_provider.dart';
import 'package:flutter_hris_app/modules/shift/data/model/shift_assignment_model.dart';
import 'package:flutter_hris_app/modules/shift/data/model/shift_model.dart';
import 'package:flutter_hris_app/modules/shift/data/repository/shift_repository_impl.dart';
import 'package:flutter_hris_app/modules/shift/domain/entity/shift.dart';
import 'package:flutter_hris_app/modules/shift/domain/entity/shift_assignment.dart';
import 'package:flutter_hris_app/modules/shift/presentation/provider/shift_provider.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/test_helpers.dart';

void main() {
  group('ShiftModel, ShiftAssignmentModel & Repository Query Tests', () {
    test(
      'ShiftModel.fromJson mem-parsing HH:mm, HH:mm:ss, dan ISO tanpa locale',
      () {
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
      },
    );

    test('ShiftModel.parseTimeOfDay menolak format tidak valid', () {
      expect(() => ShiftModel.parseTimeOfDay('25:99'), throwsFormatException);
      expect(() => ShiftModel.parseTimeOfDay('invalid'), throwsFormatException);
    });

    test('ShiftAssignmentModel.fromJson mendukung work_date fallback dan null guard', () {
      final model = ShiftAssignmentModel.fromJson({
        'id': 'ros-99',
        'work_date': '2026-12-04',
        'shift_id': 'shift-malam',
        'shift_name': 'Shift Malam',
        'start_time': '22:00',
        'end_time': '06:00',
        'is_overnight': 1,
        'employee_id': 'emp-1',
        'employee_name': 'Budi Santoso',
        'nik': 'SBX-0014',
      });

      expect(model.id, 'ros-99');
      expect(model.employeeNik, 'SBX-0014');
      expect(model.date, DateTime(2026, 12, 4));
      expect(model.startTime, '22:00');
      expect(model.endTime, '06:00');
      expect(model.compactHours, '22:00–06:00');
      expect(model.isOvernight, isTrue);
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

    test('buildBulkShiftPayload memformat work_date menjadi yyyy-MM-dd dan query assignments mengabaikan kosong', () {
      final payload = ShiftRepositoryImpl.buildBulkShiftPayload([
        ShiftAssignment(
          id: 'ros-1',
          date: DateTime(2026, 12, 5),
          employeeNik: 'SBX-0014',
          shiftId: 'shift-pagi',
          shiftName: 'Shift Pagi',
          startTime: '08:00',
          endTime: '16:00',
          isOvernight: false,
          employeeId: 'emp-1',
          employeeName: 'Budi Santoso',
        ),
      ]);

      expect(payload['assignments'], [
        {
          'employee_id': 'emp-1',
          'shift_id': 'shift-pagi',
          'work_date': '2026-12-05',
        },
      ]);

      final query = ShiftRepositoryImpl.buildGetShiftAssignmentsQuery(
        keyword: null,
        employeeId: '',
        shiftId: 'shift-pagi',
        startDate: DateTime(2026, 12, 1),
        endDate: DateTime(2026, 12, 7),
        limit: 10,
        offset: 0,
      );
      expect(query.containsKey('employee_id'), isFalse);
      expect(query['shift_id'], 'shift-pagi');
      expect(query['start_date'], '2026-12-01');
      expect(query['end_date'], '2026-12-07');
      expect(query['limit'], 10);
      expect(query['offset'], 0);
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
      expect(provider.totalShiftPages, 2);
      expect(provider.shifts.length, 2);
      expect(provider.hasShiftPreviousPage, isFalse);
      expect(provider.hasShiftNextPage, isTrue);

      final callsBeforePrev = repo.getShiftsCallCount;
      await provider.previousPage(provider.shiftCurrentPage - 1);
      expect(repo.getShiftsCallCount, callsBeforePrev);

      await provider.nextPage(provider.shiftCurrentPage + 1);
      expect(provider.shiftCurrentPage, 2);
      expect(provider.shifts.length, 1);
      expect(provider.hasShiftPreviousPage, isTrue);
      expect(provider.hasShiftNextPage, isFalse);

      final callsBeforeNext = repo.getShiftsCallCount;
      await provider.nextPage(provider.shiftCurrentPage + 1);
      expect(repo.getShiftsCallCount, callsBeforeNext);
    });

    test('getShiftOptions memuat semua shift aktif tanpa mengganggu filter Master Shift', () async {
      await provider.getShifts(keyword: 'Malam', page: 1);
      expect(provider.shifts.map((s) => s.name), ['Shift Malam']);

      await provider.getShiftOptions();
      expect(provider.hasLoadedShiftOptions, isTrue);
      expect(provider.activeShiftOptions.map((s) => s.name), [
        'Shift Pagi',
        'Shift Malam',
      ]);
      // Tab Master Shift tetap terfilter 'Malam'
      expect(provider.shifts.map((s) => s.name), ['Shift Malam']);
    });

    test('addShift & editShift aman tanpa context, mengembalikan bool, mereset error, dan notify 1x', () async {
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

      final target = provider.shifts.first;
      final ok = await provider.editShift(
        target.copyWith(name: 'Shift Sore Revisi', isActive: false),
      );
      expect(ok, isTrue);
      expect(provider.shifts.first.name, 'Shift Sore Revisi');
      expect(notifyCount, 2);

      repo.throwOnMutate = true;
      final failed = await provider.editShift(target);
      expect(failed, isFalse);
      expect(provider.shiftsError, contains('Unexpected update error'));
      expect(notifyCount, 3);
    });

    test('getShiftAssignments menghitung offset dengan benar dan mempertahankan filter saat pagination', () async {
      final manyRepo = FakeShiftRepository(
        initialAssignments: [
          for (var i = 1; i <= 5; i++)
            ShiftAssignment(
              id: 'ros-$i',
              date: DateTime(2026, 12, i),
              employeeNik: 'SBX-0014',
              shiftId: 'shift-pagi',
              shiftName: 'Shift Pagi',
              startTime: '08:00',
              endTime: '16:00',
              isOvernight: false,
              employeeId: 'emp-1',
              employeeName: 'Budi Santoso',
            ),
        ],
      );
      final p = ShiftProvider(repository: manyRepo);

      await p.getShiftAssignments(
        employeeId: 'emp-1',
        shiftId: 'shift-pagi',
        startDate: DateTime(2026, 12, 1),
        endDate: DateTime(2026, 12, 7),
        page: 1,
        limit: 2,
      );

      expect(manyRepo.lastAssignmentOffset, 1);
      expect(manyRepo.lastAssignmentLimit, 2);
      expect(manyRepo.lastAssignmentEmployeeId, 'emp-1');
      expect(manyRepo.lastAssignmentShiftId, 'shift-pagi');
      expect(p.shiftAssignments.length, 2);
      expect(p.shiftAssignmentTotal, 5);
      expect(p.totalShiftAssignmentPages, 3);
      expect(p.hasShiftAssignmentNextPage, isTrue);

      await p.nextShiftAssignmentPage(p.shiftAssignmentCurrentPage + 1);
      expect(p.shiftAssignmentCurrentPage, 2);
      expect(manyRepo.lastAssignmentOffset, 2);
      expect(manyRepo.lastAssignmentLimit, 2);
      expect(manyRepo.lastAssignmentEmployeeId, 'emp-1');
      expect(manyRepo.lastAssignmentShiftId, 'shift-pagi');
      expect(p.shiftAssignments.map((e) => e.id), ['ros-3', 'ros-4']);

      await p.loadMoreShiftAssignments();
      expect(p.shiftAssignmentCurrentPage, 3);
      expect(manyRepo.lastAssignmentOffset, 3);
      expect(p.shiftAssignments.length, 3);
    });

    test('bulkShifts dan deleteShiftById memperbarui list assignment & total dari repository', () async {
      await provider.getShiftAssignments(page: 1);
      expect(provider.shiftAssignments.length, 2);
      expect(provider.shiftAssignmentTotal, 2);

      final added = await provider.bulkShifts([
        ShiftAssignment(
          id: 'ros-client-tmp',
          date: DateTime(2026, 12, 5),
          employeeNik: 'SBX-0021',
          shiftId: 'shift-pagi',
          shiftName: 'Shift Pagi',
          startTime: '08:00',
          endTime: '16:00',
          isOvernight: false,
          employeeId: 'emp-3',
          employeeName: 'Dewi Kartika',
        ),
      ]);

      expect(added, isTrue);
      expect(provider.shiftAssignmentTotal, 3);
      expect(provider.shiftAssignments.length, 3);
      // ID sudah disinkronkan dari server (FakeShiftRepository -> 'ros-srv-3')
      expect(provider.shiftAssignments.last.id, 'ros-srv-3');

      final removed = await provider.deleteShiftById(
        provider.shiftAssignments.last,
      );
      expect(removed, isTrue);
      expect(provider.shiftAssignmentTotal, 2);
      expect(provider.shiftAssignments.length, 2);
    });
  });

  group('EmployeeProvider.getActiveEmployeeOptions Tests', () {
    test('memuat karyawan aktif ke activeEmployeeOptions tanpa merusak pagination halaman karyawan', () async {
      final empRepo = FakeEmployeeRepository();
      final empProvider = EmployeeProvider(repository: empRepo);

      await empProvider.getEmployees(keyword: 'Dewi', page: 1, limit: 1);
      expect(empProvider.employees.length, 1);
      expect(empProvider.employees.first.name, 'Dewi Kartika');

      await empProvider.getActiveEmployeeOptions();
      expect(empProvider.hasLoadedEmployeeOptions, isTrue);
      expect(empProvider.activeEmployeeOptions.length, 3);
      expect(
        empProvider.activeEmployeeOptions.every((e) => e.isActive),
        isTrue,
      );
      // List utama di EmployeeManagement tetap tidak berubah
      expect(empProvider.employees.length, 1);
    });
  });
}
