import 'package:shared_preferences/shared_preferences.dart';

// Menyimpan token login dan nama pembeli, password tidak pernah disimpan di HP
class Sesi {
  static String? token;
  static String nama = '';

  static Map<String, String> get header =>
      token == null ? {} : {'Authorization': 'Bearer $token'};

  static Future<void> muat() async {
    final prefs = await SharedPreferences.getInstance();
    // Data dari versi UTS dihapus karena akun dan riwayat sekarang ada di server
    for (final kunci in ['username', 'password', 'isLoggedIn', 'riwayat']) {
      await prefs.remove(kunci);
    }
    token = prefs.getString('token');
    nama = prefs.getString('nama') ?? '';
  }

  static Future<void> simpan(String tokenBaru, String namaBaru) async {
    token = tokenBaru;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('token', tokenBaru);
    await gantiNama(namaBaru);
  }

  static Future<void> gantiNama(String namaBaru) async {
    nama = namaBaru;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('nama', namaBaru);
  }

  static Future<void> hapus() async {
    token = null;
    nama = '';
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('token');
    await prefs.remove('nama');
  }
}
