import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:warung_kevin/payment_page.dart';
import 'package:warung_kevin/produk_api.dart';
import 'package:warung_kevin/riwayat.dart';

const pesanan = [ItemRiwayat(nama: 'Nila Bakar Kecap', harga: 25000, jumlah: 2)];

bool tombolBayarAktif(WidgetTester tester) => tester
    .widget<ElevatedButton>(find.widgetWithText(ElevatedButton, 'Bayar'))
    .enabled;

Future<void> pilihTujuan(WidgetTester tester) async {
  await tester.enterText(find.byType(TextField).first, 'tembalang');
  await tester.pump(const Duration(milliseconds: 600));
  await tester.pumpAndSettle();
  await tester.tap(find.text('TEMBALANG, SEMARANG').last);
  await tester.pumpAndSettle();
}

Future<void> bukaPembayaran(WidgetTester tester) async {
  tester.view.physicalSize = const Size(500, 2200);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues({});
  await tester.pumpWidget(
      const MaterialApp(home: PaymentPage(total: 50000, pesanan: pesanan)));
}

void main() {
  testWidgets('Total bayar dan struk sudah termasuk ongkir', (tester) async {
    Map<String, String>? dikirim;
    ProdukApi.client = MockClient((request) async {
      if (request.method == 'GET') {
        return http.Response('[{"id": 7, "label": "TEMBALANG, SEMARANG"}]', 200);
      }
      dikirim = request.bodyFields;
      return http.Response(
          '[{"kurir": "JNE", "layanan": "REG", "biaya": 9000, "estimasi": "1 day"},'
          '{"kurir": "JNT", "layanan": "EZ", "biaya": 12000, "estimasi": ""}]',
          200);
    });
    await bukaPembayaran(tester);

    // Tanpa ongkir belum bisa membayar walau uangnya cukup
    await tester.tap(find.text('Tunai'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Rp 100.000'));
    await tester.pump();
    expect(tombolBayarAktif(tester), isFalse);

    await pilihTujuan(tester);
    expect(dikirim, {'tujuan': '7', 'berat': '1000'});
    await tester.tap(find.text('JNE REG'));
    await tester.pumpAndSettle();
    expect(find.text('Rp. 59.000'), findsOneWidget);
    expect(tombolBayarAktif(tester), isFalse);

    // Mengetik ulang tujuan membatalkan ongkir sebelumnya
    await tester.enterText(find.byType(TextField).first, 'te');
    await tester.pumpAndSettle();
    expect(find.text('JNE REG'), findsNothing);
    expect(find.text('Belum dipilih'), findsOneWidget);

    await pilihTujuan(tester);
    await tester.tap(find.text('JNT EZ'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Uang Pas'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ElevatedButton, 'Bayar'));
    await tester.pumpAndSettle();
    expect(find.text('Ongkir JNT EZ'), findsOneWidget);

    final transaksi = (await RiwayatStorage.muat()).single;
    expect(transaksi.total, 62000);
    expect(transaksi.ongkir, 12000);
    expect(transaksi.tujuan, 'TEMBALANG, SEMARANG');
  });

  testWidgets('Pesan dari server tampil dan bisa dicoba lagi', (tester) async {
    var gagal = true;
    ProdukApi.client = MockClient((request) async {
      if (request.method == 'GET') {
        return http.Response('[{"id": 7, "label": "TEMBALANG, SEMARANG"}]', 200);
      }
      return gagal
          ? http.Response('{"message": "RajaOngkir: kuota habis"}', 502)
          : http.Response(
              '[{"kurir": "JNE", "layanan": "REG", "biaya": 9000, "estimasi": "1 day"}]',
              200);
    });
    await bukaPembayaran(tester);
    await pilihTujuan(tester);
    expect(find.text('RajaOngkir: kuota habis'), findsOneWidget);
    gagal = false;
    await tester.tap(find.text('Coba Lagi'));
    await tester.pumpAndSettle();
    expect(find.text('JNE REG'), findsOneWidget);
  });

  test('Riwayat lama tanpa ongkir tetap terbaca', () {
    final lama = Transaksi.fromJson({'id': '1', 'items': [], 'total': 5000});
    expect(lama.ongkir, 0);
    expect(buatTeksStruk(lama).contains('Kurir'), isFalse);
  });
}
