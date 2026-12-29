import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:warung_kevin/payment_page.dart';
import 'package:warung_kevin/produk_api.dart';
import 'package:warung_kevin/riwayat.dart';
import 'package:warung_kevin/tema.dart';

const pesanan = [
  ItemRiwayat(kode: 'B-0001', nama: 'Nila Bakar Kecap', harga: 25000, jumlah: 2),
];
const tujuanSemarang = '[{"id": 7, "label": "TEMBALANG, SEMARANG"}]';
const duaKurir =
    '[{"kurir": "JNE", "layanan": "REG", "biaya": 9000, "estimasi": "1 hari"},'
    '{"kurir": "JNT", "layanan": "EZ", "biaya": 12000, "estimasi": ""}]';

// Server tiruan. Jawaban bisa diganti per file, dan semua permintaan dicatat
final dikirim = <http.Request>[];
void serverTiruan(Map<String, http.Response Function(http.Request)> jawaban) {
  dikirim.clear();
  ProdukApi.client = MockClient((request) async {
    final nama = request.url.pathSegments.last;
    dikirim.add(request);
    if (jawaban[nama] != null) return jawaban[nama]!(request);
    return switch (nama) {
      'tujuan.php' => http.Response(tujuanSemarang, 200),
      'ongkir.php' => http.Response(duaKurir, 200),
      _ => http.Response('{"message": "salah alamat"}', 404),
    };
  });
}

List<http.Request> permintaan(String nama) =>
    dikirim.where((r) => r.url.pathSegments.last == nama).toList();

Future<void> bukaPembayaran(WidgetTester tester,
    {Size layar = const Size(500, 2200), double huruf = 1}) async {
  tester.view.physicalSize = layar;
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = huruf;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearAllTestValues);
  await tester.pumpWidget(MaterialApp(
    theme: temaWarung(),
    home: const PaymentPage(total: 50000, pesanan: pesanan),
  ));
  await tester.pumpAndSettle();
}

Future<void> ketuk(WidgetTester tester, Finder tujuan) async {
  await tester.ensureVisible(tujuan);
  await tester.pumpAndSettle();
  await tester.tap(tujuan);
  await tester.pumpAndSettle();
}

Future<void> pilihTujuan(WidgetTester tester) async {
  await tester.enterText(find.byType(TextField).first, 'tembalang');
  await tester.pump(const Duration(milliseconds: 600));
  await tester.pumpAndSettle();
  await tester.tap(find.text('TEMBALANG, SEMARANG').last);
  await tester.pumpAndSettle();
}
