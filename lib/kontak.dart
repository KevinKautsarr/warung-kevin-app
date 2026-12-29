import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import 'app_colors.dart';
import 'komponen.dart';
import 'produk_api.dart';
import 'server.dart';
import 'sesi.dart';

// Nomor HP dan rekening warung, diisi admin di server
class Kontak {
  final String nomor;
  final String rekening;

  const Kontak({required this.nomor, required this.rekening});

  // Contoh 6281234567890 ditampilkan +62 812-3456-7890
  String get nomorRapi => '+${nomor.replaceFirstMapped(
        RegExp(r'^(62)(\d{3})(\d{4})(\d+)$'),
        (m) => '${m[1]} ${m[2]}-${m[3]}-${m[4]}',
      )}';

  static Kontak? _tersimpan;
  static void lupakan() => _tersimpan = null;

  static Future<Kontak> muat() async {
    if (_tersimpan != null) return _tersimpan!;
    final json = await panggilServer(() => ProdukApi.client
        .get(Uri.parse('${ProdukApi.baseUrl}/kontak.php'), headers: Sesi.header));
    return _tersimpan = Kontak(
      nomor: json['nomor'] as String,
      rekening: json['rekening'] as String,
    );
  }
}

Uri uriTelepon(String nomor) => Uri(scheme: 'tel', path: '+$nomor');

Uri uriWhatsapp(String nomor, String pesan) =>
    Uri.parse('https://wa.me/$nomor?text=${Uri.encodeComponent(pesan)}');

Uri uriSms(String nomor, String pesan) =>
    Uri.parse('sms:+$nomor?body=${Uri.encodeComponent(pesan)}');

// Membuka aplikasi lain, false jika tidak ada aplikasi yang bisa membukanya
Future<bool> bukaKontak(Uri uri) async {
  try {
    return await launchUrl(uri, mode: LaunchMode.externalApplication);
  } catch (_) {
    return false;
  }
}

// Membuka aplikasi lain dan memberi tahu pengguna jika gagal
Future<void> bukaAtauBeriTahu(BuildContext context, Uri uri, String aplikasi) async {
  final berhasil = await bukaKontak(uri);
  if (berhasil || !context.mounted) return;
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text('$aplikasi tidak bisa dibuka di perangkat ini')));
}

// Teks yang bisa disalin dengan sekali ketuk
class TeksSalin extends StatelessWidget {
  final String teks;
  final String disalin;
  final String nama;

  const TeksSalin({
    super.key,
    required this.teks,
    required this.disalin,
    required this.nama,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Flexible(
          child: Text(
            teks,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.sekunder,
            ),
          ),
        ),
        IconButton(
          tooltip: 'Salin $nama',
          icon: const Icon(Icons.copy, color: AppColors.sekunder),
          onPressed: () async {
            await Clipboard.setData(ClipboardData(text: disalin));
            if (!context.mounted) return;
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(SnackBar(content: Text('Teks $nama sudah disalin')));
          },
        ),
      ],
    );
  }
}

// Memuat kontak dari server, lengkap dengan keadaan memuat dan gagal
class MuatKontak extends StatefulWidget {
  final Widget Function(Kontak kontak) isi;

  const MuatKontak({super.key, required this.isi});

  @override
  State<MuatKontak> createState() => _MuatKontakState();
}

class _MuatKontakState extends State<MuatKontak> {
  Kontak? _kontak;
  String? _gagal;

  @override
  void initState() {
    super.initState();
    _muat();
  }

  Future<void> _muat() async {
    if (_gagal != null) setState(() => _gagal = null);
    try {
      final kontak = await Kontak.muat();
      if (mounted) setState(() => _kontak = kontak);
    } on ServerGagal catch (e) {
      if (mounted) setState(() => _gagal = e.pesan);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_kontak != null) return widget.isi(_kontak!);
    if (_gagal == null) return const Kerangka(tinggi: 80);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(_gagal!, textAlign: TextAlign.center),
        TextButton(onPressed: _muat, child: const Text('Coba Lagi')),
      ],
    );
  }
}

// Kerangka halaman kontak: kartu di tengah atas dengan lebar terbatas
class HalamanKontak extends StatelessWidget {
  final String judul;
  final Widget Function(Kontak kontak) isi;

  const HalamanKontak({super.key, required this.judul, required this.isi});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(judul)),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              KartuPutih(
                child: MuatKontak(
                  isi: (kontak) => kontak.nomor.isEmpty
                      ? const KeadaanKosong(
                          ikon: Icons.phone_disabled,
                          judul: 'Kontak belum tersedia',
                          pesan: 'Nomor warung belum diisi oleh admin.',
                        )
                      : isi(kontak),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
