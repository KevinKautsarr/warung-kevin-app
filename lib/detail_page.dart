import 'package:flutter/material.dart';
import 'app_colors.dart';
import 'gambar_produk.dart';
import 'kartu_produk.dart';
import 'komponen.dart';
import 'product.dart';

// Halaman deskripsi produk dan jumlah yang ingin dipesan
class DetailPage extends StatefulWidget {
  final Product product;
  final int jumlahDipesan;

  const DetailPage({
    super.key,
    required this.product,
    this.jumlahDipesan = 0,
  });

  @override
  State<DetailPage> createState() => _DetailPageState();
}

class _DetailPageState extends State<DetailPage> {
  // Jumlah yang akan ditambahkan, dari 1 sampai 99
  int _jumlah = 1;

  // Foto besar di dalam kartu putih
  Widget _foto() {
    final produk = widget.product;
    return Card(
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(32)),
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: AspectRatio(
          aspectRatio: 1.08,
          child: Hero(
            tag: 'foto-${produk.kode}',
            child: ClipRRect(
              borderRadius: BorderRadius.circular(26),
              child: GambarProduk(
                gambar: produk.gambar,
                kategori: produk.kategori,
                ukuranIkon: 96,
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final produk = widget.product;
    final huruf = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Detail Menu')),
      bottomNavigationBar: BarBawah(
        // Mengembalikan jumlah pesanan ke dashboard
        child: SizedBox(
          width: double.infinity,
          child: TombolUtama(
            teks: 'Tambah ke Total, ${formatRupiah(_jumlah * produk.harga)}',
            ikon: Icons.add_shopping_cart_rounded,
            onTekan: () => Navigator.pop(context, _jumlah),
          ),
        ),
      ),
      body: IsiTengah(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            _foto(),
            const SizedBox(height: 20),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: Text(produk.nama, style: huruf.headlineSmall)),
                const SizedBox(width: 16),
                Text(
                  formatRupiah(produk.harga),
                  style: huruf.titleLarge?.copyWith(color: AppColors.utama, height: 1.5),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              produk.deskripsi.isEmpty ? 'Belum ada deskripsi.' : produk.deskripsi,
              style: huruf.bodyLarge?.copyWith(color: AppColors.teksRedup),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(child: Text('Jumlah', style: huruf.titleMedium)),
                PengaturJumlah(
                  nama: produk.nama,
                  jumlah: _jumlah,
                  onTambah: _jumlah < 99 ? () => setState(() => _jumlah++) : null,
                  onKurang: _jumlah > 1 ? () => setState(() => _jumlah--) : null,
                ),
              ],
            ),
            if (widget.jumlahDipesan > 0) ...[
              const SizedBox(height: 16),
              KotakPesan(
                'Sudah ada ${widget.jumlahDipesan} di pesanan Anda',
                status: 'lunas',
                jarakBawah: 0,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
