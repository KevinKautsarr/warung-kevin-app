import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:warung_kevin/komponen.dart';
import 'package:warung_kevin/riwayat.dart';
import 'pembantu.dart';

bool tombolAktif(WidgetTester tester) =>
    tester.widget<TombolUtama>(find.byType(TombolUtama)).onTekan != null;

void main() {
  setUp(() => serverTiruan({}));

  testWidgets('Total sudah termasuk ongkir, tujuan bisa diubah', (tester) async {
    await bukaPembayaran(tester);
    expect(tombolAktif(tester), isFalse);

    expect(find.text('Pilih tujuan pengiriman dulu'), findsOneWidget);

    await pilihTujuan(tester);
    expect(find.text('Pilih kurir dulu'), findsOneWidget);
    expect(permintaan('ongkir.php').single.bodyFields, {'tujuan': '7', 'berat': '1000'});
    await ketuk(tester, find.text('JNE REG'));
    expect(find.text('Rp. 59.000'), findsOneWidget);
    expect(tombolAktif(tester), isTrue);

    // Mengubah tujuan membatalkan kurir sebelumnya
    await ketuk(tester, find.text('Ubah').first);
    expect(find.text('JNE REG'), findsNothing);
    expect(find.text('Rp. 59.000'), findsNothing);
    expect(tombolAktif(tester), isFalse);

    await pilihTujuan(tester);
    await ketuk(tester, find.text('JNT EZ'));
    expect(find.text('Rp. 62.000'), findsOneWidget);
  });

  testWidgets('Kurir terpilih menyusut dan bisa diubah', (tester) async {
    await bukaPembayaran(tester);
    await pilihTujuan(tester);
    await ketuk(tester, find.text('JNE REG'));
    expect(find.text('JNT EZ'), findsNothing);

    await ketuk(tester, find.text('Ubah').last);
    expect(find.text('JNE REG'), findsOneWidget);
    await ketuk(tester, find.text('JNT EZ'));
    expect(find.text('JNE REG'), findsNothing);
    expect(find.text('Rp. 62.000'), findsOneWidget);
    // Daftar kurir tidak diminta ulang ke server
    expect(permintaan('ongkir.php'), hasLength(1));
  });

  testWidgets('Tunai kurang tidak bisa dipesan', (tester) async {
    await bukaPembayaran(tester);
    await pilihTujuan(tester);
    await ketuk(tester, find.text('JNE REG'));
    await ketuk(tester, find.text('Tunai'));
    expect(tombolAktif(tester), isFalse);
    await ketuk(tester, find.widgetWithText(ActionChip, 'Rp. 50.000'));
    expect(find.text('Uang kurang Rp. 9.000'), findsOneWidget);
    expect(tombolAktif(tester), isFalse);
    await ketuk(tester, find.text('Rp. 100.000'));
    expect(find.text('Rp. 41.000'), findsOneWidget);
    expect(tombolAktif(tester), isTrue);
  });

  testWidgets('Total dan tombol tetap terlihat di layar 360x640', (tester) async {
    for (final huruf in [1.0, 1.3]) {
      await tester.pumpWidget(const SizedBox());
      await bukaPembayaran(tester, layar: const Size(360, 640), huruf: huruf);
      final layar = Offset.zero & const Size(360, 640);
      void terlihat(Finder f) {
        final kotak = tester.getRect(f);
        expect(layar.contains(kotak.topLeft), isTrue, reason: '$huruf $f');
        expect(layar.contains(kotak.bottomRight), isTrue, reason: '$huruf $f');
      }

      terlihat(find.text('Buat Pesanan'));
      terlihat(find.text('Rp. 50.000').last);
      await pilihTujuan(tester);
      await ketuk(tester, find.text('JNE REG'));
      terlihat(find.text('Buat Pesanan'));
      terlihat(find.text('Rp. 59.000'));
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('Pesan dari server tampil dan bisa dicoba lagi', (tester) async {
    var gagal = true;
    serverTiruan({
      'ongkir.php': (_) => gagal
          ? http.Response('{"message": "RajaOngkir: kuota habis"}', 502)
          : http.Response(duaKurir, 200),
    });
    await bukaPembayaran(tester);
    await pilihTujuan(tester);
    expect(find.text('RajaOngkir: kuota habis'), findsOneWidget);
    gagal = false;
    await ketuk(tester, find.text('Coba Lagi'));
    expect(find.text('JNE REG'), findsOneWidget);
  });

  test('Riwayat dari server terbaca lengkap', () {
    final t = Transaksi.fromJson({
      'order_id': 'WK-1', 'waktu': '2026-12-29T00:30:00+07:00', 'total': 59000,
      'ongkir': 9000, 'kurir': 'JNE REG', 'tujuan': 'TEMBALANG', 'metode': 'tunai',
      'status': 'menunggu', 'dibayar': 100000, 'kembali': 41000, 'link': '',
      'items': [{'kode': 'B-0001', 'nama': 'Nila', 'harga': 25000, 'jumlah': 2}],
    });
    expect(t.waktu.toUtc(), DateTime.utc(2026, 12, 28, 17, 30));
    expect((t.id, t.uangDiterima, t.kembalian, t.items.single.subtotal),
        ('WK-1', 100000, 41000, 50000));
    expect(t.denganStatus('lunas').status, 'lunas');
    expect(buatTeksStruk(t), contains('Kembalian      : Rp. 41.000'));
  });
}
