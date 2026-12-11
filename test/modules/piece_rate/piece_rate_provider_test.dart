import 'package:flutter_hris_app/core/config/enum.dart';
import 'package:flutter_hris_app/modules/piece_rate/data/model/piece_rate_entry_model.dart';
import 'package:flutter_hris_app/modules/piece_rate/data/model/piece_rate_item_model.dart';
import 'package:flutter_hris_app/modules/piece_rate/domain/entity/piece_rate_enums.dart';
import 'package:flutter_hris_app/modules/piece_rate/domain/entity/piece_rate_item.dart';
import 'package:flutter_hris_app/modules/piece_rate/presentation/provider/piece_rate_provider.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/test_helpers.dart';

void main() {
  setUpAll(setupTestEnvironment);

  PieceRateProvider makeProvider() =>
      PieceRateProvider(repository: FakePieceRateRepository());

  group('PieceRateItemModel', () {
    test('fromJson mem-parse rate/is_active numerik dan boolean', () {
      final active = PieceRateItemModel.fromJson({
        'id': 'i1',
        'code': 'TAS-01',
        'name': 'Tas Ransel',
        'description': 'Kulit',
        'rate': 45000,
        'unit': 'pcs',
        'is_active': 1,
      });
      final inactive = PieceRateItemModel.fromJson({
        'id': 'i2',
        'code': 'DMPT-01',
        'name': 'Dompet',
        'rate': '15000.5',
        'is_active': false,
      });

      expect(active.isActive, isTrue);
      expect(active.rate, 45000);
      expect(inactive.isActive, isFalse);
      expect(inactive.rate, 15000.5);
      expect(inactive.unit, 'pcs');
    });
  });

  group('PieceRateEntryModel', () {
    test('fromJson mem-parse snapshot karyawan, kompensasi, dan total', () {
      final model = PieceRateEntryModel.fromJson({
        'id': 'e1',
        'employee_id': 'emp-1',
        'employee_name': 'Budi Santoso',
        'employee_nik': 'SBX-0014',
        'employee_compensation_type': 'hybrid',
        'item_id': 'item-1',
        'item_name': 'Tas Ransel Kulit',
        'item_code': 'TAS-RANSEL-01',
        'item_unit': 'pcs',
        'work_date': '2026-12-09',
        'quantity': 24,
        'rate': 45000,
        'total_amount': 1080000,
        'notes': 'Batch pagi',
      });

      expect(model.employeeName, 'Budi Santoso');
      expect(model.employeeCompensationType, CompensationType.hybrid);
      expect(model.workDate, DateTime(2026, 12, 9));
      expect(model.quantityLabel, '24');
      expect(model.totalAmount, 1080000);
    });
  });

  group('PieceRateProvider', () {
    test('getEntries memuat data dan meta agregasi', () async {
      final provider = makeProvider();

      await provider.getEntries(page: 1);

      expect(provider.entries, hasLength(2));
      expect(provider.entriesTotalQuantity, 60);
      expect(provider.entriesTotalAmount, 2160000);
      expect(provider.entriesError, isNull);
    });

    test('getEntries memfilter karyawan dan rentang tanggal', () async {
      final provider = makeProvider();
      final today = DateTime.now();

      await provider.getEntries(page: 1, employeeId: 'emp-2');

      expect(provider.entries, hasLength(1));
      expect(provider.entries.single.employeeName, 'Siti Aminah');

      await provider.getEntries(
        page: 1,
        clearEmployee: true,
        startDate: today,
        endDate: today,
      );

      expect(provider.entries, hasLength(1));
      expect(provider.entries.single.id, 'entry-1');
    });

    test('getItems memfilter status aktif/nonaktif', () async {
      final provider = makeProvider();

      await provider.getItems(
        page: 1,
        status: PieceRateItemStatusFilter.active,
      );
      expect(provider.items, hasLength(2));
      expect(provider.items.every((e) => e.isActive), isTrue);

      await provider.getItems(
        page: 1,
        status: PieceRateItemStatusFilter.inactive,
      );
      expect(provider.items, hasLength(1));
      expect(provider.items.single.name, 'Dompet Kulit Lipat');
    });

    test('createItem dan toggleItemActive memperbarui daftar', () async {
      final provider = makeProvider();
      await provider.getItems(page: 1);
      await provider.getItemOptions();

      final created = await provider.createItem(
        const PieceRateItem(
          id: '',
          code: 'TOPI-04',
          name: 'Topi Bordir',
          rate: 8000,
          unit: 'pcs',
        ),
      );
      expect(created, isTrue);
      expect(provider.items.first.code, 'TOPI-04');

      final dompet = provider.items.firstWhere(
        (e) => e.code == 'DMPT-KULIT-03',
      );
      final toggled = await provider.toggleItemActive(dompet);
      expect(toggled, isTrue);
      expect(
        provider.items.firstWhere((e) => e.code == 'DMPT-KULIT-03').isActive,
        isTrue,
      );
    });

    test(
      'deleteItem ditolak bila item sudah memiliki entri (409 guard)',
      () async {
        final provider = makeProvider();
        await provider.getItems(page: 1);

        final tas = provider.items.firstWhere((e) => e.code == 'TAS-RANSEL-01');
        final ok = await provider.deleteItem(tas.id);

        expect(ok, isFalse);
        expect(provider.itemsError, contains('Cannot delete item'));
      },
    );

    test('bulkCreateEntries menambah total dan entri baru', () async {
      final provider = makeProvider();
      await provider.getEntries(page: 1);
      final totalBefore = provider.entryTotal;
      final today = DateTime.now();

      final ok = await provider.bulkCreateEntries([
        BulkEntryDraft(
          employeeId: 'emp-1',
          itemId: 'item-tas-ransel',
          workDate: today,
          quantity: 10,
          rate: 45000,
        ),
        BulkEntryDraft(
          employeeId: 'emp-2',
          itemId: 'item-tote-bag',
          workDate: today,
          quantity: 5,
        ),
      ]);

      expect(ok, isTrue);
      expect(provider.entryTotal, totalBefore + 2);

      await provider.refreshEntries();
      expect(provider.entriesTotalQuantity, 60 + 15);
    });

    test('refreshKpi menghitung total bulan berjalan', () async {
      final provider = makeProvider();

      await provider.refreshKpi();

      expect(provider.activeItemTotal, 2);
      expect(provider.kpiTotalQuantity, 60);
      expect(provider.kpiTotalAmount, 2160000);
    });
  });
}
