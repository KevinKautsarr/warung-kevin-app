import 'produk_api.dart';
import 'server.dart';
import 'sesi.dart';

// Data akun pembeli yang sedang masuk
class Profil {
  final String userId;
  final String nama;
  final String noHp;
  final String alamat;
  // Bernilai false untuk akun Google yang belum membuat password
  final bool punyaPassword;

  const Profil({
    required this.userId,
    required this.nama,
    required this.noHp,
    required this.alamat,
    this.punyaPassword = true,
  });

  // Akun Google baru belum punya nomor HP dan alamat
  bool get lengkap => noHp.isNotEmpty && alamat.isNotEmpty;

  factory Profil.fromJson(Map<String, dynamic> json) => Profil(
        userId: json['user_id'] as String? ?? '',
        nama: json['nama'] as String? ?? '',
        noHp: json['no_hp'] as String? ?? '',
        alamat: json['alamat'] as String? ?? '',
        punyaPassword: json['punya_password'] as bool? ?? true,
      );
}

// Register, login, dan profil lewat REST API PHP
class AkunApi {
  static Future<dynamic> _kirim(String file, Map<String, String> isi) =>
      panggilServer(() => ProdukApi.client.post(
            Uri.parse('${ProdukApi.baseUrl}/$file'),
            headers: Sesi.header,
            body: isi,
          ));

  static Future<void> daftar(Profil profil, String password) async {
    final json = await _kirim('daftar.php', {
      'nama': profil.nama,
      'no_hp': profil.noHp,
      'alamat': profil.alamat,
      'user_id': profil.userId,
      'password': password,
    });
    await Sesi.simpan(json['token'] as String, json['nama'] as String);
  }

  static Future<void> masuk(String userId, String password) async {
    final json = await _kirim('masuk.php', {'user_id': userId, 'password': password});
    await Sesi.simpan(json['token'] as String, json['nama'] as String);
  }

  // Mengembalikan true jika nomor HP dan alamat akun sudah lengkap
  static Future<bool> masukGoogle(String idToken) async {
    final json = await _kirim('google.php', {'id_token': idToken});
    await Sesi.simpan(json['token'] as String, json['nama'] as String);
    return json['lengkap'] as bool;
  }

  // Tetap keluar dari aplikasi walaupun server tidak bisa dihubungi
  static Future<void> keluar() async {
    final header = Sesi.header;
    await Sesi.hapus();
    try {
      await panggilServer(() => ProdukApi.client
          .post(Uri.parse('${ProdukApi.baseUrl}/keluar.php'), headers: header));
    } on ServerGagal {
      // Token di server akan kedaluwarsa sendiri
    }
  }

  static Future<Profil> profil() async => Profil.fromJson(await panggilServer(() =>
      ProdukApi.client
          .get(Uri.parse('${ProdukApi.baseUrl}/profil.php'), headers: Sesi.header)));

  static Future<void> ubah(Profil profil,
      {String passwordLama = '', String passwordBaru = ''}) async {
    await _kirim('profil.php', {
      'nama': profil.nama,
      'no_hp': profil.noHp,
      'alamat': profil.alamat,
      'user_id': profil.userId,
      'password_lama': passwordLama,
      'password_baru': passwordBaru,
    });
    await Sesi.gantiNama(profil.nama);
  }
}

// Spasi dan tanda hubung di nomor HP dibuang sebelum dikirim
String rapikanNoHp(String nomor) => nomor.replaceAll(RegExp(r'[\s-]'), '');

// Pemeriksaan isian, aturannya sama dengan periksaAkun() di server
String? periksaNama(String nilai) =>
    nilai.trim().isEmpty ? 'Nama wajib diisi' : null;

String? periksaNoHp(String nilai) =>
    RegExp(r'^\+?\d{10,14}$').hasMatch(rapikanNoHp(nilai))
        ? null
        : 'Nomor HP harus 10 sampai 14 angka';

String? periksaAlamat(String nilai) =>
    nilai.trim().length < 5 ? 'Alamat wajib diisi, minimal 5 karakter' : null;

String? periksaUsername(String nilai) =>
    RegExp(r'^[A-Za-z0-9_]{4,30}$').hasMatch(nilai.trim())
        ? null
        : 'Username 4 sampai 30 huruf, angka, atau garis bawah';

String? periksaPassword(String nilai) =>
    nilai.length < 8 ? 'Password minimal 8 karakter' : null;
