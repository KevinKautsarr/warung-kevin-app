import 'package:flutter/material.dart';
import 'app_colors.dart';

// Isi tombol: ikon dan teks, atau lingkaran memuat saat sibuk
Widget _isiTombol(String teks, IconData? ikon, bool sibuk) => Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (sibuk)
          const SizedBox.square(
            dimension: 18,
            child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.teksRedup),
          )
        else if (ikon != null)
          Icon(ikon, size: 20),
        if (sibuk || ikon != null) const SizedBox(width: 8),
        Flexible(child: Text(teks, textAlign: TextAlign.center)),
      ],
    );

// Tombol utama, hanya satu di setiap layar
class TombolUtama extends StatelessWidget {
  final String teks;
  final IconData? ikon;
  final VoidCallback? onTekan;
  final bool sibuk;

  const TombolUtama({
    super.key,
    required this.teks,
    this.ikon,
    this.onTekan,
    this.sibuk = false,
  });

  @override
  Widget build(BuildContext context) => ElevatedButton(
        onPressed: sibuk ? null : onTekan,
        child: _isiTombol(teks, ikon, sibuk),
      );
}

// Tombol kedua dengan garis tepi
class TombolGaris extends StatelessWidget {
  final String teks;
  final IconData? ikon;
  final VoidCallback? onTekan;
  final bool sibuk;

  const TombolGaris({
    super.key,
    required this.teks,
    this.ikon,
    this.onTekan,
    this.sibuk = false,
  });

  @override
  Widget build(BuildContext context) => OutlinedButton(
        onPressed: sibuk ? null : onTekan,
        child: _isiTombol(teks, ikon, sibuk),
      );
}

// Tampilan saat data kosong atau gagal dimuat, lengkap dengan jalan keluarnya
class KeadaanKosong extends StatelessWidget {
  final IconData ikon;
  final String judul;
  final String pesan;
  final String? tombol;
  final VoidCallback? onTekan;

  const KeadaanKosong({
    super.key,
    required this.ikon,
    required this.judul,
    required this.pesan,
    this.tombol,
    this.onTekan,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(ikon, size: 64, color: AppColors.sekunder),
            const SizedBox(height: 16),
            Text(
              judul,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.sekunder,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              pesan,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.teksUtama),
            ),
            if (tombol != null) ...[
              const SizedBox(height: 16),
              TombolUtama(teks: tombol!, onTekan: onTekan),
            ],
          ],
        ),
      ),
    );
  }
}

// Kotak abu-abu pengganti isi selama data dimuat
class Kerangka extends StatelessWidget {
  final double tinggi;

  const Kerangka({super.key, required this.tinggi});

  @override
  Widget build(BuildContext context) => Container(
        height: tinggi,
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: const Color(0xFFE9E1D2),
          borderRadius: BorderRadius.circular(16),
        ),
      );
}

// Pasangan warna latar dan teks untuk status pesanan
(Color, Color) warnaStatus(String status) => switch (status) {
      'lunas' => (const Color(0xFFD9F2E1), const Color(0xFF14532D)),
      'dicek' => (const Color(0xFFDCEBF7), AppColors.sekunder),
      'ditolak' || 'gagal' => (const Color(0xFFFBE0DD), const Color(0xFF8C1D18)),
      _ => (const Color(0xFFFFE9B0), const Color(0xFF5C3D00)),
    };

// Lencana status, selalu ditulis dengan kata dan tidak hanya warna
class LencanaStatus extends StatelessWidget {
  final String status;
  final String label;

  const LencanaStatus({super.key, required this.status, required this.label});

  @override
  Widget build(BuildContext context) {
    final (latar, teks) = warnaStatus(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: latar,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(
        label,
        style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: teks),
      ),
    );
  }
}
