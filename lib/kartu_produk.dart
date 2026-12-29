import 'dart:math';
import 'package:flutter/material.dart';
import 'app_colors.dart';
import 'gambar_produk.dart';
import 'product.dart';

// Tombol - jumlah +, setiap tombol punya area sentuh 48 dp
class PengaturJumlah extends StatelessWidget {
  final String nama;
  final int jumlah;
  final VoidCallback? onTambah;
  final VoidCallback? onKurang;

  const PengaturJumlah({
    super.key,
    required this.nama,
    required this.jumlah,
    this.onTambah,
    this.onKurang,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      elevation: 2,
      borderRadius: BorderRadius.circular(24),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Saat belum dipesan, hanya tombol + yang tampil
          if (jumlah > 0) ...[
            IconButton(
              tooltip: 'Kurangi $nama',
              icon: const Icon(Icons.remove),
              color: AppColors.utama,
              onPressed: onKurang,
            ),
            Text(
              '$jumlah',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppColors.teksUtama,
              ),
            ),
          ],
          IconButton(
            tooltip: 'Tambah $nama',
            icon: const Icon(Icons.add),
            color: AppColors.utama,
            onPressed: onTambah,
          ),
        ],
      ),
    );
  }
}

// Kartu produk di dashboard: ketuk gambar untuk memesan, ketuk nama untuk deskripsi
class KartuProduk extends StatelessWidget {
  final Product produk;
  final int jumlah;
  final VoidCallback onTambah;
  final VoidCallback onKurang;
  final VoidCallback onDetail;

  const KartuProduk({
    super.key,
    required this.produk,
    required this.jumlah,
    required this.onTambah,
    required this.onKurang,
    required this.onDetail,
  });

  static const double _rasioFoto = 1.25;

  // Tinggi nama dua baris, ikut membesar jika huruf di HP dibesarkan
  static double _tinggiNama(BuildContext context) =>
      max(48, MediaQuery.textScalerOf(context).scale(14) * 2.9 + 8);

  static double tinggi(BuildContext context, double lebar) =>
      lebar / _rasioFoto +
      _tinggiNama(context) +
      MediaQuery.textScalerOf(context).scale(14) * 1.5 +
      24;

  @override
  Widget build(BuildContext context) {
    return Card(
      // Gambar, nama, dan tombol dibacakan sendiri-sendiri oleh pembaca layar
      semanticContainer: false,
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              // Pembaca layar memakai tombol +, jadi gambarnya tidak dibacakan dua kali
              ExcludeSemantics(
                child: InkWell(
                  onTap: onTambah,
                  child: AspectRatio(
                    aspectRatio: _rasioFoto,
                    child: GambarProduk(gambar: produk.gambar),
                  ),
                ),
              ),
              Positioned(
                right: 6,
                bottom: 6,
                child: PengaturJumlah(
                  nama: produk.nama,
                  jumlah: jumlah,
                  onTambah: onTambah,
                  onKurang: onKurang,
                ),
              ),
            ],
          ),
          InkWell(
            onTap: onDetail,
            child: Container(
              height: _tinggiNama(context),
              padding: const EdgeInsets.only(left: 12, right: 4),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      produk.nama,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: AppColors.sekunder,
                      ),
                    ),
                  ),
                  const Icon(Icons.chevron_right, color: AppColors.sekunder),
                ],
              ),
            ),
          ),
          Container(
            margin: const EdgeInsets.only(left: 12),
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: AppColors.aksen,
              borderRadius: BorderRadius.circular(8),
            ),
            // Harga yang panjang mengecil, tidak turun ke baris kedua
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                formatRupiah(produk.harga),
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: AppColors.teksUtama,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
