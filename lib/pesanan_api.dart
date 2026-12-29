import 'dart:convert';
import 'dart:typed_data';
import 'package:http/http.dart' as http;
import 'ongkir_api.dart';
import 'produk_api.dart';
import 'riwayat.dart';
import 'server.dart';
import 'sesi.dart';

// Pilihan cara membayar, nilai kode sama dengan kolom metode di tabel jual
enum MetodeBayar {
  midtrans('midtrans', 'Bayar Online (Midtrans)', 'GoPay, transfer bank, kartu, Alfamart, dll'),
  transfer('transfer', 'Transfer Manual', 'Upload foto bukti bayar'),
  tunai('tunai', 'Tunai', 'Bayar dengan uang, dikonfirmasi admin');

  final String kode;
  final String nama;
  final String keterangan;
  const MetodeBayar(this.kode, this.nama, this.keterangan);
}

class PesananApi {
  // Membuat pesanan, total akhirnya dihitung oleh server.
  // Permintaan dengan kunci yang sama tidak membuat pesanan baru
  static Future<Transaksi> buat({
    required List<ItemRiwayat> items,
    required Tujuan tujuan,
    required Ongkir ongkir,
    required MetodeBayar metode,
    required String kunci,
    int dibayar = 0,
  }) async {
    final json = await panggilServer(
      () => ProdukApi.client.post(
        Uri.parse('${ProdukApi.baseUrl}/pesan.php'),
        headers: Sesi.header,
        body: {
          'items': jsonEncode({for (final i in items) i.kode: i.jumlah}),
          'id_tujuan': '${tujuan.id}',
          'tujuan': tujuan.label,
          'kurir': ongkir.nama,
          'metode': metode.kode,
          'kunci': kunci,
          'dibayar': '$dibayar',
        },
      ),
      // Server perlu menghubungi RajaOngkir dan Midtrans dulu
      batasWaktu: const Duration(seconds: 45),
    );
    return Transaksi(
      id: json['order_id'] as String,
      waktu: DateTime.now(),
      items: items,
      total: (json['total'] as num).toInt(),
      ongkir: (json['ongkir'] as num).toInt(),
      kurir: ongkir.nama,
      tujuan: tujuan.label,
      uangDiterima: dibayar,
      kembalian: (json['kembali'] as num).toInt(),
      metode: metode.kode,
      status: json['status'] as String,
      linkBayar: json['link'] as String? ?? '',
    );
  }

  // Semua pesanan milik akun yang sedang masuk, terbaru di atas
  static Future<List<Transaksi>> riwayat() async {
    final List data = await panggilServer(() => ProdukApi.client
        .get(Uri.parse('${ProdukApi.baseUrl}/riwayat.php'), headers: Sesi.header));
    return [for (final json in data) Transaksi.fromJson(json)];
  }

  // Menanyakan status pesanan: menunggu, dicek, lunas, ditolak, atau gagal
  static Future<String> cekStatus(String orderId) async {
    final uri = Uri.parse('${ProdukApi.baseUrl}/status.php')
        .replace(queryParameters: {'order_id': orderId});
    final json = await panggilServer(() => ProdukApi.client.get(uri, headers: Sesi.header));
    return json['status'] as String;
  }

  // Mengirim foto bukti transfer
  static Future<String> kirimBukti(
      String orderId, Uint8List gambar, String namaFile) async {
    final json = await panggilServer(
      () async {
        final request = http.MultipartRequest(
            'POST', Uri.parse('${ProdukApi.baseUrl}/bukti.php'))
          ..headers.addAll(Sesi.header)
          ..fields['order_id'] = orderId
          ..files.add(http.MultipartFile.fromBytes('bukti', gambar,
              filename: namaFile));
        return http.Response.fromStream(await ProdukApi.client.send(request));
      },
      batasWaktu: const Duration(seconds: 45),
    );
    return json['status'] as String;
  }
}
