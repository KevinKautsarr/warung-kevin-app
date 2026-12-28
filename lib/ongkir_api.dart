import 'produk_api.dart';
import 'server.dart';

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

// Mengambil data RajaOngkir lewat PHP di server sehingga API key tidak ada di aplikasi
class OngkirApi {
  // Mencari kelurahan, kecamatan, atau kota tujuan
  static Future<List<Tujuan>> cariTujuan(String cari) async {
    final uri = Uri.parse('${ProdukApi.baseUrl}/tujuan.php')
        .replace(queryParameters: {'cari': cari});
    final List data = await panggilServer(() => ProdukApi.client.get(uri));
    return data.map((json) => Tujuan.fromJson(json)).toList();
  }

  // Menghitung ongkir, hasilnya sudah urut dari yang termurah
  static Future<List<Ongkir>> hitung(int idTujuan, int berat) async {
    final List data = await panggilServer(() => ProdukApi.client.post(
          Uri.parse('${ProdukApi.baseUrl}/ongkir.php'),
          body: {'tujuan': '$idTujuan', 'berat': '$berat'},
        ));
    return data.map((json) => Ongkir.fromJson(json)).toList();
  }
}
