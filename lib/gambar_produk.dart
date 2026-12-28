import 'package:flutter/material.dart';
import 'app_colors.dart';

// Menampilkan gambar produk dari server, atau ikon pengganti jika gambar tidak ada
class GambarProduk extends StatelessWidget {
  final String gambar;
  final double ukuranIkon;

  const GambarProduk({super.key, required this.gambar, this.ukuranIkon = 52});

  Widget _ikonPengganti() {
    return Container(
      color: AppColors.latar,
      alignment: Alignment.center,
      child: Icon(
        Icons.restaurant,
        size: ukuranIkon,
        color: AppColors.utama,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (gambar.isEmpty) return _ikonPengganti();
    return Image.network(
      gambar,
      fit: BoxFit.cover,
      width: double.infinity,
      errorBuilder: (_, _, _) => _ikonPengganti(),
    );
  }
}
