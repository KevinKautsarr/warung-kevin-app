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

  // Pengatur jumlah dan tombol tambah selalu terlihat di bawah layar
  Widget _barBawah() {
    final produk = widget.product;
    return Material(
      color: Colors.white,
      elevation: 8,
      child: SafeArea(
        child: Align(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  PengaturJumlah(
                    nama: produk.nama,
                    jumlah: _jumlah,
                    onTambah: _jumlah < 99 ? () => setState(() => _jumlah++) : null,
                    onKurang: _jumlah > 1 ? () => setState(() => _jumlah--) : null,
                  ),
                  const SizedBox(height: 12),
                  // Mengembalikan jumlah pesanan ke dashboard
                  SizedBox(
                    width: double.infinity,
                    child: TombolUtama(
                      teks: 'Tambah ke Total, ${formatRupiah(_jumlah * produk.harga)}',
                      ikon: Icons.add_shopping_cart,
                      onTekan: () => Navigator.pop(context, _jumlah),
                    ),
                  ),
                ],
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
    return Scaffold(
      appBar: AppBar(title: const Text('Detail Menu')),
      bottomNavigationBar: _barBawah(),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: ListView(
            padding: const EdgeInsets.all(12),
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: AspectRatio(
                  aspectRatio: 1.3,
                  child: GambarProduk(gambar: produk.gambar, ukuranIkon: 80),
                ),
              ),
              const SizedBox(height: 12),
              KartuPutih(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      produk.nama,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: AppColors.sekunder,
                      ),
                    ),
                    Text(
                      formatRupiah(produk.harga),
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppColors.teksUtama,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      produk.deskripsi.isEmpty ? 'Belum ada deskripsi.' : produk.deskripsi,
                      style: const TextStyle(fontSize: 15, height: 1.5),
                    ),
                    if (widget.jumlahDipesan > 0) ...[
                      const SizedBox(height: 12),
                      Text(
                        'Sudah ada ${widget.jumlahDipesan} di pesanan Anda',
                        style: const TextStyle(color: AppColors.teksRedup),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
