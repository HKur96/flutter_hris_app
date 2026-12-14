import 'package:flutter/material.dart';
import 'package:flutter_hris_app/modules/piece_rate/presentation/widget/bulk_input_screen.dart';
import 'package:flutter_hris_app/modules/piece_rate/presentation/widget/piece_rate_entry_card.dart';
import 'package:flutter_hris_app/modules/piece_rate/presentation/screen/piece_rate_screen.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/test_helpers.dart';

void main() {
  setUpAll(setupTestEnvironment);

  Future<void> setViewport(WidgetTester tester, Size size) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  testWidgets(
    'Web merender KPI datar, DataTable Catatan Hasil, dan pindah ke Katalog Item',
    (tester) async {
      const desktopSize = Size(1280, 900);
      await setViewport(tester, desktopSize);

      await tester.pumpWidget(
        createTestApp(
          screenSize: desktopSize,
          child: const PieceRateScreen(canManage: true),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Produksi Borongan'), findsOneWidget);
      expect(find.text('Total Catatan Kerja'), findsOneWidget);
      expect(find.text('Total Output Produksi'), findsOneWidget);
      expect(find.text('Total Upah Borongan'), findsOneWidget);
      expect(find.text('60'), findsOneWidget);
      expect(find.text('Rp 2.160.000'), findsOneWidget);
      expect(find.byType(DataTable), findsOneWidget);
      expect(find.text('Budi Santoso'), findsWidgets);
      expect(find.text('Input Massal'), findsOneWidget);
      expect(find.text('Catat Hasil'), findsOneWidget);

      // Pindah ke tab Katalog Item Borongan.
      await tester.tap(find.text('Katalog Item Borongan'));
      await tester.pumpAndSettle();

      expect(find.text('Tambah Item'), findsOneWidget);
      expect(find.text('Tas Ransel Kulit'), findsWidgets);
      // Dompet Kulit Lipat is inactive, should NOT show with default "Aktif" filter
      expect(find.text('Dompet Kulit Lipat'), findsNothing);

      // Dialog tambah item terbuka dari tombol header.
      await tester.tap(find.text('Tambah Item'));
      await tester.pumpAndSettle();
      expect(find.text('Tambah Item Produksi'), findsOneWidget);
      expect(find.textContaining('Kode Barang'), findsOneWidget);

      await tester.tap(find.text('Batal'));
      await tester.pumpAndSettle();
      expect(find.text('Tambah Item Produksi'), findsNothing);
    },
  );

  testWidgets('Mobile merender kartu entri dan navigasi ke Input Hasil Kerja', (
    tester,
  ) async {
    const mobileSize = Size(390, 844);
    await setViewport(tester, mobileSize);

    await tester.pumpWidget(
      createTestApp(
        screenSize: mobileSize,
        child: const PieceRateScreen(canManage: true),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Produksi Borongan'), findsOneWidget);
    expect(find.byType(PieceRateEntryCard), findsWidgets);
    expect(find.text('Input Massal'), findsOneWidget);

    await tester.tap(find.text('Input Massal'));
    await tester.pumpAndSettle();

    expect(find.byType(BulkInputScreen), findsOneWidget);
    expect(find.text('Input Hasil Kerja'), findsOneWidget);
    expect(find.text('Nilai Default Baris Baru'), findsOneWidget);
    expect(find.text('Baris #1'), findsOneWidget);
    expect(find.text('Tambah Baris'), findsOneWidget);
  });

  testWidgets('Bulk web: dialog tabel baris terbuka dari Input Massal', (
    tester,
  ) async {
    const desktopSize = Size(1280, 900);
    await setViewport(tester, desktopSize);

    await tester.pumpWidget(
      createTestApp(
        screenSize: desktopSize,
        child: const PieceRateScreen(canManage: true),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Input Massal'));
    await tester.pumpAndSettle();

    expect(find.byType(Dialog), findsOneWidget);
    expect(find.text('Input Hasil Kerja'), findsOneWidget);
    expect(
      find.text('Catat hasil produksi beberapa karyawan sekaligus.'),
      findsOneWidget,
    );
    expect(find.text('Item Borongan'), findsWidgets);
    expect(find.text('Tambah Baris'), findsOneWidget);
    expect(find.text('1 / 100 baris'), findsOneWidget);

    await tester.tap(find.text('Batal'));
    await tester.pumpAndSettle();
    expect(find.byType(Dialog), findsNothing);
  });

  testWidgets('Bulk mobile: baris dinamis, subtotal dan total footer', (
    tester,
  ) async {
    const mobileSize = Size(390, 844);
    await setViewport(tester, mobileSize);

    await tester.pumpWidget(
      createTestApp(screenSize: mobileSize, child: const BulkInputScreen()),
    );
    await tester.pumpAndSettle();

    expect(find.text('Input Hasil Kerja'), findsOneWidget);
    expect(find.text('Baris #1'), findsOneWidget);
    expect(find.text('Total: 0 baris · 0 unit'), findsOneWidget);
    expect(find.text('Rp 0'), findsWidgets);

    // Pilih item kedua pada baris pertama lalu isi qty.
    final itemButton = find.text('TAS-RANSEL-01 · Tas Ransel Kulit');
    await tester.ensureVisible(itemButton);
    await tester.pumpAndSettle();
    await tester.tap(itemButton);
    await tester.pumpAndSettle();
    await tester.tap(find.text('TOTE-KANVAS-02 · Tote Bag Kanvas').last);
    await tester.pumpAndSettle();

    final qtyField = find.byType(TextFormField).first;
    await tester.ensureVisible(qtyField);
    await tester.pumpAndSettle();
    await tester.enterText(qtyField, '12');
    await tester.pumpAndSettle();

    expect(find.text('Total: 1 baris · 12 unit'), findsOneWidget);
    expect(find.text('Rp 360.000'), findsWidgets);

    // Tambah baris baru.
    await tester.ensureVisible(find.text('Tambah Baris'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tambah Baris'));
    await tester.pumpAndSettle();

    expect(find.text('Baris #2'), findsOneWidget);
    expect(find.text('2 / 100 baris'), findsOneWidget);
  });
}
