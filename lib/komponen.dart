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

// Kolom isian dengan ikon, pemeriksaan, dan tombol mata untuk password
class KolomIsian extends StatefulWidget {
  final TextEditingController controller;
  final String label;
  final IconData ikon;
  final String? Function(String nilai)? periksa;
  // Kesalahan dari server untuk kolom ini, hilang saat isian diubah
  final String? kesalahan;
  final VoidCallback? onUbah;
  final VoidCallback? onSelesai;
  final String? bantuan;
  final bool sandi;
  final int baris;
  final TextInputType? keyboard;
  final Iterable<String>? isiOtomatis;

  const KolomIsian({
    super.key,
    required this.controller,
    required this.label,
    required this.ikon,
    this.periksa,
    this.kesalahan,
    this.onUbah,
    this.onSelesai,
    this.bantuan,
    this.sandi = false,
    this.baris = 1,
    this.keyboard,
    this.isiOtomatis,
  });

  @override
  State<KolomIsian> createState() => _KolomIsianState();
}

class _KolomIsianState extends State<KolomIsian> {
  bool _tersembunyi = true;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: widget.controller,
        obscureText: widget.sandi && _tersembunyi,
        minLines: 1,
        maxLines: widget.baris,
        keyboardType: widget.keyboard,
        autofillHints: widget.isiOtomatis,
        textInputAction:
            widget.onSelesai == null ? TextInputAction.next : TextInputAction.done,
        onFieldSubmitted: (_) => widget.onSelesai?.call(),
        onChanged: (_) => widget.onUbah?.call(),
        validator: (nilai) => widget.periksa?.call(nilai ?? ''),
        autovalidateMode: AutovalidateMode.onUserInteractionIfError,
        forceErrorText: widget.kesalahan,
        decoration: InputDecoration(
          labelText: widget.label,
          helperText: widget.bantuan,
          prefixIcon: Icon(widget.ikon),
          suffixIcon: widget.sandi
              ? IconButton(
                  tooltip: _tersembunyi ? 'Tampilkan password' : 'Sembunyikan password',
                  icon: Icon(_tersembunyi ? Icons.visibility_off : Icons.visibility),
                  onPressed: () => setState(() => _tersembunyi = !_tersembunyi),
                )
              : null,
        ),
      ),
    );
  }
}

// Memeriksa semua isian, jika ada yang salah layar digulir ke kolom pertama yang salah
bool periksaForm(GlobalKey<FormState> form) {
  final salah = form.currentState!.validateGranularly();
  if (salah.isEmpty) return true;
  Scrollable.ensureVisible(
    salah.first.context,
    alignment: 0.1,
    duration: const Duration(milliseconds: 200),
  );
  return false;
}

// Kotak pesan kesalahan yang tidak terikat ke satu kolom
class KotakPesan extends StatelessWidget {
  final String pesan;

  // Menentukan warnanya, sama dengan warna status pesanan
  final String status;

  const KotakPesan(this.pesan, {super.key, this.status = 'gagal'});

  @override
  Widget build(BuildContext context) {
    final (latar, teks) = warnaStatus(status);
    return Semantics(
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.all(12),
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          color: latar,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(pesan, style: TextStyle(color: teks)),
      ),
    );
  }
}

// Judul kecil untuk setiap bagian halaman
class JudulBagian extends StatelessWidget {
  final String teks;

  const JudulBagian(this.teks, {super.key});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(
          teks,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: AppColors.sekunder,
          ),
        ),
      );
}

// Pilihan yang sudah dipilih, ditampilkan satu baris dengan tombol Ubah
class BarisTerpilih extends StatelessWidget {
  final IconData ikon;
  final String judul;
  final String? keterangan;
  final String namaTombol;
  final VoidCallback onUbah;

  const BarisTerpilih({
    super.key,
    required this.ikon,
    required this.judul,
    this.keterangan,
    required this.namaTombol,
    required this.onUbah,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(ikon, color: AppColors.sekunder),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(judul, style: const TextStyle(fontWeight: FontWeight.bold)),
              if (keterangan != null) Text(keterangan!),
            ],
          ),
        ),
        TextButton(
          onPressed: onUbah,
          child: Text('Ubah', semanticsLabel: namaTombol),
        ),
      ],
    );
  }
}

// Kartu putih pembungkus isi halaman
class KartuPutih extends StatelessWidget {
  final Widget child;

  const KartuPutih({super.key, required this.child});

  @override
  Widget build(BuildContext context) => Card(
        margin: const EdgeInsets.only(bottom: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(padding: const EdgeInsets.all(16), child: child),
      );
}

// Dialog pertanyaan, mengembalikan true jika tombol setuju ditekan
Future<bool> tanya(
  BuildContext context, {
  required String judul,
  required String pesan,
  required String tombol,
}) async {
  final jawaban = await showDialog<bool>(
    context: context,
    builder: (dialog) => AlertDialog(
      title: Text(judul),
      content: Text(pesan),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialog, false),
          child: const Text('Batal'),
        ),
        ElevatedButton(
          onPressed: () => Navigator.pop(dialog, true),
          child: Text(tombol),
        ),
      ],
    ),
  );
  return jawaban ?? false;
}
