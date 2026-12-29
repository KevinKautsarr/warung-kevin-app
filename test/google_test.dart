import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:warung_kevin/dashboard_page.dart';
import 'package:warung_kevin/google_akun.dart';
import 'package:warung_kevin/login_page.dart';
import 'package:warung_kevin/payment_page.dart';
import 'package:warung_kevin/produk_api.dart';
import 'package:warung_kevin/riwayat.dart';
import 'package:warung_kevin/server.dart';
import 'package:warung_kevin/sesi.dart';
import 'package:warung_kevin/tema.dart';
import 'package:warung_kevin/update_user_page.dart';

const profil = '{"user_id": "google_ab12", "nama": "Kevin", "no_hp": "", "alamat": "", "punya_password": false}';

final terkirim = <String, String>{};

Future<void> tekanGoogle(WidgetTester tester, Future<String?> Function() minta,
    {String jawaban = '{}', int status = 200}) async {
  SharedPreferences.setMockInitialValues({});
  Sesi.token = null;
  terkirim.clear();
  GoogleAkun.mintaIdToken = minta;
  ProdukApi.client = MockClient((request) async {
    final nama = request.url.pathSegments.last;
    terkirim[nama] = request.body;
    return switch (nama) {
      'google.php' => http.Response(jawaban, status),
      'profil.php' => http.Response(profil, 200),
      _ => http.Response('[]', 200),
    };
  });
  tester.view.physicalSize = const Size(400, 1600);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(theme: temaWarung(), home: const LoginPage()));
  await tester.tap(find.text('Masuk dengan Google'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('Akun Google lama langsung masuk ke dashboard', (tester) async {
    await tekanGoogle(tester, () async => 'a.b.c',
        jawaban: '{"token": "abc", "nama": "Kevin", "lengkap": true}');
    expect(terkirim['google.php'], 'id_token=a.b.c');
    expect(find.byType(DashboardPage), findsOneWidget);
    expect(find.byType(UpdateUserPage), findsNothing);
    expect(Sesi.token, 'abc');
  });

  testWidgets('Akun Google baru diminta melengkapi data tanpa password lama', (tester) async {
    await tekanGoogle(tester, () async => 'a.b.c',
        jawaban: '{"token": "abc", "nama": "Kevin", "lengkap": false}');
    expect(find.byType(UpdateUserPage), findsOneWidget);
    expect(find.textContaining('Lengkapi nomor HP dan alamat'), findsOneWidget);
    expect(find.text('Password Lama'), findsNothing);
    expect(find.text('Username'), findsNothing);
    // Tidak bisa disimpan selama masih kosong
    terkirim.clear();
    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();
    expect(terkirim['profil.php'], isNull);
    await tester.tap(find.text('Nanti Saja'));
    await tester.pumpAndSettle();
    expect(find.byType(DashboardPage), findsOneWidget);
  });

  testWidgets('Dibatalkan berarti kembali tanpa pesan salah', (tester) async {
    await tekanGoogle(tester, () async => null);
    expect(find.byType(LoginPage), findsOneWidget);
    expect(terkirim, isEmpty);
    expect(tester.widget<OutlinedButton>(find.byType(OutlinedButton)).enabled, isTrue);
  });

  testWidgets('Gagal dari Google atau server menampilkan pesan', (tester) async {
    await tekanGoogle(tester, () async => throw const ServerGagal('Login Google belum diatur di server'));
    expect(find.text('Login Google belum diatur di server'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await tekanGoogle(tester, () async => 'a.b.c', jawaban: '{"message": "Login Google gagal"}', status: 401);
    expect(find.text('Login Google gagal'), findsOneWidget);
    expect(Sesi.token, isNull);
  });

  testWidgets('Tanpa nomor HP dan alamat belum bisa memesan', (tester) async {
    Sesi.token = 'abc';
    var isi = profil;
    ProdukApi.client = MockClient((_) async => http.Response(isi, 200));
    tester.view.physicalSize = const Size(400, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
      theme: temaWarung(),
      home: const PaymentPage(total: 25000, pesanan: [
        ItemRiwayat(kode: 'B-0001', nama: 'Nila Bakar Kecap', harga: 25000, jumlah: 1),
      ]),
    ));
    await tester.pumpAndSettle();
    expect(find.text('Lengkapi nomor HP dan alamat dulu'), findsOneWidget);

    await tester.tap(find.text('Lengkapi Nomor HP dan Alamat'));
    await tester.pumpAndSettle();
    isi = profil.replaceFirst('"no_hp": ""', '"no_hp": "0812"')
        .replaceFirst('"alamat": ""', '"alamat": "Demak"');
    await tester.tap(find.text('Nanti Saja'));
    await tester.pumpAndSettle();
    expect(find.text('Lengkapi nomor HP dan alamat dulu'), findsNothing);
    expect(find.text('Demak'), findsOneWidget);
  });
}
