import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:warung_kevin/dashboard_page.dart';
import 'package:warung_kevin/detail_page.dart';
import 'package:warung_kevin/gambar_produk.dart';
import 'package:warung_kevin/kartu_produk.dart';
import 'package:warung_kevin/main.dart';
import 'package:warung_kevin/payment_page.dart';
import 'package:warung_kevin/produk_api.dart';
import 'package:warung_kevin/tema.dart';

const jsonProduk = '''
[
  {"kd_brg": "B-0001", "nm_brg": "Nila Bakar Kecap", "harga": 25000, "deskripsi": "Nila dengan bumbu kecap", "kategori": "Menu Ikan", "gambar": ""},
  {"kd_brg": "B-0002", "nm_brg": "Gurame Bakar", "harga": 35000.0, "deskripsi": null, "kategori": "Menu Ikan", "gambar": null}
]''';

void jawab(String isi, [int status = 200]) =>
    ProdukApi.client = MockClient((request) async => request.url.path.endsWith('/produk.php')
        ? http.Response(isi, status)
        : http.Response('{"message": "salah alamat"}', 404));

Future<void> bukaDashboard(WidgetTester tester, {int status = 200}) async {
  jawab(jsonProduk, status);
  // Seukuran layar HP pada umumnya, kecuali tes sudah memilih ukuran sendiri
  if (tester.view.physicalSize.width > 480) {
    tester.view.physicalSize = const Size(412, 892);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }
  await tester.pumpWidget(MaterialApp(theme: temaWarung(), home: const DashboardPage()));
  await tester.pumpAndSettle();
}

bool bayarAktif(WidgetTester tester) =>
    tester.widget<ElevatedButton>(find.widgetWithText(ElevatedButton, 'Bayar')).enabled;

