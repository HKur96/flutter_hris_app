import 'package:flutter/material.dart';
import 'package:flutter_hris_app/modules/piece_rate/presentation/screen/my_piece_rate_screen.dart';
import 'package:flutter_hris_app/modules/piece_rate/presentation/widget/my_piece_rate_entry_card.dart';
import 'package:flutter_hris_app/modules/piece_rate/presentation/widget/my_piece_rate_entry_row.dart';
import 'package:flutter_hris_app/modules/piece_rate/presentation/widget/my_piece_rate_rate_card.dart';
import 'package:flutter_hris_app/modules/piece_rate/presentation/widget/my_piece_rate_rate_row.dart';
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
    'Web: ringkasan, riwayat divide-y, lalu Daftar Tarif Berlaku (aktif saja)',
    (tester) async {
      const desktopSize = Size(1280, 900);
      await setViewport(tester, desktopSize);

      await tester.pumpWidget(
        createTestApp(screenSize: desktopSize, child: const MyPieceRateView()),
      );
      await tester.pumpAndSettle();

      expect(find.text('Hasil Borongan Saya'), findsOneWidget);
      expect(find.text('Total Unit Dihasilkan'), findsOneWidget);
      expect(find.text('60 unit'), findsOneWidget);
      expect(find.text('Akumulasi Upah Borongan'), findsOneWidget);
      expect(find.text('Rp 2.160.000'), findsOneWidget);
      expect(find.textContaining('Periode'), findsOneWidget);
      expect(find.text('Bulan Ini'), findsOneWidget);
      expect(find.text('7 Hari'), findsOneWidget);
      expect(find.text('Pilih Tanggal'), findsOneWidget);

      expect(find.byType(MyPieceRateEntryRow), findsNWidgets(2));
      expect(find.textContaining('Tas Ransel Kulit'), findsWidgets);
      expect(find.textContaining('Batch pagi selesai'), findsOneWidget);
      expect(find.textContaining('Rp 45.000'), findsWidgets);

      // Pindah ke Daftar Tarif Berlaku: hanya item aktif.
      await tester.tap(find.text('Daftar Tarif Berlaku'));
      await tester.pumpAndSettle();

      expect(find.byType(MyPieceRateRateRow), findsNWidgets(2));
      expect(find.text('Rp 45.000 / pcs'), findsOneWidget);
      expect(find.text('Rp 30.000 / pcs'), findsOneWidget);
      expect(find.textContaining('Dompet Kulit Lipat'), findsNothing);
    },
  );

  testWidgets(
    'Mobile: kartu ringkasan stack, kartu riwayat, lalu kartu tarif',
    (tester) async {
      const mobileSize = Size(390, 844);
      await setViewport(tester, mobileSize);

      await tester.pumpWidget(
        createTestApp(screenSize: mobileSize, child: const MyPieceRateView()),
      );
      await tester.pumpAndSettle();

      expect(find.text('Hasil Borongan Saya'), findsOneWidget);
      expect(find.text('Rp 2.160.000'), findsOneWidget);
      expect(find.text('60 unit'), findsOneWidget);
      expect(find.text('Riwayat Saya'), findsOneWidget);
      expect(find.text('Daftar Tarif'), findsOneWidget);
      expect(find.byType(MyPieceRateEntryCard), findsNWidgets(2));
      expect(find.textContaining('Batch pagi selesai'), findsOneWidget);

      await tester.tap(find.text('Daftar Tarif'));
      await tester.pumpAndSettle();

      expect(find.byType(MyPieceRateRateCard), findsNWidgets(2));
      expect(find.text('Rp 45.000 / pcs'), findsOneWidget);
      expect(find.textContaining('Dompet Kulit Lipat'), findsNothing);
    },
  );

  testWidgets('Filter 7 Hari tetap memuat riwayat pada rentang berjalan', (
    tester,
  ) async {
    const desktopSize = Size(1280, 900);
    await setViewport(tester, desktopSize);

    await tester.pumpWidget(
      createTestApp(screenSize: desktopSize, child: const MyPieceRateView()),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('7 Hari'));
    await tester.pumpAndSettle();

    expect(find.byType(MyPieceRateEntryRow), findsNWidgets(2));
    expect(find.text('60 unit'), findsOneWidget);
    expect(find.text('Rp 2.160.000'), findsOneWidget);
  });
}
