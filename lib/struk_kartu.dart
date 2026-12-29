import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:share_plus/share_plus.dart';
import 'app_colors.dart';
import 'product.dart';
import 'riwayat.dart';

// Clipper untuk menghasilkan tepi bawah bergerigi pada kartu struk ala tiket belanja
class BergerigiClipper extends CustomClipper<Path> {
  final double teethSize;

  const BergerigiClipper({this.teethSize = 8.0});

  @override
  Path getClip(Size size) {
    final path = Path();
    path.lineTo(0, size.height - teethSize);

    final double width = size.width;
    final int count = (width / (teethSize * 2)).floor();
    final double toothWidth = width / count;

    for (int i = 0; i < count; i++) {
      final double startX = i * toothWidth;
      final double midX = startX + toothWidth / 2;
      final double endX = startX + toothWidth;
      path.lineTo(midX, size.height);
      path.lineTo(endX, size.height - teethSize);
    }

    path.lineTo(size.width, 0);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}

// Garis pemisah putus-putus tanpa package eksternal
class GarisPutusPutus extends StatelessWidget {
  final Color color;
  final double height;
  final double dashWidth;
  final double dashSpace;

  const GarisPutusPutus({
    super.key,
    this.color = Colors.grey,
    this.height = 1,
    this.dashWidth = 5,
    this.dashSpace = 3,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final boxWidth = constraints.constrainWidth();
        final dashCount = (boxWidth / (dashWidth + dashSpace)).floor();
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: List.generate(dashCount, (_) {
            return SizedBox(
              width: dashWidth,
              height: height,
              child: DecoratedBox(
                decoration: BoxDecoration(color: color),
              ),
            );
          }),
        );
      },
    );
  }
}

// Widget kartu struk bergaya tiket belanja dengan lebar tetap 320 px
class StrukKartu extends StatelessWidget {
  final Transaksi transaksi;

  const StrukKartu({super.key, required this.transaksi});

  @override
  Widget build(BuildContext context) {
    return ClipPath(
      clipper: const BergerigiClipper(teethSize: 8.0),
      child: Container(
        width: 320,
        color: Colors.white,
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Logo aplikasi (56 px, sudut membulat, border tipis)
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.teksUtama.withAlpha(50), width: 1),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Image.asset(
                  'assets/images/logo_icon.png',
                  width: 56,
                  height: 56,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => const Icon(
                    Icons.restaurant,
                    size: 32,
                    color: AppColors.utama,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),

            // Nama warung & alamat
            const Text(
              'Warung Kevin',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.teksUtama,
                letterSpacing: 0.5,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              'Bandungrejo, Mranggen, Demak',
              style: TextStyle(
                fontSize: 11,
                color: AppColors.teksUtama.withAlpha(160),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              formatTanggal(transaksi.waktu),
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: AppColors.teksUtama.withAlpha(140),
              ),
            ),
            const SizedBox(height: 14),

            // Garis putus-putus pembatas atas
            const GarisPutusPutus(color: Colors.black26),
            const SizedBox(height: 12),

            // Daftar item yang dipesan
            ...transaksi.items.map((item) {
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.nama,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: AppColors.teksUtama,
                            ),
                          ),
                          Text(
                            '${item.jumlah} x ${formatRupiah(item.harga)}',
                            style: TextStyle(
                              fontSize: 11,
                              color: AppColors.teksUtama.withAlpha(140),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      formatRupiah(item.subtotal),
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: AppColors.teksUtama,
                      ),
                    ),
                  ],
                ),
              );
            }),

            const SizedBox(height: 12),
            // Garis putus-putus pembatas bawah daftar menu
            const GarisPutusPutus(color: Colors.black26),
            const SizedBox(height: 12),

            // Rincian pengiriman (transaksi lama tidak punya data ini)
            if (transaksi.kurir.isNotEmpty) ...[
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Ongkir ${transaksi.kurir}',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppColors.teksUtama,
                          ),
                        ),
                        Text(
                          transaksi.tujuan,
                          style: TextStyle(
                            fontSize: 11,
                            color: AppColors.teksUtama.withAlpha(140),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    formatRupiah(transaksi.ongkir),
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: AppColors.teksUtama,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
            ],

            // Total Belanja (dalam pil warna aksen)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Total',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: AppColors.teksUtama,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.aksen,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    formatRupiah(transaksi.total),
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: AppColors.teksUtama,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),

            // Pembayaran tunai menampilkan uang dan kembalian, selain itu metode bayarnya
            if (transaksi.tunai) ...[
              // Uang Diterima
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: Text(
                      'Uang Diterima:',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.teksUtama.withAlpha(180),
                      ),
                    ),
                  ),
                  Text(
                    formatRupiah(transaksi.uangDiterima),
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.teksUtama,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),

              // Kembalian
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: Text(
                      'Kembalian:',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.teksUtama.withAlpha(180),
                      ),
                    ),
                  ),
                  Text(
                    formatRupiah(transaksi.kembalian),
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF14532D),
                    ),
                  ),
                ],
              ),
            ] else
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: Text(
                      'Dibayar lewat:',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.teksUtama.withAlpha(180),
                      ),
                    ),
                  ),
                  Text(
                    transaksi.metode == 'midtrans' ? 'Midtrans' : 'Transfer Manual',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.teksUtama,
                    ),
                  ),
                ],
              ),
            const SizedBox(height: 16),

            // Teks Penutup
            Text(
              'Terima kasih telah berbelanja!',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                fontStyle: FontStyle.italic,
                fontWeight: FontWeight.w600,
                color: AppColors.teksUtama.withAlpha(200),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Fungsi untuk menangkap StrukKartu sebagai gambar PNG dan membagikannya via share_plus
Future<bool> bagikanStruk(GlobalKey kunciStruk) async {
  try {
    final boundary = kunciStruk.currentContext?.findRenderObject()
        as RenderRepaintBoundary?;
    if (boundary == null) return false;

    // Tangkap gambar dengan pixelRatio: 3.0 agar hasil gambar tajam dan tidak pecah
    final ui.Image image = await boundary.toImage(pixelRatio: 3.0);
    final ByteData? byteData =
        await image.toByteData(format: ui.ImageByteFormat.png);
    if (byteData == null) return false;

    final bytes = byteData.buffer.asUint8List();
    final xFile = XFile.fromData(
      bytes,
      mimeType: 'image/png',
      name: 'struk-warung-kevin.png',
    );

    // Membagikan berkas struk menggunakan API SharePlus terbaru
    await SharePlus.instance.share(
      ShareParams(
        files: [xFile],
        text: 'Struk Warung Kevin',
      ),
    );

    return true;
  } catch (e) {
    debugPrint('[StrukKartu] Gagal membagikan struk: $e');
    return false;
  }
}

