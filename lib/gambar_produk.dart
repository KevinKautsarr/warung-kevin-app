import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'app_colors.dart';

// Menampilkan gambar produk dari aset bawaan atau dari foto yang disimpan di SQLite (base64)
class GambarProduk extends StatefulWidget {
  final String gambar;
  final double ukuranIkon;

  const GambarProduk({super.key, required this.gambar, this.ukuranIkon = 52});

  @override
  State<GambarProduk> createState() => _GambarProdukState();
}

class _GambarProdukState extends State<GambarProduk> {
  Uint8List? _foto;

  @override
  void initState() {
    super.initState();
    _bacaFoto();
  }

  @override
  void didUpdateWidget(GambarProduk oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.gambar != widget.gambar) _bacaFoto();
  }

  // Foto cukup dibaca sekali agar tidak berkedip setiap halaman digambar ulang
  void _bacaFoto() {
    _foto = null;
    if (widget.gambar.isEmpty || widget.gambar.startsWith('assets/')) return;
    try {
      _foto = base64Decode(widget.gambar);
    } on FormatException {
      _foto = null;
    }
  }

  Widget _ikonPengganti() {
    return Container(
      color: AppColors.latar,
      alignment: Alignment.center,
      child: Icon(
        Icons.restaurant,
        size: widget.ukuranIkon,
        color: AppColors.utama,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (widget.gambar.startsWith('assets/')) {
      return Image.asset(
        widget.gambar,
        fit: BoxFit.cover,
        width: double.infinity,
        errorBuilder: (_, _, _) => _ikonPengganti(),
      );
    }
    if (_foto == null) return _ikonPengganti();
    return Image.memory(
      _foto!,
      fit: BoxFit.cover,
      width: double.infinity,
      errorBuilder: (_, _, _) => _ikonPengganti(),
    );
  }
}
