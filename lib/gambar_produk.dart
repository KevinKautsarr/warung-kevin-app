import 'package:flutter/material.dart';
import 'app_colors.dart';
import 'product.dart';

// Menampilkan gambar produk dari server, atau ikon pengganti jika gambar tidak ada
class GambarProduk extends StatelessWidget {
  final String gambar;
  final String kategori;
  final double ukuranIkon;

  const GambarProduk({
    super.key,
    required this.gambar,
    this.kategori = 'Semua',
    this.ukuranIkon = 52,
  });

  Widget _ikonPengganti() {
    return Container(
      color: AppColors.utamaLembut,
      alignment: Alignment.center,
      child: Icon(ikonKategori(kategori), size: ukuranIkon, color: AppColors.utama),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (gambar.isEmpty) return _ikonPengganti();
    return Image.network(
      gambar,
      fit: BoxFit.cover,
      width: double.infinity,
      height: double.infinity,
      // Latar lembut sampai fotonya selesai dimuat
      frameBuilder: (_, foto, frame, langsung) => ColoredBox(
        color: AppColors.utamaLembut,
        child: AnimatedOpacity(
          opacity: langsung || frame != null ? 1 : 0,
          duration: const Duration(milliseconds: 200),
          child: foto,
        ),
      ),
      errorBuilder: (_, _, _) => _ikonPengganti(),
    );
  }
}
