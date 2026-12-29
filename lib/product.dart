import 'package:flutter/material.dart';

// Model data produk restoran ikan bakar "Warung Kevin"
class Product {
  final String kode;
  final String nama;
  final String deskripsi;
  final int harga;
  final String gambar;
  final String kategori;

  const Product({
    required this.kode,
    required this.nama,
    required this.deskripsi,
    required this.harga,
    required this.gambar,
    this.kategori = 'Menu Ikan',
  });

  // Membuat object Product dari JSON tabel produk
  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      kode: json['kd_brg'] as String,
      nama: json['nm_brg'] as String? ?? '',
      deskripsi: json['deskripsi'] as String? ?? '',
      harga: (json['harga'] as num? ?? 0).toInt(),
      gambar: json['gambar'] as String? ?? '',
      kategori: json['kategori'] as String? ?? 'Menu Ikan',
    );
  }
}

// Fungsi pembantu untuk memformat angka menjadi format Rupiah
String formatRupiah(num angka) {
  return 'Rp. ${angka.toStringAsFixed(0).replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (m) => '.')}';
}

// Konstanta daftar kategori menu di Warung Kevin
const List<String> daftarKategori = ['Semua', 'Menu Ikan', 'Gorengan', 'Pelengkap', 'Minuman'];

IconData ikonKategori(String kategori) => switch (kategori) {
      'Menu Ikan' => Icons.set_meal_rounded,
      'Gorengan' => Icons.tapas_rounded,
      'Pelengkap' => Icons.rice_bowl_rounded,
      'Minuman' => Icons.local_cafe_rounded,
      _ => Icons.restaurant_menu_rounded,
    };