void main() {
  testWidgets('Splash menyambut paling lama 2 detik lalu membuka halaman masuk', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const MyApp());
    expect(find.text('Selamat Datang di'), findsOneWidget);
    expect(find.text('Warung Kevin'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 1500));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();
    expect(find.text('Belum punya akun? Registrasi'), findsOneWidget);
  });

  testWidgets('Ketuk gambar menambah total', (tester) async {
    await bukaDashboard(tester);
    await tester.tap(find.byType(GambarProduk).first);
    await tester.tap(find.byType(GambarProduk).first);
    await tester.pumpAndSettle();
    expect(find.text('Rp. 50.000'), findsOneWidget);
    expect(find.text('Total (2 item)'), findsOneWidget);
    expect(find.byType(DashboardPage), findsOneWidget);
  });

  testWidgets('Ketuk nama membuka deskripsi', (tester) async {
    await bukaDashboard(tester);
    await tester.tap(find.text('Nila Bakar Kecap'));
    await tester.pumpAndSettle();
    expect(find.byType(DetailPage), findsOneWidget);
    expect(find.text('Nila dengan bumbu kecap'), findsOneWidget);
    await tester.tap(find.byTooltip('Tambah Nila Bakar Kecap'));
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('Tambah ke Total'));
    await tester.pumpAndSettle();
    expect(find.text('Total (2 item)'), findsOneWidget);
  });

  testWidgets('Tombol + dan - punya label pembaca layar dan cukup besar', (tester) async {
    await bukaDashboard(tester);
    final tambah = find.byTooltip('Tambah Nila Bakar Kecap');
    expect(find.byTooltip('Kurangi Nila Bakar Kecap'), findsNothing);
    await tester.tap(tambah);
    await tester.pumpAndSettle();
    final kurang = find.byTooltip('Kurangi Nila Bakar Kecap');
    for (final tombol in [tambah, kurang]) {
      final ukuran = tester
          .getSize(find.ancestor(of: tombol, matching: find.byType(IconButton)).first);
      expect(ukuran.width, greaterThanOrEqualTo(48));
      expect(ukuran.height, greaterThanOrEqualTo(48));
    }
    await tester.tap(kurang);
    await tester.pumpAndSettle();
    expect(bayarAktif(tester), isFalse);
  });

  testWidgets('Pembaca layar: tombol detail tidak menutupi gambar, Bayar rata kanan', (tester) async {
    final semantik = tester.ensureSemantics();
    await bukaDashboard(tester);
    final detail = tester.getSemantics(find.text('Nila Bakar Kecap'));
    expect(detail.rect.height, lessThan(tester.getSize(find.byType(KartuProduk).first).height / 2));
    final layar = tester.getSize(find.byType(DashboardPage)).width;
    final batas = layar > 480 ? (layar + 480) / 2 : layar;
    expect(tester.getRect(find.widgetWithText(ElevatedButton, 'Bayar')).right, closeTo(batas - 24, 1));
    semantik.dispose();
  });

  testWidgets('Tanpa pesanan tombol Bayar tidak aktif, dengan pesanan membuka pembayaran',
      (tester) async {
    await bukaDashboard(tester);
    expect(bayarAktif(tester), isFalse);
    await tester.tap(find.byType(GambarProduk).first);
    await tester.pumpAndSettle();
    expect(bayarAktif(tester), isTrue);
    // Sesuai soal, tulisan total juga bisa diketuk
    await tester.tap(find.text('Total (1 item)'));
    await tester.pumpAndSettle();
    expect(find.byType(PaymentPage), findsOneWidget);

    await tester.tap(find.text('Hapus'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Hapus Pesanan'));
    await tester.pumpAndSettle();
    expect(find.byType(DashboardPage), findsOneWidget);
    expect(find.text('Rp. 0'), findsOneWidget);
  });

  testWidgets('Menu berisi semua pilihan dari soal', (tester) async {
    await bukaDashboard(tester);
    expect(find.byTooltip('Riwayat Pesanan'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.more_vert));
    await tester.pumpAndSettle();
    for (final menu in [
      'Call Center', 'SMS Center', 'Lokasi / Maps', 'Update User & Password', 'Logout',
    ]) {
      expect(find.text(menu), findsOneWidget);
    }
  });

  testWidgets('Cari menu dan pilih kategori', (tester) async {
    await bukaDashboard(tester);
    await tester.enterText(find.byType(TextField), 'gurame');
    await tester.pumpAndSettle();
    expect(find.text('Gurame Bakar'), findsOneWidget);
    expect(find.text('Nila Bakar Kecap'), findsNothing);
    await tester.enterText(find.byType(TextField), 'sate');
    await tester.pumpAndSettle();
    expect(find.text('Menu tidak ditemukan'), findsOneWidget);
    await tester.tap(find.text('Tampilkan Semua'));
    await tester.pumpAndSettle();
    expect(find.byType(KartuProduk), findsNWidgets(2));
    await tester.ensureVisible(find.text('Gorengan'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Gorengan'));
    await tester.pumpAndSettle();
    expect(find.text('Belum ada menu'), findsOneWidget);
  });

  testWidgets('Menu bawah: pesanan tidak hilang dan Kembali membuka Beranda', (tester) async {
    await bukaDashboard(tester);
    await tester.tap(find.byType(GambarProduk).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Akun'));
    await tester.pumpAndSettle();
    expect(find.text('Update User & Password'), findsOneWidget);
    expect(find.text('Total (1 item)'), findsNothing);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Total (1 item)'), findsOneWidget);
  });

  testWidgets('Tarik ke bawah memperbarui produk, harga, dan pesanan', (tester) async {
    await bukaDashboard(tester);
    await tester.tap(find.byType(GambarProduk).first);
    await tester.tap(find.byType(GambarProduk).last);
    await tester.pumpAndSettle();
    expect(find.text('Rp. 60.000'), findsOneWidget);

    // Di server: harga B-0001 berubah dan B-0002 dihapus
    jawab('[{"kd_brg": "B-0001", "nm_brg": "Nila Bakar Kecap", "harga": 27000}]');
    await tester.fling(find.byType(CustomScrollView), const Offset(0, 400), 1000);
    await tester.pumpAndSettle();
    expect(find.text('Gurame Bakar'), findsNothing);
    expect(find.text('Total (1 item)'), findsOneWidget);
    expect(find.text('Rp. 27.000'), findsNWidgets(2));
  });

  testWidgets('Gagal memuat produk punya tombol Coba Lagi', (tester) async {
    await bukaDashboard(tester, status: 500);
    expect(find.text('Menu gagal dimuat'), findsOneWidget);
    jawab(jsonProduk);
    await tester.tap(find.text('Coba Lagi'));
    await tester.pumpAndSettle();
    expect(find.text('Nila Bakar Kecap'), findsOneWidget);
  });

  testWidgets('Dashboard muat di 360x640 dengan huruf 1,3 kali', (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    await bukaDashboard(tester);
    await tester.tap(find.byType(GambarProduk).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Nila Bakar Kecap'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
