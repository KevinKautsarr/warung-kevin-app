import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:warung_kevin/dashboard_page.dart';
import 'package:warung_kevin/login_page.dart';
import 'package:warung_kevin/main.dart';
import 'package:warung_kevin/produk_api.dart';
import 'package:warung_kevin/sesi.dart';
import 'package:warung_kevin/update_user_page.dart';

final terkirim = <String, http.Request>{};

// Jawaban server tiruan, kunci map adalah nama file API
void server(Map<String, http.Response> jawaban) {
  terkirim.clear();
  ProdukApi.client = MockClient((request) async {
    final nama = request.url.pathSegments.last;
    terkirim[nama] = request;
    return jawaban[nama] ?? http.Response('[]', 200);
  });
}

Future<void> bukaAplikasi(WidgetTester tester, {Map<String, Object> isi = const {}}) async {
  SharedPreferences.setMockInitialValues(isi);
  await tester.pumpWidget(const MyApp());
  await tester.pump(const Duration(seconds: 3));
  await tester.pumpAndSettle();
}

Finder kolom(String label) => find.widgetWithText(TextFormField, label);

Future<void> tekan(WidgetTester tester, Finder tombol) async {
  await tester.ensureVisible(tombol);
  await tester.pumpAndSettle();
  await tester.tap(tombol);
  await tester.pumpAndSettle();
}

Future<void> isiDaftar(WidgetTester tester) async {
  await tekan(tester, find.text('Belum punya akun? Registrasi'));
  await tester.enterText(kolom('Nama Lengkap'), 'Kevin');
  await tester.enterText(kolom('Nomor HP'), '0812-0000 0000');
  await tester.enterText(kolom('Alamat'), 'Mranggen, Demak');
  await tester.enterText(kolom('Username'), 'kevin01');
  await tester.enterText(kolom('Password'), 'rahasia1');
  await tekan(tester, find.text('Daftar'));
}

const token = 'abc';
final akunBaru = http.Response('{"token": "$token", "nama": "Kevin"}', 200);

