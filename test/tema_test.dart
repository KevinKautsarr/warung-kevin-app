import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:warung_kevin/app_colors.dart';
import 'package:warung_kevin/komponen.dart';
import 'package:warung_kevin/tema.dart';

// Rasio kontras WCAG, teks biasa minimal 4,5
double kontras(Color a, Color b) {
  final x = a.computeLuminance(), y = b.computeLuminance();
  return (max(x, y) + 0.05) / (min(x, y) + 0.05);
}

void main() {
  test('Warna teks cukup kontras', () {
    expect(kontras(Colors.white, AppColors.utama), greaterThanOrEqualTo(4.5));
    expect(kontras(AppColors.utama, AppColors.latar), greaterThanOrEqualTo(4.5));
    expect(kontras(AppColors.teksRedup, Colors.white), greaterThanOrEqualTo(4.5));
    expect(kontras(AppColors.teksRedup, AppColors.latar), greaterThanOrEqualTo(4.5));
    expect(kontras(AppColors.utamaTua, AppColors.persik), greaterThanOrEqualTo(4.5));
    expect(kontras(AppColors.bahaya, AppColors.bahayaLembut), greaterThanOrEqualTo(4.5));
    expect(kontras(AppColors.teksDiGelap, AppColors.gelap), greaterThanOrEqualTo(4.5));
    expect(kontras(AppColors.teksUtama, AppColors.aksen), greaterThanOrEqualTo(4.5));
    for (final status in ['menunggu', 'dicek', 'lunas', 'ditolak', 'gagal']) {
      final (latar, teks) = warnaStatus(status);
      expect(kontras(teks, latar), greaterThanOrEqualTo(4.5), reason: status);
    }
  });

  test('Kartu berlatar putih', () {
    expect(temaWarung().cardTheme.color, Colors.white);
  });

  testWidgets('Tombol setinggi minimal 48 dan terkunci saat sibuk', (tester) async {
    var ditekan = 0;
    Widget halaman(bool sibuk) => MaterialApp(
          theme: temaWarung(),
          home: Center(
            child: TombolUtama(teks: 'Bayar', sibuk: sibuk, onTekan: () => ditekan++),
          ),
        );
    await tester.pumpWidget(halaman(true));
    expect(tester.getSize(find.byType(TombolUtama)).height, greaterThanOrEqualTo(48));
    await tester.tap(find.byType(TombolUtama));
    expect(ditekan, 0);

    await tester.pumpWidget(halaman(false));
    await tester.tap(find.byType(TombolUtama));
    expect(ditekan, 1);
  });

  testWidgets('Keadaan kosong menampilkan jalan keluar', (tester) async {
    var ditekan = 0;
    await tester.pumpWidget(MaterialApp(
      theme: temaWarung(),
      home: Scaffold(
        body: KeadaanKosong(
          ikon: Icons.receipt_long,
          judul: 'Belum ada pesanan',
          pesan: 'Pesan menu dulu',
          tombol: 'Lihat Menu',
          onTekan: () => ditekan++,
        ),
      ),
    ));
    await tester.tap(find.text('Lihat Menu'));
    expect(ditekan, 1);
  });
}
