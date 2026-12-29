import 'dart:math';
import 'package:flutter/material.dart';
import 'app_colors.dart';
import 'gambar_produk.dart';
import 'product.dart';
import 'tema.dart';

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
    final dipesan = jumlah > 0;
    final diam = MediaQuery.disableAnimationsOf(context);
    return AnimatedContainer(
      duration: diam ? Duration.zero : const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
      // Berubah kuning begitu produknya dipesan
      decoration: BoxDecoration(
        color: dipesan ? AppColors.aksen : Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: bayangan,
      ),
      child: Material(
        type: MaterialType.transparency,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Saat belum dipesan, hanya tombol + yang tampil
            if (dipesan) ...[
              IconButton(
                tooltip: 'Kurangi $nama',
                icon: const Icon(Icons.remove_rounded),
                color: AppColors.teksUtama,
                onPressed: onKurang,
              ),
              ConstrainedBox(
                constraints: const BoxConstraints(minWidth: 18),
                child: Text(
                  '$jumlah',
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                ),
              ),
            ],
            IconButton(
              tooltip: 'Tambah $nama',
              icon: const Icon(Icons.add_rounded),
              color: dipesan ? AppColors.teksUtama : AppColors.utama,
              onPressed: onTambah,
            ),
          ],
        ),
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

  static const double _rasioFoto = 1.12;
  static const double _tepi = 8;

  // Tinggi nama dua baris, ikut membesar jika huruf di HP dibesarkan
  static double _tinggiNama(BuildContext context) =>
      max(48, MediaQuery.textScalerOf(context).scale(14) * 2.7 + 10);

  static double tinggi(BuildContext context, double lebar) =>
      _tepi +
      (lebar - 2 * _tepi) / _rasioFoto +
      _tinggiNama(context) +
      MediaQuery.textScalerOf(context).scale(16) * 1.5 +
      14;

  @override
  Widget build(BuildContext context) {
    return Card(
      // Gambar, nama, dan tombol dibacakan sendiri-sendiri oleh pembaca layar
      semanticContainer: false,
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(_tepi, _tepi, _tepi, 0),
            child: Stack(
              children: [
                // Pembaca layar memakai tombol +, jadi gambarnya tidak dibacakan dua kali
                ExcludeSemantics(
                  child: InkWell(
                    onTap: onTambah,
                    child: AspectRatio(
                      aspectRatio: _rasioFoto,
                      child: Hero(
                        tag: 'foto-${produk.kode}',
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(18),
                          child: GambarProduk(gambar: produk.gambar, kategori: produk.kategori),
                        ),
                      ),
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
          ),
          InkWell(
            onTap: onDetail,
            child: Container(
              height: _tinggiNama(context),
              padding: const EdgeInsets.only(left: 14, right: 8),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      produk.nama,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.w600, height: 1.3),
                    ),
                  ),
                  const Icon(Icons.chevron_right_rounded, size: 20, color: AppColors.teksRedup),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            // Harga yang panjang mengecil, tidak turun ke baris kedua
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                formatRupiah(produk.harga),
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
