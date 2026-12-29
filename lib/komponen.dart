import 'package:flutter/material.dart';
import 'app_colors.dart';
import 'tema.dart';

// Isi tombol: ikon dan teks, atau lingkaran memuat saat sibuk
Widget _isiTombol(String teks, Widget? ikon, bool sibuk) => Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (sibuk)
          const SizedBox.square(
            dimension: 18,
            child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.teksRedup),
          )
        else
          ?ikon,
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
        child: _isiTombol(teks, ikon == null ? null : Icon(ikon, size: 20), sibuk),
      );
}

// Tombol kedua dengan garis tepi
class TombolGaris extends StatelessWidget {
  final String teks;
  final IconData? ikon;
  // Pengganti ikon, misalnya logo Google
  final Widget? gambar;
  final VoidCallback? onTekan;
  final bool sibuk;

  const TombolGaris({
    super.key,
    required this.teks,
    this.ikon,
    this.gambar,
    this.onTekan,
    this.sibuk = false,
  });

  @override
  Widget build(BuildContext context) => OutlinedButton(
        onPressed: sibuk ? null : onTekan,
        child: _isiTombol(teks, ikon == null ? gambar : Icon(ikon, size: 20), sibuk),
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
            IkonBulat(ikon, ukuran: 104),
            const SizedBox(height: 20),
            Text(
              judul,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              pesan,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.teksRedup),
            ),
            if (tombol != null) ...[
              const SizedBox(height: 20),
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
          color: const Color(0xFFE9E6ED),
          borderRadius: BorderRadius.circular(24),
        ),
      );
}

// Pasangan warna latar dan teks untuk status pesanan
(Color, Color) warnaStatus(String status) => switch (status) {
      'lunas' => (const Color(0xFFD9F2E1), const Color(0xFF14532D)),
      'dicek' => (const Color(0xFFDDEBFA), const Color(0xFF123F6B)),
      'ditolak' || 'gagal' => (const Color(0xFFFBE0DD), const Color(0xFF8C1D18)),
      _ => (const Color(0xFFFFE9B0), const Color(0xFF5C3D00)),
    };

IconData ikonStatus(String status) => switch (status) {
      'lunas' => Icons.check_rounded,
      'dicek' => Icons.manage_search_rounded,
      'ditolak' || 'gagal' => Icons.close_rounded,
      _ => Icons.schedule_rounded,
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
                  icon: Icon(_tersembunyi ? Icons.visibility_off_outlined : Icons.visibility_outlined),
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
  final double jarakBawah;

  const KotakPesan(this.pesan, {super.key, this.status = 'gagal', this.jarakBawah = 16});

  @override
  Widget build(BuildContext context) {
    final (latar, teks) = warnaStatus(status);
    return Semantics(
      liveRegion: true,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        margin: EdgeInsets.only(bottom: jarakBawah),
        decoration: BoxDecoration(
          color: latar,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Text(pesan, style: TextStyle(color: teks)),
      ),
    );
  }
}

// Judul untuk setiap bagian halaman
class JudulBagian extends StatelessWidget {
  final String teks;

  const JudulBagian(this.teks, {super.key});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Text(teks, style: Theme.of(context).textTheme.titleMedium),
      );
}

// Ikon di dalam lingkaran lembut
class IkonBulat extends StatelessWidget {
  final IconData ikon;
  final double ukuran;
  final Color latar;
  final Color warna;

  const IkonBulat(
    this.ikon, {
    super.key,
    this.ukuran = 44,
    this.latar = AppColors.utamaLembut,
    this.warna = AppColors.utama,
  });

  @override
  Widget build(BuildContext context) => CircleAvatar(
        radius: ukuran / 2,
        backgroundColor: latar,
        child: Icon(ikon, size: ukuran / 2, color: warna),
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
        IkonBulat(ikon),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(judul, style: const TextStyle(fontWeight: FontWeight.w700)),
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

// Satu pilihan dalam RadioGroup, yang dipilih diberi warna
class KotakPilihan<T> extends StatelessWidget {
  final T nilai;
  final bool terpilih;
  final String judul;
  final String keterangan;
  final String? kanan;

  const KotakPilihan({
    super.key,
    required this.nilai,
    required this.terpilih,
    required this.judul,
    required this.keterangan,
    this.kanan,
  });

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: RadioListTile<T>(
          value: nilai,
          contentPadding: const EdgeInsets.fromLTRB(4, 2, 14, 2),
          tileColor: terpilih ? AppColors.utamaLembut : null,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: BorderSide(color: terpilih ? AppColors.utama : AppColors.garis),
          ),
          title: Text(judul, style: const TextStyle(fontWeight: FontWeight.w700)),
          subtitle: Text(keterangan),
          secondary: kanan == null
              ? null
              : Text(kanan!, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
        ),
      );
}

// Kartu putih pembungkus isi halaman
class KartuPutih extends StatelessWidget {
  final Widget child;

  const KartuPutih({super.key, required this.child});

  @override
  Widget build(BuildContext context) => Card(
        margin: const EdgeInsets.only(bottom: 12),
        child: Padding(padding: const EdgeInsets.all(20), child: child),
      );
}

// Membatasi lebar isi agar tetap rapi di layar lebar
class IsiTengah extends StatelessWidget {
  final Widget child;

  const IsiTengah({super.key, required this.child});

  @override
  Widget build(BuildContext context) => Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: child,
        ),
      );
}

// Jarak isi halaman dari tepi, bagian bawahnya bebas dari menu dan bar HP
EdgeInsets jarakHalaman(BuildContext context) =>
    EdgeInsets.fromLTRB(16, 8, 16, 16 + MediaQuery.paddingOf(context).bottom);

// Lembar putih di bawah layar untuk tindakan utama halaman
class BarBawah extends StatelessWidget {
  final Widget child;

  const BarBawah({super.key, required this.child});

  @override
  Widget build(BuildContext context) => DecoratedBox(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          boxShadow: bayangan,
        ),
        child: SafeArea(
          top: false,
          child: Align(
            heightFactor: 1,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
                child: child,
              ),
            ),
          ),
        ),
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
