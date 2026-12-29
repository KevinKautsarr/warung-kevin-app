import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:warung_kevin/nota_pdf.dart';
import 'package:warung_kevin/riwayat.dart';
import 'package:warung_kevin/status_pesanan_page.dart';
import 'package:warung_kevin/tema.dart';

Transaksi buatTransaksi({int menu = 1, String nama = 'Nila Bakar Kecap', String status = 'lunas'}) =>
    Transaksi(
      id: 'WK-20261229-ABC123',
      waktu: DateTime(2026, 12, 29, 13),
      items: [for (var i = 0; i < menu; i++) ItemRiwayat(nama: nama, harga: 25000, jumlah: 2)],
      total: menu * 50000 + 9000,
      ongkir: 9000,
      kurir: 'JNE REG',
      tujuan: 'Mranggen, Demak',
      uangDiterima: menu * 50000 + 10000,
      kembalian: 1000,
      metode: 'tunai',
      status: status,
    );

void main() {
  test('Nota berupa file PDF', () async {
    final isi = await buatNota(buatTransaksi(), 'Kevin');
    expect(latin1.decode(isi.sublist(0, 4)), '%PDF');
  });

  test('Nota panjang, nama panjang, dan emoji tidak membuat gagal', () async {
    final pendek = await buatNota(buatTransaksi(), 'Kevin');
    final panjang = await buatNota(buatTransaksi(menu: 30, nama: 'Ikan ${'x' * 45} 🐟'), "O'Neil 🐟 ${'n' * 50}");
    expect(panjang.length, greaterThan(pendek.length));
  });

  testWidgets('Cetak Nota hanya tampil untuk pesanan lunas', (tester) async {
    tester.view.physicalSize = const Size(360, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    for (final (status, jumlah) in [('lunas', findsOneWidget), ('menunggu', findsNothing)]) {
      await tester.pumpWidget(MaterialApp(
        key: ValueKey(status),
        theme: temaWarung(),
        home: StatusPesananPage(transaksi: buatTransaksi(status: status)),
      ));
      await tester.pump();
      expect(find.text('Cetak Nota'), jumlah);
    }
  });
}
