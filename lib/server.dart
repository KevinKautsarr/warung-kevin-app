import 'dart:convert';
import 'package:http/http.dart' as http;

// Pesan kesalahan dari server yang aman ditampilkan ke pengguna
class ServerGagal implements Exception {
  final String pesan;
  const ServerGagal(this.pesan);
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
    throw ServerGagal(isi['message'] as String);
  } on ServerGagal {
    rethrow;
  } catch (_) {
    throw const ServerGagal('Tidak dapat terhubung ke server');
  }
}
