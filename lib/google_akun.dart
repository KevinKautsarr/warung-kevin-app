import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'produk_api.dart';
import 'server.dart';

// Meminta bukti login (id token) dari akun Google di HP
class GoogleAkun {
  static Future<void>? _persiapan;

  // Client ID diambil dari server, cukup satu kali selama aplikasi terbuka
  static Future<void> siapkan() async {
    try {
      await (_persiapan ??= _siapkan());
    } catch (_) {
      // Supaya bisa dicoba lagi, misalnya setelah internet kembali
      _persiapan = null;
      rethrow;
    }
  }

  static Future<void> _siapkan() async {
    final json = await panggilServer(
        () => ProdukApi.client.get(Uri.parse('${ProdukApi.baseUrl}/google.php')));
    final id = json['client_id'] as String;
    if (id.isEmpty) throw const ServerGagal('Login Google belum diatur di server');
    await GoogleSignIn.instance.initialize(
      clientId: kIsWeb ? id : null,
      serverClientId: kIsWeb ? null : id,
    );
  }

  // Bernilai null jika pengguna membatalkan. Bisa diganti saat tes
  static Future<String?> Function() mintaIdToken = _mintaIdToken;

  static Future<String?> _mintaIdToken() async {
    await siapkan();
    try {
      final akun = await GoogleSignIn.instance.authenticate();
      return akun.authentication.idToken;
    } on GoogleSignInException catch (e) {
      debugPrint('Login Google: ${e.code.name} ${e.description}');
      if (e.code == GoogleSignInExceptionCode.canceled) return null;
      throw const ServerGagal('Login Google tidak bisa dibuka di perangkat ini');
    }
  }
}
