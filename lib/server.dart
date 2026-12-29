import 'dart:convert';
import 'package:http/http.dart' as http;
import 'main.dart';
import 'sesi.dart';

// Pesan kesalahan dari server yang aman ditampilkan ke pengguna
class ServerGagal implements Exception {
  final String pesan;
  // Kode HTTP, 0 jika server tidak bisa dihubungi
  final int kode;
  const ServerGagal(this.pesan, [this.kode = 0]);
}

// Token sudah tidak berlaku. Halaman Masuk dibuka otomatis, jadi pesannya tidak perlu ditampilkan lagi
class SesiHabis extends ServerGagal {
  const SesiHabis(String pesan) : super(pesan, 401);
}

// Mengirim permintaan ke server lalu mengembalikan isi JSON jawabannya
Future<dynamic> panggilServer(
  Future<http.Response> Function() kirim, {
  Duration batasWaktu = const Duration(seconds: 20),
}) async {
  try {
    final response = await kirim().timeout(batasWaktu);
    final isi = jsonDecode(response.body);
    if (response.statusCode == 200) return isi;
    final pesan = isi['message'] as String;
    if (response.statusCode == 401 && Sesi.token != null) {
      await Sesi.hapus();
      keHalamanMasuk(pesan: pesan);
      throw SesiHabis(pesan);
    }
    throw ServerGagal(pesan, response.statusCode);
  } on ServerGagal {
    rethrow;
  } catch (_) {
    throw const ServerGagal('Tidak dapat terhubung ke server, periksa internet Anda');
  }
}