void main() {
  setUp(() {
    Sesi.token = null;
    Sesi.nama = '';
    server({});
  });

  testWidgets('Halaman pertama adalah Masuk', (tester) async {
    await bukaAplikasi(tester);
    expect(find.widgetWithText(ElevatedButton, 'Masuk'), findsOneWidget);
    expect(find.text('Nama Lengkap'), findsNothing);
    expect(find.text('Reset'), findsNothing);
  });

  testWidgets('Yang sudah masuk langsung ke dashboard', (tester) async {
    await bukaAplikasi(tester, isi: {'token': token, 'nama': 'Kevin'});
    expect(find.byType(DashboardPage), findsOneWidget);
  });

  testWidgets('Tombol Kembali di Daftar membuka Masuk', (tester) async {
    await bukaAplikasi(tester);
    await tekan(tester, find.text('Belum punya akun? Registrasi'));
    expect(find.text('Buat Akun Baru'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Selamat Datang'), findsOneWidget);
    await tekan(tester, find.text('Belum punya akun? Registrasi'));
    await tekan(tester, find.text('Kembali'));
    expect(find.text('Selamat Datang'), findsOneWidget);
  });

  testWidgets('Daftar mengirim semua isian lalu membuka dashboard', (tester) async {
    server({'daftar.php': akunBaru});
    await bukaAplikasi(tester);
    await isiDaftar(tester);
    expect(terkirim['daftar.php']!.bodyFields, {
      'nama': 'Kevin',
      'no_hp': '081200000000',
      'alamat': 'Mranggen, Demak',
      'user_id': 'kevin01',
      'password': 'rahasia1',
    });
    expect(find.byType(DashboardPage), findsOneWidget);
    expect(Sesi.header, {'Authorization': 'Bearer $token'});
  });

  testWidgets('Isian salah ditandai di kolomnya dan tidak dikirim', (tester) async {
    await bukaAplikasi(tester);
    await tekan(tester, find.text('Belum punya akun? Registrasi'));
    await tester.enterText(kolom('Password'), '123');
    await tekan(tester, find.text('Daftar'));
    expect(find.text('Nama wajib diisi'), findsOneWidget);
    expect(find.text('Password minimal 8 karakter'), findsOneWidget);
    expect(terkirim.containsKey('daftar.php'), isFalse);
  });

  testWidgets('Password salah menampilkan pesan server, isian tidak hilang', (tester) async {
    server({'masuk.php': http.Response('{"message": "Username atau password salah"}', 401)});
    await bukaAplikasi(tester);
    await tester.enterText(kolom('Username'), 'kevin01');
    await tester.enterText(kolom('Password'), 'salah123');
    await tekan(tester, find.widgetWithText(ElevatedButton, 'Masuk'));
    expect(find.text('Username atau password salah'), findsOneWidget);
    expect(find.text('kevin01'), findsOneWidget);

    // Setelah isian diperbaiki, tombol Masuk bisa dipakai lagi
    server({'masuk.php': akunBaru});
    await tester.enterText(kolom('Username'), 'kevin02');
    await tekan(tester, find.widgetWithText(ElevatedButton, 'Masuk'));
    expect(find.byType(DashboardPage), findsOneWidget);
  });

  testWidgets('Sesi habis kembali ke Masuk dengan pesan', (tester) async {
    const pesan = 'Sesi berakhir, silakan masuk lagi';
    server({'profil.php': http.Response(jsonEncode({'message': pesan}), 401)});
    await bukaAplikasi(tester, isi: {'token': token, 'nama': 'Kevin'});
    await tester.tap(find.byIcon(Icons.more_vert));
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('Update User'));
    await tester.pumpAndSettle();
    expect(find.byType(LoginPage), findsOneWidget);
    expect(find.text(pesan), findsOneWidget);
    expect(Sesi.token, isNull);
  });

  testWidgets('Form daftar muat di layar 360x640 dengan huruf 1,3 kali', (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    server({'daftar.php': akunBaru});
    await bukaAplikasi(tester);
    await isiDaftar(tester);
    expect(tester.takeException(), isNull);
    expect(terkirim.containsKey('daftar.php'), isTrue);
  });

  testWidgets('Logout tetap berhasil walaupun sinyal putus', (tester) async {
    await bukaAplikasi(tester, isi: {'token': token, 'nama': 'Kevin'});
    ProdukApi.client = MockClient((request) async {
      terkirim[request.url.pathSegments.last] = request;
      throw http.ClientException('putus');
    });
    await tester.tap(find.byIcon(Icons.more_vert));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Logout'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Keluar'));
    await tester.pumpAndSettle();
    expect(find.byType(LoginPage), findsOneWidget);
    expect(terkirim['keluar.php']!.headers['Authorization'], 'Bearer $token');
    expect((await SharedPreferences.getInstance()).getString('token'), isNull);
  });

  testWidgets('Ganti password membutuhkan password lama', (tester) async {
    Sesi.token = token;
    server({
      'profil.php': http.Response(
          '{"user_id": "kevin01", "nama": "Kevin", "no_hp": "081200000000", "alamat": "Demak"}', 200),
    });
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const MaterialApp(home: UpdateUserPage()));
    await tester.pumpAndSettle();
    await tester.enterText(kolom('Password Baru'), 'baru12345');
    await tekan(tester, find.text('Update'));
    expect(find.text('Isi password lama untuk mengganti username atau password'), findsOneWidget);
    expect(terkirim['profil.php']!.method, 'GET');

    await tester.enterText(kolom('Password Lama'), 'rahasia1');
    await tekan(tester, find.text('Update'));
    expect(terkirim['profil.php']!.bodyFields['password_baru'], 'baru12345');
    expect(terkirim['profil.php']!.bodyFields['password_lama'], 'rahasia1');
  });

  test('Password tidak disimpan di HP dan data lama dihapus', () async {
    SharedPreferences.setMockInitialValues(
        {'username': 'a', 'password': 'b', 'isLoggedIn': true, 'riwayat': '[]'});
    await Sesi.muat();
    expect(Sesi.token, isNull);
    await Sesi.simpan(token, 'Kevin');
    expect((await SharedPreferences.getInstance()).getKeys(), {'token', 'nama'});
  });
}
