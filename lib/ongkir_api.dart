import 'dart:convert';
import 'package:http/http.dart' as http;
import 'produk_api.dart';

// Lokasi tujuan pengiriman hasil pencarian RajaOngkir
class Tujuan {
  final int id;
  final String label;

  const Tujuan({required this.id, required this.label});

  factory Tujuan.fromJson(Map<String, dynamic> json) => Tujuan(
        id: (json['id'] as num).toInt(),
        label: json['label'] as String? ?? '',
      );
}

// Satu pilihan layanan kurir beserta biayanya
class Ongkir {
  final String kurir;
  final String layanan;
  final int biaya;
  final String estimasi;

  const Ongkir({
    required this.kurir,
    required this.layanan,
    required this.biaya,
    required this.estimasi,
  });

  String get nama => '$kurir $layanan';

  factory Ongkir.fromJson(Map<String, dynamic> json) => Ongkir(
        kurir: json['kurir'] as String? ?? '',
        layanan: json['layanan'] as String? ?? '',
        biaya: (json['biaya'] as num).toInt(),
        estimasi: json['estimasi'] as String? ?? '',
      );
}

// Pesan kesalahan dari server yang aman ditampilkan ke pengguna
class OngkirGagal implements Exception {
  final String pesan;
  const OngkirGagal(this.pesan);
}

// Mengambil data RajaOngkir lewat PHP di server sehingga API key tidak ada di aplikasi
class OngkirApi {
  static const Duration _batasWaktu = Duration(seconds: 20);

  // Mencari kelurahan, kecamatan, atau kota tujuan
  static Future<List<Tujuan>> cariTujuan(String cari) async {
    final uri = Uri.parse('${ProdukApi.baseUrl}/tujuan.php')
        .replace(queryParameters: {'cari': cari});
    final data = await _ambil(() => ProdukApi.client.get(uri));
    return data.map((json) => Tujuan.fromJson(json)).toList();
  }

  // Menghitung ongkir, hasilnya sudah urut dari yang termurah
  static Future<List<Ongkir>> hitung(int idTujuan, int berat) async {
    final data = await _ambil(() => ProdukApi.client.post(
          Uri.parse('${ProdukApi.baseUrl}/ongkir.php'),
          body: {'tujuan': '$idTujuan', 'berat': '$berat'},
        ));
    return data.map((json) => Ongkir.fromJson(json)).toList();
  }

  static Future<List> _ambil(Future<http.Response> Function() kirim) async {
    try {
      final response = await kirim().timeout(_batasWaktu);
      final isi = jsonDecode(response.body);
      if (response.statusCode == 200) return isi as List;
      throw OngkirGagal(isi['message'] as String);
    } on OngkirGagal {
      rethrow;
    } catch (_) {
      throw const OngkirGagal('Tidak dapat terhubung ke server');
    }
  }
}
