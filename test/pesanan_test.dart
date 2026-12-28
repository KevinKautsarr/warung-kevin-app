import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:warung_kevin/payment_page.dart';
import 'package:warung_kevin/pesanan_api.dart';
import 'package:warung_kevin/produk_api.dart';
import 'package:warung_kevin/riwayat.dart';
import 'package:warung_kevin/riwayat_page.dart';

const pesanan = [
  ItemRiwayat(kode: 'B-0001', nama: 'Nila Bakar Kecap', harga: 25000, jumlah: 2),
];

Future<void> buatPesanan(WidgetTester tester, http.Response jawaban,
    {String? metode, void Function(Map<String, String>)? periksa}) async {
  tester.view.physicalSize = const Size(500, 2200);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues({'nama': 'Kevin'});
  var status = 'menunggu';
  ProdukApi.client = MockClient((request) async {
    switch (request.url.pathSegments.last) {
      case 'tujuan.php':
        return http.Response('[{"id": 7, "label": "TEMBALANG, SEMARANG"}]', 200);
      case 'ongkir.php':
        return http.Response(
            '[{"kurir": "JNE", "layanan": "REG", "biaya": 9000, "estimasi": "1 hari"}]', 200);
      case 'pesan.php':
        periksa?.call(request.bodyFields);
        return jawaban;
      case 'status.php':
        final sekarang = status;
        status = 'lunas';
        return http.Response('{"status": "$sekarang"}', 200);
    }
    return http.Response('{"message": "salah alamat"}', 404);
  });
  await tester.pumpWidget(
      const MaterialApp(home: PaymentPage(total: 50000, pesanan: pesanan)));
  await tester.enterText(find.byType(TextField).first, 'tembalang');
  await tester.pump(const Duration(milliseconds: 600));
  await tester.pumpAndSettle();
  await tester.tap(find.text('TEMBALANG, SEMARANG').last);
  await tester.pumpAndSettle();
  await tester.tap(find.text('JNE REG'));
  if (metode != null) await tester.tap(find.text(metode));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Buat Pesanan'));
  await tester.pumpAndSettle();
}

http.Response berhasil(String link) => http.Response(
    '{"order_id": "WK-1", "total": 59000, "ongkir": 9000, "link": "$link"}', 200);

void main() {
  testWidgets('Pesanan Midtrans tersimpan lalu menjadi lunas', (tester) async {
    await buatPesanan(tester, berhasil('https://contoh.test/bayar'), periksa: (isi) {
      expect(isi, {
        'items': '{"B-0001":2}',
        'id_tujuan': '7',
        'tujuan': 'TEMBALANG, SEMARANG',
        'kurir': 'JNE REG',
        'pembeli': 'Kevin',
        'metode': 'midtrans',
      });
    });
    expect(find.text('Menunggu Pembayaran'), findsOneWidget);
    expect(find.text('Bayar Sekarang'), findsOneWidget);
    expect((await RiwayatStorage.muat()).single.linkBayar, 'https://contoh.test/bayar');

    await tester.tap(find.text('Cek Status'));
    await tester.pumpAndSettle();
    expect(find.text('Bayar Sekarang'), findsOneWidget);
    await tester.tap(find.text('Cek Status'));
    await tester.pumpAndSettle();
    expect(find.text('Midtrans'), findsOneWidget);
    expect(find.text('Bayar Sekarang'), findsNothing);
    expect((await RiwayatStorage.muat()).single.status, 'lunas');
  });

  testWidgets('Transfer manual meminta bukti dan bisa dilanjutkan dari riwayat',
      (tester) async {
    await buatPesanan(tester, berhasil(''), metode: 'Transfer Manual');
    expect(find.text('Pilih Foto Bukti'), findsOneWidget);
    expect(find.text('Bayar Sekarang'), findsNothing);

    // Aplikasi dibuka ulang dari halaman riwayat
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(const MaterialApp(home: RiwayatPage()));
    await tester.pumpAndSettle();
    // Pesanan yang belum lunas belum dihitung sebagai pendapatan
    expect(find.text('Rp. 0'), findsOneWidget);
    await tester.tap(find.textContaining('Menunggu Pembayaran'));
    await tester.pumpAndSettle();
    expect(find.text('Pilih Foto Bukti'), findsOneWidget);
  });

  testWidgets('Jika server menolak, form tetap terbuka', (tester) async {
    await buatPesanan(
        tester, http.Response('{"message": "Tidak dapat terhubung ke Midtrans"}', 502));
    expect(find.text('Tidak dapat terhubung ke Midtrans'), findsOneWidget);
    expect(find.text('Buat Pesanan'), findsOneWidget);
    expect(await RiwayatStorage.muat(), isEmpty);
  });

  test('Bukti bayar dikirim sebagai file', () async {
    ProdukApi.client = MockClient((request) async {
      expect(request.headers['content-type'], startsWith('multipart/form-data'));
      expect(request.body, contains('WK-1'));
      expect(request.body, contains('filename="bukti.jpg"'));
      return http.Response('{"status": "dicek"}', 200);
    });
    expect(await PesananApi.kirimBukti('WK-1', Uint8List.fromList([1, 2]), 'bukti.jpg'), 'dicek');
  });
}
