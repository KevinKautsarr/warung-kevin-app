import 'package:flutter/material.dart';
import 'app_colors.dart';
import 'database/db_helper.dart';
import 'form_produk_page.dart';
import 'gambar_produk.dart';
import 'product.dart';

// Halaman untuk menambah, mengubah, dan menghapus produk di SQLite
class KelolaProdukPage extends StatefulWidget {
  const KelolaProdukPage({super.key});

  @override
  State<KelolaProdukPage> createState() => _KelolaProdukPageState();
}

class _KelolaProdukPageState extends State<KelolaProdukPage> {
  final DbHelper db = DbHelper();
  List<Product> _produk = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _muatProduk();
  }

  // Mengambil daftar produk terbaru dari SQLite
  Future<void> _muatProduk() async {
    final data = await db.getAllProduk();
    if (!mounted) return;
    setState(() {
      _produk = data;
      _loading = false;
    });
  }

  void _pesan(String teks) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(teks)));
  }

  // Membuka form tambah (produk null) atau form ubah
  Future<void> _bukaForm([Product? produk]) async {
    final hasil = await Navigator.push<String>(
      context,
      MaterialPageRoute(builder: (_) => FormProdukPage(produk: produk)),
    );
    if (hasil == null) return;
    await _muatProduk();
    if (!mounted) return;
    _pesan(hasil);
  }

  // Konfirmasi sebelum produk dihapus
  Future<void> _hapusProduk(Product produk) async {
    final yakin = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Produk?'),
        content: Text('${produk.nama} akan dihapus dari daftar menu.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red.shade700,
              foregroundColor: Colors.white,
            ),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (yakin != true) return;
    await db.deleteProduk(produk.id!);
    await _muatProduk();
    if (!mounted) return;
    _pesan('Produk berhasil dihapus');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.latar,
      appBar: AppBar(title: const Text('Kelola Produk')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: _loading
              ? const Center(child: CircularProgressIndicator())
              : _produk.isEmpty
                  ? const Center(child: Text('Belum ada produk'))
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(12, 12, 12, 88),
                      itemCount: _produk.length,
                      itemBuilder: (_, index) => _kartuProduk(_produk[index]),
                    ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.utama,
        foregroundColor: Colors.white,
        tooltip: 'Tambah Produk',
        onPressed: () => _bukaForm(),
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _kartuProduk(Product produk) {
    return Card(
      color: Colors.white,
      child: ListTile(
        contentPadding: const EdgeInsets.only(left: 12, right: 4),
        leading: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: SizedBox(
            width: 56,
            height: 48,
            child: GambarProduk(gambar: produk.gambar, ukuranIkon: 28),
          ),
        ),
        title: Text(
          produk.nama,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: AppColors.sekunder,
          ),
        ),
        subtitle: Text('${produk.kategori}\n${formatRupiah(produk.harga)}'),
        isThreeLine: true,
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              tooltip: 'Ubah',
              icon: const Icon(Icons.edit, color: AppColors.sekunder),
              onPressed: () => _bukaForm(produk),
            ),
            IconButton(
              tooltip: 'Hapus',
              icon: const Icon(Icons.delete, color: Colors.red),
              onPressed: () => _hapusProduk(produk),
            ),
          ],
        ),
      ),
    );
  }
}
