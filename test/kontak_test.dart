import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:warung_kevin/call_center_page.dart';
import 'package:warung_kevin/kontak.dart';
import 'package:warung_kevin/produk_api.dart';
import 'package:warung_kevin/sms_page.dart';
import 'package:warung_kevin/tema.dart';

Future<void> buka(WidgetTester tester, Widget halaman, {String nomor = '6281234567890', int status = 200}) async {
  Kontak.lupakan();
  ProdukApi.client = MockClient((_) async =>
      http.Response('{"nomor": "$nomor", "rekening": "Bank A 123", "message": "gagal"}', status));
  await tester.pumpWidget(MaterialApp(theme: temaWarung(), home: halaman));
  await tester.pumpAndSettle();
}

void main() {
  test('Alamat telepon, WhatsApp, dan SMS benar', () {
    expect(uriTelepon('6281234567890').toString(), 'tel:+6281234567890');
    expect(uriWhatsapp('6281234567890', 'Halo & apa kabar').toString(),
        'https://wa.me/6281234567890?text=Halo%20%26%20apa%20kabar');
    expect(uriSms('6281234567890', 'Halo Kevin').toString(),
        'sms:+6281234567890?body=Halo%20Kevin');
  });

  testWidgets('Call Center menampilkan nomor dari server dan dua tombol', (tester) async {
    await buka(tester, const CallCenterPage());
    expect(find.text('+62 812-3456-7890'), findsOneWidget);
    expect(find.text('Telepon'), findsOneWidget);
    expect(find.text('Chat WhatsApp'), findsOneWidget);
  });

  testWidgets('Jika aplikasi tidak bisa dibuka, pengguna diberi tahu', (tester) async {
    await buka(tester, const CallCenterPage());
    await tester.tap(find.text('Telepon'));
    // Memberi waktu plugin asli menjawab bahwa ia tidak tersedia
    await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 100)));
    await tester.pumpAndSettle();
    expect(find.textContaining('tidak bisa dibuka'), findsOneWidget);
  });

  testWidgets('Nomor bisa disalin', (tester) async {
    String? disalin;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform,
        (panggilan) async {
      if (panggilan.method == 'Clipboard.setData') disalin = panggilan.arguments['text'];
      return null;
    });
    await buka(tester, const CallCenterPage());
    await tester.tap(find.byTooltip('Salin nomor'));
    await tester.pumpAndSettle();
    expect(disalin, '+6281234567890');
  });

  testWidgets('SMS tidak pernah mengaku terkirim', (tester) async {
    await buka(tester, const SmsPage());
    await tester.tap(find.text('Buka Aplikasi SMS'));
    await tester.pumpAndSettle();
    expect(find.text('Isi pesan dulu'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Halo');
    await tester.tap(find.text('Buka Aplikasi SMS'));
    await tester.pumpAndSettle();
    expect(find.text('Pesan terkirim'), findsNothing);
  });

  testWidgets('Nomor belum diisi atau server gagal tetap dijelaskan', (tester) async {
    await buka(tester, const CallCenterPage(), nomor: '');
    expect(find.text('Kontak belum tersedia'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await buka(tester, const CallCenterPage(), status: 500);
    expect(find.text('Coba Lagi'), findsOneWidget);
  });
}
