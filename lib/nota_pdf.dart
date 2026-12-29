import 'dart:typed_data';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'product.dart';
import 'riwayat.dart';

// Huruf bawaan PDF hanya mengenal huruf Latin, jadi emoji diganti tanda tanya
String _aman(String teks) =>
    String.fromCharCodes(teks.runes.map((kode) => kode < 256 ? kode : 63));

pw.Widget _baris(String kiri, String kanan, {bool tebal = false}) {
  final gaya = pw.TextStyle(fontWeight: tebal ? pw.FontWeight.bold : null);
  return pw.Row(
    crossAxisAlignment: pw.CrossAxisAlignment.start,
    children: [
      pw.Expanded(child: pw.Text(_aman(kiri), style: gaya)),
      pw.SizedBox(width: 8),
      pw.Text(_aman(kanan), style: gaya),
    ],
  );
}

// Menyusun nota selebar kertas struk 80 mm, panjangnya mengikuti isi
Future<Uint8List> buatNota(Transaksi t, String namaPembeli) {
  final dokumen = pw.Document(title: 'Nota ${t.id}', author: 'Warung Kevin');
  dokumen.addPage(pw.Page(
    pageFormat: PdfPageFormat.roll80,
    theme: pw.ThemeData(defaultTextStyle: const pw.TextStyle(fontSize: 9)),
    build: (_) => pw.Column(
      mainAxisSize: pw.MainAxisSize.min,
      crossAxisAlignment: pw.CrossAxisAlignment.stretch,
      children: [
        pw.Text('Warung Kevin',
            textAlign: pw.TextAlign.center,
            style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold)),
        pw.Text('Bandungrejo, Mranggen, Demak', textAlign: pw.TextAlign.center),
        pw.Divider(),
        pw.Text('No. ${_aman(t.id)}'),
        pw.Text(formatTanggal(t.waktu)),
        pw.Text('Pembeli: ${_aman(namaPembeli)}'),
        if (t.tujuan.isNotEmpty) pw.Text('Tujuan: ${_aman(t.tujuan)}'),
        if (t.kurir.isNotEmpty) pw.Text('Kurir: ${_aman(t.kurir)}'),
        pw.Divider(),
        for (final item in t.items) ...[
          pw.Text(_aman(item.nama)),
          _baris('  ${item.jumlah} x ${formatRupiah(item.harga)}', formatRupiah(item.subtotal)),
        ],
        pw.Divider(),
        _baris('Ongkir', formatRupiah(t.ongkir)),
        _baris('Total', formatRupiah(t.total), tebal: true),
        if (t.tunai) ...[
          _baris('Dibayar', formatRupiah(t.uangDiterima)),
          _baris('Kembali', formatRupiah(t.kembalian)),
        ],
        pw.Divider(),
        _baris('Metode', '${t.metode[0].toUpperCase()}${t.metode.substring(1)}'),
        _baris('Status', t.labelStatus),
        pw.SizedBox(height: 8),
        pw.Text('Terima kasih!', textAlign: pw.TextAlign.center),
      ],
    ),
  ));
  return dokumen.save();
}

// Membuka dialog cetak Android, dari sana nota juga bisa disimpan sebagai PDF
Future<void> cetakNota(Transaksi t, String namaPembeli) => Printing.layoutPdf(
      name: 'Nota_${t.id}',
      format: PdfPageFormat.roll80,
      onLayout: (_) => buatNota(t, namaPembeli),
    );
