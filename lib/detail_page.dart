import 'package:flutter/material.dart';
import 'app_colors.dart';
import 'gambar_produk.dart';
import 'product.dart';

// Halaman detail untuk menampilkan deskripsi lengkap produk dan memilih kuantitas pesanan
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
  // Variabel kuantitas pesanan yang akan ditambahkan (awal 1, min 1, maks 99)
  int _jumlah = 1;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.latar,
      appBar: AppBar(
        title: Text(widget.product.nama),
        centerTitle: true,
      ),
      // Konten dibatasi maksimum 480px dan diratakan di tengah layar
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Card(
              color: Colors.white,
              elevation: 3,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // Gambar produk dengan AspectRatio 1.2 dan fallback icon
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: AspectRatio(
                        aspectRatio: 1.2,
                        child: Container(
                          color: AppColors.latar,
                          child: GambarProduk(gambar: widget.product.gambar, ukuranIkon: 80),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      widget.product.nama,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: AppColors.sekunder,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                      decoration: BoxDecoration(
                        color: AppColors.aksen,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        formatRupiah(widget.product.harga),
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppColors.teksUtama,
                        ),
                      ),
                    ),

                    // Chip info porsi yang sudah dipesan sebelumnya bila > 0
                    if (widget.jumlahDipesan > 0) ...[
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.latar,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.sekunder.withAlpha(50)),
                        ),
                        child: Text(
                          'Sudah dipesan: ${widget.jumlahDipesan} porsi',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppColors.sekunder,
                          ),
                        ),
                      ),
                    ],

                    const SizedBox(height: 20),
                    const Divider(),
                    const SizedBox(height: 10),
                    const Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'Deskripsi Menu:',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppColors.sekunder,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        widget.product.deskripsi,
                        style: const TextStyle(
                          fontSize: 15,
                          color: AppColors.teksUtama,
                          height: 1.4,
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Stepper "- jumlah +" bergaya pil seperti pada dashboard
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(color: AppColors.sekunder.withAlpha(60)),
                        boxShadow: const [
                          BoxShadow(
                            color: Colors.black12,
                            blurRadius: 4,
                            offset: Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Tombol kurang (-)
                          InkWell(
                            onTap: _jumlah > 1
                                ? () => setState(() => _jumlah--)
                                : null,
                            borderRadius: BorderRadius.circular(20),
                            child: Padding(
                              padding: const EdgeInsets.all(8),
                              child: Icon(
                                Icons.remove,
                                size: 20,
                                color: _jumlah > 1 ? AppColors.utama : Colors.grey,
                              ),
                            ),
                          ),
                          // Label kuantitas
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: Text(
                              '$_jumlah',
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: AppColors.teksUtama,
                              ),
                            ),
                          ),
                          // Tombol tambah (+)
                          InkWell(
                            onTap: _jumlah < 99
                                ? () => setState(() => _jumlah++)
                                : null,
                            borderRadius: BorderRadius.circular(20),
                            child: Padding(
                              padding: const EdgeInsets.all(8),
                              child: Icon(
                                Icons.add,
                                size: 20,
                                color: _jumlah < 99 ? AppColors.utama : Colors.grey,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Tombol Tambah ke Total (mengembalikan nilai kuantitas bertipe int)
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () {
                          // Mengembalikan jumlah pesanan (_jumlah) ke DashboardPage
                          Navigator.pop(context, _jumlah);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.utama,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.add_shopping_cart, color: Colors.white, size: 20),
                            const SizedBox(width: 8),
                            const Text(
                              'Tambah ke Total',
                              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              '(${formatRupiah(_jumlah * widget.product.harga)})',
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Tombol Kembali (mengembalikan nilai null)
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton(
                        onPressed: () {
                          // Membatalkan penambahan pesanan dan kembali ke Dashboard
                          Navigator.pop(context, null);
                        },
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.sekunder,
                          side: const BorderSide(color: AppColors.sekunder),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        child: const Text(
                          'Kembali',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
