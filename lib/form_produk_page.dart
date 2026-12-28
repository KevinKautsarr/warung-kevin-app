import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'app_colors.dart';
import 'database/db_helper.dart';
import 'gambar_produk.dart';
import 'product.dart';

// Form untuk menambah dan mengubah produk
class FormProdukPage extends StatefulWidget {
  final Product? produk;

  const FormProdukPage({super.key, this.produk});

  @override
  State<FormProdukPage> createState() => _FormProdukPageState();
}

class _FormProdukPageState extends State<FormProdukPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _namaC;
  late final TextEditingController _deskripsiC;
  late final TextEditingController _hargaC;
  late String _kategori;
  late String _gambar;
  bool _menyimpan = false;

  bool get _modeUbah => widget.produk != null;

  @override
  void initState() {
    super.initState();
    // Jika mode ubah, isi form dengan data produk yang dipilih
    final p = widget.produk;
    _namaC = TextEditingController(text: p?.nama);
    _deskripsiC = TextEditingController(text: p?.deskripsi);
    _hargaC = TextEditingController(text: p?.harga.toString());
    _kategori = p?.kategori ?? 'Menu Ikan';
    _gambar = p?.gambar ?? '';
  }

  @override
  void dispose() {
    _namaC.dispose();
    _deskripsiC.dispose();
    _hargaC.dispose();
    super.dispose();
  }

  void _pesan(String teks) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(teks)));
  }

  // Memilih foto dari galeri, diperkecil lalu disimpan sebagai teks base64
  Future<void> _pilihGambar() async {
    try {
      final foto = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 600,
        maxHeight: 600,
        imageQuality: 80,
      );
      if (foto == null) return;
      final bytes = await foto.readAsBytes();
      if (!mounted) return;
      setState(() => _gambar = base64Encode(bytes));
    } catch (_) {
      if (!mounted) return;
      _pesan('Gambar gagal dibuka');
    }
  }

  Future<void> _simpan() async {
    if (_menyimpan || !_formKey.currentState!.validate()) return;
    setState(() => _menyimpan = true);
    final produk = Product(
      id: widget.produk?.id,
      nama: _namaC.text.trim(),
      deskripsi: _deskripsiC.text.trim(),
      harga: int.parse(_hargaC.text),
      gambar: _gambar,
      kategori: _kategori,
    );
    try {
      if (_modeUbah) {
        await DbHelper().updateProduk(produk);
      } else {
        await DbHelper().saveProduk(produk);
      }
    } catch (_) {
      if (!mounted) return;
      setState(() => _menyimpan = false);
      _pesan('Produk gagal disimpan');
      return;
    }
    if (!mounted) return;
    Navigator.pop(
      context,
      _modeUbah ? 'Produk berhasil diubah' : 'Produk berhasil ditambahkan',
    );
  }

  String? _wajibDiisi(String? value) =>
      value == null || value.trim().isEmpty ? 'Kolom ini wajib diisi' : null;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.latar,
      appBar: AppBar(title: Text(_modeUbah ? 'Ubah Produk' : 'Tambah Produk')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: SizedBox(
                        width: 200,
                        height: 160,
                        child: GambarProduk(gambar: _gambar),
                      ),
                    ),
                  ),
                  TextButton.icon(
                    onPressed: _pilihGambar,
                    icon: const Icon(Icons.photo_library_outlined),
                    label: const Text('Pilih Gambar'),
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _namaC,
                    autovalidateMode: AutovalidateMode.onUserInteraction,
                    validator: _wajibDiisi,
                    decoration: const InputDecoration(
                      labelText: 'Nama Produk',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _deskripsiC,
                    autovalidateMode: AutovalidateMode.onUserInteraction,
                    validator: _wajibDiisi,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      labelText: 'Deskripsi',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _hargaC,
                    autovalidateMode: AutovalidateMode.onUserInteraction,
                    validator: (value) => (int.tryParse(value ?? '') ?? 0) <= 0
                        ? 'Harga harus lebih dari 0'
                        : null,
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(9),
                    ],
                    decoration: const InputDecoration(
                      labelText: 'Harga',
                      prefixText: 'Rp. ',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    initialValue: _kategori,
                    decoration: const InputDecoration(
                      labelText: 'Kategori',
                      border: OutlineInputBorder(),
                    ),
                    // 'Semua' hanya untuk filter di dashboard
                    items: daftarKategori
                        .where((k) => k != 'Semua')
                        .map((k) => DropdownMenuItem(value: k, child: Text(k)))
                        .toList(),
                    onChanged: (value) => _kategori = value ?? _kategori,
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    height: 48,
                    child: ElevatedButton(
                      onPressed: _menyimpan ? null : _simpan,
                      child: Text(_modeUbah ? 'Update' : 'Simpan'),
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
}
