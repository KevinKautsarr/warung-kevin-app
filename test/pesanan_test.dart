import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:warung_kevin/pesanan_api.dart';
import 'package:warung_kevin/produk_api.dart';
import 'package:warung_kevin/riwayat_page.dart';
import 'package:warung_kevin/sesi.dart';
import 'package:warung_kevin/tema.dart';
import 'pembantu.dart';

http.Response berhasil(String link, {int kembali = 0}) => http.Response(
    '{"order_id": "WK-1", "total": 59000, "ongkir": 9000, "kembali": $kembali, '
    '"status": "menunggu", "link": "$link"}',
    200);

Future<void> buatPesanan(WidgetTester tester, {String? metode}) async {
  await bukaPembayaran(tester);
  await pilihTujuan(tester);
  await ketuk(tester, find.text('JNE REG'));
  if (metode != null) await ketuk(tester, find.text(metode));
  if (metode == 'Tunai') await ketuk(tester, find.text('Uang Pas'));
  await ketuk(tester, find.text('Buat Pesanan'));
}

String satuRiwayat(String status, String metode) =>
    '[{"order_id": "WK-1", "waktu": "2026-12-29T10:00:00+07:00", "total": 59000,'
    '"ongkir": 9000, "kurir": "JNE REG", "tujuan": "TEMBALANG", "metode": "$metode",'
    '"status": "$status", "dibayar": 0, "kembali": 0, "link": "",'
    '"items": [{"kode": "B-0001", "nama": "Nila", "harga": 25000, "jumlah": 2}]}]';

Future<void> bukaRiwayat(WidgetTester tester) async {
  await tester.pumpWidget(MaterialApp(
    theme: temaWarung(),
    home: Builder(
      builder: (context) => TextButton(
        onPressed: () => Navigator.push(
            context, MaterialPageRoute(builder: (_) => const RiwayatPage())),
        child: const Text('menu'),
      ),
    ),
  ));
  await tester.tap(find.text('menu'));
  await tester.pumpAndSettle();
}

void main() {
  setUp(() => Sesi.token = null);

  testWidgets('Pesanan Midtrans menunggu lalu menjadi lunas', (tester) async {
    Sesi.token = 'abc';
    var status = 'menunggu';
    serverTiruan({
      'pesan.php': (_) => berhasil('https://contoh.test/bayar'),
      'status.php': (_) => http.Response('{"status": "$status"}', 200),
    });
    await buatPesanan(tester);
    final isi = Map.of(permintaan('pesan.php').single.bodyFields);
    expect(isi.remove('kunci'), matches(RegExp(r'^[0-9a-f]{32}$')));
    expect(isi, {
      'items': '{"B-0001":2}',
      'id_tujuan': '7',
      'tujuan': 'TEMBALANG, SEMARANG',
      'kurir': 'JNE REG',
      'metode': 'midtrans',
      'dibayar': '0',
    });
    expect(permintaan('pesan.php').single.headers['Authorization'], 'Bearer abc');
    expect(find.text('Menunggu Pembayaran'), findsOneWidget);
    expect(find.text('Bayar Sekarang'), findsOneWidget);

    await ketuk(tester, find.text('Cek Status'));
    expect(find.text('Bayar Sekarang'), findsOneWidget);
    status = 'lunas';
    await ketuk(tester, find.text('Cek Status'));
    expect(find.text('Bayar Sekarang'), findsNothing);
    expect(find.text('Bagikan Struk'), findsOneWidget);
  });

  testWidgets('Transfer manual meminta bukti', (tester) async {
    serverTiruan({'pesan.php': (_) => berhasil('')});
    await buatPesanan(tester, metode: 'Transfer Manual');
    expect(find.text('Pilih Foto Bukti'), findsOneWidget);
    expect(find.text('Bayar Sekarang'), findsNothing);
  });

  testWidgets('Pesanan tunai menunggu admin dan tidak meminta bukti', (tester) async {
    serverTiruan({'pesan.php': (_) => berhasil('')});
    await buatPesanan(tester, metode: 'Tunai');
    expect(permintaan('pesan.php').single.bodyFields['dibayar'], '59000');
    expect(find.text('Menunggu Pembayaran'), findsOneWidget);
    expect(find.text('Pilih Foto Bukti'), findsNothing);
    expect(find.text('Bagikan Struk'), findsNothing);
  });

  testWidgets('Coba lagi setelah gagal memakai kunci yang sama', (tester) async {
    serverTiruan({
      'pesan.php': (_) => throw http.ClientException('sinyal putus'),
    });
    await buatPesanan(tester);
    expect(find.textContaining('Tidak dapat terhubung ke server'), findsOneWidget);
    await ketuk(tester, find.text('Buat Pesanan'));
    // Metode diganti, jadi ini pesanan yang berbeda
    await ketuk(tester, find.text('Transfer Manual'));
    await ketuk(tester, find.text('Buat Pesanan'));
    final kunci = permintaan('pesan.php').map((r) => r.bodyFields['kunci']).toList();
    expect(kunci[0], kunci[1]);
    expect(kunci[2], isNot(kunci[0]));
  });

  testWidgets('Riwayat dibaca dari server dan pesanan bisa dilanjutkan', (tester) async {
    serverTiruan({
      'riwayat.php': (_) => http.Response(satuRiwayat('menunggu', 'transfer'), 200),
      'status.php': (_) => http.Response('{"status": "menunggu"}', 200),
    });
    await bukaRiwayat(tester);
    // Pesanan yang belum lunas belum dihitung sebagai belanja
    expect(find.text('Rp. 0'), findsOneWidget);
    await ketuk(tester, find.text('Menunggu Pembayaran'));
    expect(find.text('Pilih Foto Bukti'), findsOneWidget);
  });

  testWidgets('Riwayat kosong punya tombol Lihat Menu', (tester) async {
    serverTiruan({'riwayat.php': (_) => http.Response('[]', 200)});
    await bukaRiwayat(tester);
    await ketuk(tester, find.text('Lihat Menu'));
    expect(find.text('menu'), findsOneWidget);
  });

  testWidgets('Riwayat gagal dimuat punya tombol Coba Lagi', (tester) async {
    var gagal = true;
    serverTiruan({
      'riwayat.php': (_) => gagal
          ? http.Response('rusak', 500)
          : http.Response(satuRiwayat('lunas', 'midtrans'), 200),
    });
    await bukaRiwayat(tester);
    gagal = false;
    await ketuk(tester, find.text('Coba Lagi'));
    expect(find.text('Lunas'), findsOneWidget);
    expect(find.text('Rp. 59.000'), findsNWidgets(2));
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
