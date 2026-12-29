import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:warung_kevin/dashboard_page.dart';
import 'package:warung_kevin/gambar_produk.dart';
import 'package:warung_kevin/main.dart';
import 'package:warung_kevin/produk_api.dart';

const jsonBarang = '''
[
  {"kd_brg": "B-0001", "nm_brg": "Nila Bakar Kecap", "harga": 25000, "deskripsi": "Nila", "kategori": "Menu Ikan", "gambar": ""},
  {"kd_brg": "B-0002", "nm_brg": "Gurame Bakar", "harga": 35000.0, "deskripsi": null, "kategori": "Menu Ikan", "gambar": null}
]''';

// Membuka dashboard dengan jawaban API tiruan
Future<void> bukaDashboard(WidgetTester tester, {int status = 200}) async {
  ProdukApi.client = MockClient((_) async => http.Response(jsonBarang, status));
  await tester.pumpWidget(const MaterialApp(home: DashboardPage()));
  await tester.pumpAndSettle();
}

void main() {
  setUp(() {
    ProdukApi.client = MockClient((_) async => http.Response(jsonBarang, 200));
  });

  testWidgets('Muat ulang memperbarui produk, harga, dan pesanan',
      (WidgetTester tester) async {
    await bukaDashboard(tester);
    await tester.tap(find.byType(GambarProduk).first);
    await tester.tap(find.byType(GambarProduk).last);
    await tester.pump();
    expect(find.text('Total : Rp. 60.000'), findsOneWidget);

    // Di server: harga B-0001 berubah dan B-0002 dihapus
    ProdukApi.client = MockClient((_) async => http.Response(
        '[{"kd_brg": "B-0001", "nm_brg": "Nila Bakar Kecap", "harga": 27000}]', 200));
    await tester.tap(find.byIcon(Icons.refresh));
    await tester.pumpAndSettle();
    expect(find.text('Gurame Bakar'), findsNothing);
    expect(find.text('Total : Rp. 27.000'), findsOneWidget);
  });

  testWidgets('Dashboard memberi tahu jika server tidak bisa dihubungi',
      (WidgetTester tester) async {
    await bukaDashboard(tester, status: 500);
    expect(find.text('Tidak dapat terhubung ke server'), findsOneWidget);

    ProdukApi.client = MockClient((_) async => http.Response(jsonBarang, 200));
    await tester.tap(find.text('Coba Lagi'));
    await tester.pumpAndSettle();
    expect(find.text('Nila Bakar Kecap'), findsOneWidget);
  });

  testWidgets('App smoke test - splash screen shows store name and routes to login',
      (WidgetTester tester) async {
    // Inisialisasi mock SharedPreferences dengan status belum login
    SharedPreferences.setMockInitialValues({});

    // Membangun widget aplikasi MyApp
    await tester.pumpWidget(const MyApp());

    // Verifikasi elemen splash: sambutan, nama toko, dan tagline
    expect(find.text('Selamat Datang di'), findsOneWidget);
    expect(find.text('Warung Kevin'), findsOneWidget);
    expect(find.text('Ikan Bakar Segar'), findsOneWidget);

    // Pompa waktu 3 detik agar splash selesai (animasi 1.8s + jeda 0.5s)
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();

    // Karena belum login, setelah splash screen harus menuju halaman Login / Registrasi
    expect(find.text('Warung Kevin'), findsWidgets);
    expect(find.text('Belum punya akun? Registrasi'), findsOneWidget);
  });

  testWidgets('Dashboard renders grid products and total bar',
      (WidgetTester tester) async {
    await bukaDashboard(tester);

    // Verifikasi produk muncul di layar
    expect(find.text('Nila Bakar Kecap'), findsOneWidget);
    expect(find.text('Gurame Bakar'), findsOneWidget);
    expect(find.text('Total : Rp. 0'), findsOneWidget);
    expect(find.text('Pilih menu untuk mulai memesan'), findsOneWidget);
  });

  testWidgets('Tapping product image in Dashboard displays stepper and increments total',
      (WidgetTester tester) async {
    await bukaDashboard(tester);

    // Ketuk produk pertama
    await tester.tap(find.byType(GambarProduk).first);
    await tester.pump();

    // Verifikasi stepper muncul (angka '1' dan ikon add/remove) dan Total bertambah
    expect(find.text('1'), findsOneWidget);
    expect(find.byIcon(Icons.remove), findsOneWidget);
    expect(find.byIcon(Icons.add), findsOneWidget);
    expect(find.text('Total : Rp. 25.000'), findsOneWidget);
  });
}
