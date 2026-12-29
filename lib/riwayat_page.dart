import 'package:flutter/material.dart';
import 'app_colors.dart';
import 'komponen.dart';
import 'pesanan_api.dart';
import 'product.dart';
import 'riwayat.dart';
import 'server.dart';
import 'status_pesanan_page.dart';

// Halaman riwayat pesanan milik akun yang sedang masuk
class RiwayatPage extends StatefulWidget {
  // Dipakai saat riwayat dibuka dari menu bawah, bukan sebagai halaman baru
  final VoidCallback? onLihatMenu;

  const RiwayatPage({super.key, this.onLihatMenu});

  @override
  State<RiwayatPage> createState() => _RiwayatPageState();
}

class _RiwayatPageState extends State<RiwayatPage> {
  // Bernilai null selama riwayat belum selesai dimuat
  List<Transaksi>? _daftar;
  String? _gagal;

  @override
  void initState() {
    super.initState();
    _muat();
  }

  Future<void> _muat() async {
    if (_gagal != null) setState(() => _gagal = null);
    try {
      final daftar = await PesananApi.riwayat();
      if (mounted) setState(() => _daftar = daftar);
    } on SesiHabis {
      return;
    } on ServerGagal catch (e) {
      if (!mounted) return;
      if (_daftar == null) {
        setState(() => _gagal = e.pesan);
      } else {
        // Daftar lama tetap tampil, cukup beri tahu
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.pesan)));
      }
    }
  }

  Future<void> _buka(Transaksi transaksi) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => StatusPesananPage(transaksi: transaksi)),
    );
    if (mounted) _muat();
  }

  // Jumlah pesanan dan total belanja, hanya pesanan lunas yang dihitung
  Widget _ringkasan(List<Transaksi> daftar) {
    final belanja = daftar
        .where((t) => t.status == 'lunas')
        .fold<int>(0, (jumlah, t) => jumlah + t.total);

    Widget angka(String label, String nilai) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: const TextStyle(color: AppColors.teksDiGelap)),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                nilai,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(color: Colors.white),
              ),
            ),
          ],
        );

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 18),
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: AppColors.gelap,
        borderRadius: BorderRadius.circular(28),
      ),
      child: Row(
        children: [
          Expanded(flex: 2, child: angka('Pesanan', '${daftar.length}')),
          const SizedBox(width: 16),
          Expanded(flex: 3, child: angka('Belanja lunas', formatRupiah(belanja))),
        ],
      ),
    );
  }

  Widget _kartu(Transaksi transaksi) {
    final (latar, warna) = warnaStatus(transaksi.status);
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => _buka(transaksi),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              IkonBulat(ikonStatus(transaksi.status), ukuran: 48, latar: latar, warna: warna),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      [for (final i in transaksi.items) '${i.jumlah} x ${i.nama}'].join(', '),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      formatTanggal(transaksi.waktu),
                      style: const TextStyle(color: AppColors.teksRedup),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 12,
                      runSpacing: 8,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          formatRupiah(transaksi.total),
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                        ),
                        LencanaStatus(status: transaksi.status, label: transaksi.labelStatus),
                      ],
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded, color: AppColors.teksRedup),
            ],
          ),
        ),
      ),
    );
  }

  Widget _isi(BuildContext context) {
    final daftar = _daftar;
    if (_gagal != null) {
      return KeadaanKosong(
        ikon: Icons.cloud_off_rounded,
        judul: 'Riwayat gagal dimuat',
        pesan: _gagal!,
        tombol: 'Coba Lagi',
        onTekan: _muat,
      );
    }
    if (daftar == null) {
      return ListView(
        padding: jarakHalaman(context),
        children: const [
          Kerangka(tinggi: 80),
          Kerangka(tinggi: 130),
          Kerangka(tinggi: 130),
        ],
      );
    }
    if (daftar.isEmpty) {
      return KeadaanKosong(
        ikon: Icons.receipt_long_outlined,
        judul: 'Belum ada pesanan',
        pesan: 'Pesanan yang Anda buat akan muncul di sini.',
        tombol: 'Lihat Menu',
        onTekan: widget.onLihatMenu ?? () => Navigator.pop(context),
      );
    }
    return RefreshIndicator(
      onRefresh: _muat,
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: jarakHalaman(context),
        itemCount: daftar.length + 1,
        itemBuilder: (_, i) => i == 0 ? _ringkasan(daftar) : _kartu(daftar[i - 1]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Riwayat Pesanan')),
      body: IsiTengah(child: Builder(builder: _isi)),
    );
  }
}
