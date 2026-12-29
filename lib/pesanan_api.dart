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
  tunai('tunai', 'Tunai', 'Bayar langsung dengan uang');

  final String kode;
  final String nama;
  final String keterangan;
  const MetodeBayar(this.kode, this.nama, this.keterangan);
}

// Pesanan yang sudah tercatat di server
class PesananBaru {
  final String orderId;
  final int total;
  final int ongkir;
  // Alamat halaman pembayaran Midtrans, kosong untuk transfer manual
  final String link;

  const PesananBaru({
    required this.orderId,
    required this.total,
    required this.ongkir,
    required this.link,
  });
}

class PesananApi {
  // Membuat pesanan, total akhirnya dihitung oleh server
  static Future<PesananBaru> buat({
    required List<ItemRiwayat> items,
    required Tujuan tujuan,
    required Ongkir ongkir,
    required String pembeli,
    required MetodeBayar metode,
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
          'pembeli': pembeli,
          'metode': metode.kode,
        },
      ),
      // Server perlu menghubungi RajaOngkir dan Midtrans dulu
      batasWaktu: const Duration(seconds: 45),
    );
    return PesananBaru(
      orderId: json['order_id'] as String,
      total: (json['total'] as num).toInt(),
      ongkir: (json['ongkir'] as num).toInt(),
      link: json['link'] as String? ?? '',
    );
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
