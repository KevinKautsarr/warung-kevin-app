import 'package:flutter/material.dart';
import 'akun_api.dart';
import 'app_colors.dart';
import 'call_center_page.dart';
import 'detail_page.dart';
import 'kartu_produk.dart';
import 'komponen.dart';
import 'main.dart';
import 'maps_page.dart';
import 'payment_page.dart';
import 'product.dart';
import 'produk_api.dart';
import 'riwayat.dart';
import 'riwayat_page.dart';
import 'sms_page.dart';
import 'update_user_page.dart';

// Halaman utama berisi menu warung dan total belanja
class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  // Bernilai null selama produk belum selesai dimuat
  List<Product>? _produk;
  bool _gagal = false;
  String _kategori = 'Semua';

  // Jumlah pesanan per kode produk
  final Map<String, int> _jumlah = {};

  int get _total => (_produk ?? [])
      .fold(0, (total, p) => total + (_jumlah[p.kode] ?? 0) * p.harga);
  int get _jumlahItem => _jumlah.values.fold(0, (a, b) => a + b);

  @override
  void initState() {
    super.initState();
    _muatProduk();
  }

  // Membaca produk dari server saat dashboard dibuka dan saat ditarik ke bawah
  Future<void> _muatProduk() async {
    if (_gagal) setState(() => _gagal = false);
    try {
      final data = await ProdukApi.getAllProduk();
      if (!mounted) return;
      setState(() {
        _produk = data;
        // Produk yang sudah dihapus ikut dikeluarkan dari pesanan
        final tersedia = data.map((p) => p.kode).toSet();
        _jumlah.removeWhere((kode, _) => !tersedia.contains(kode));
      });
    } catch (_) {
      if (!mounted) return;
      if (_produk == null) {
        setState(() => _gagal = true);
      } else {
        // Daftar lama tetap tampil, cukup beri tahu
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Menu gagal diperbarui, periksa internet Anda')),
        );
      }
    }
  }

  void _tambah(Product produk, [int jumlah = 1]) => setState(
      () => _jumlah[produk.kode] = (_jumlah[produk.kode] ?? 0) + jumlah);

  void _kurang(Product produk) {
    setState(() {
      final sisa = (_jumlah[produk.kode] ?? 0) - 1;
      if (sisa > 0) {
        _jumlah[produk.kode] = sisa;
      } else {
        _jumlah.remove(produk.kode);
      }
    });
  }

  Future<T?> _buka<T>(Widget halaman) =>
      Navigator.push<T>(context, MaterialPageRoute(builder: (_) => halaman));

  Future<void> _bukaDetail(Product produk) async {
    final tambah = await _buka<int>(
        DetailPage(product: produk, jumlahDipesan: _jumlah[produk.kode] ?? 0));
    if (tambah != null && mounted) _tambah(produk, tambah);
  }

  Future<void> _bukaPembayaran() async {
    final selesai = await _buka<bool>(PaymentPage(
      total: _total,
      pesanan: [
        for (final p in _produk!)
          if ((_jumlah[p.kode] ?? 0) > 0)
            ItemRiwayat(kode: p.kode, nama: p.nama, harga: p.harga, jumlah: _jumlah[p.kode]!),
      ],
    ));
    // Pesanan sudah dibuat atau dihapus, jadi keranjang dikosongkan
    if (selesai == true && mounted) setState(_jumlah.clear);
  }

  Future<void> _logout() async {
    final yakin = await tanya(
      context,
      judul: 'Keluar dari akun?',
      pesan: 'Pesanan yang belum dibayar tetap tersimpan di Riwayat Pesanan.',
      tombol: 'Keluar',
    );
    if (!yakin) return;
    AkunApi.keluar();
    keHalamanMasuk();
  }

  PopupMenuItem<VoidCallback> _menu(IconData ikon, String teks, VoidCallback aksi,
      {Color warna = AppColors.sekunder}) {
    return PopupMenuItem(
      value: aksi,
      child: Row(
        children: [
          Icon(ikon, color: warna),
          const SizedBox(width: 12),
          Flexible(child: Text(teks, style: TextStyle(color: warna))),
        ],
      ),
    );
  }

  AppBar _appBar() {
    return AppBar(
      title: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Image.asset(
              'assets/images/logo_icon.png',
              width: 40,
              height: 40,
              excludeFromSemantics: true,
            ),
          ),
          const SizedBox(width: 12),
          const Flexible(child: Text('Warung Kevin', overflow: TextOverflow.ellipsis)),
        ],
      ),
      actions: [
        IconButton(
          tooltip: 'Riwayat Pesanan',
          icon: const Icon(Icons.receipt_long),
          onPressed: () => _buka(const RiwayatPage()),
        ),
        PopupMenuButton<VoidCallback>(
          tooltip: 'Menu lainnya',
          icon: const Icon(Icons.more_vert),
          onSelected: (aksi) => aksi(),
          itemBuilder: (_) => [
            _menu(Icons.phone, 'Call Center', () => _buka(const CallCenterPage())),
            _menu(Icons.sms, 'SMS Center', () => _buka(const SmsPage())),
            _menu(Icons.location_on, 'Lokasi / Maps', () => _buka(const MapsPage())),
            _menu(Icons.person, 'Update User & Password', () => _buka(const UpdateUserPage())),
            const PopupMenuDivider(),
            _menu(Icons.logout, 'Logout', _logout, warna: AppColors.bahaya),
          ],
        ),
      ],
    );
  }

  Widget _pilihanKategori() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
      child: Row(
        children: [
          for (final kategori in daftarKategori)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(
                label: Text(kategori),
                labelStyle: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: _kategori == kategori ? Colors.white : AppColors.sekunder,
                ),
                selected: _kategori == kategori,
                selectedColor: AppColors.utama,
                backgroundColor: Colors.white,
                showCheckmark: false,
                side: BorderSide(
                  color: _kategori == kategori ? AppColors.utama : AppColors.sekunder,
                ),
                onSelected: (_) => setState(() => _kategori = kategori),
              ),
            ),
        ],
      ),
    );
  }

  // Isi di bawah pilihan kategori: gagal, kosong, memuat, atau daftar produk
  Widget _isi(double lebar) {
    final tampil = _produk
        ?.where((p) => _kategori == 'Semua' || p.kategori == _kategori)
        .toList();
    if (_gagal) {
      return SliverFillRemaining(
        hasScrollBody: false,
        child: KeadaanKosong(
          ikon: Icons.cloud_off,
          judul: 'Menu gagal dimuat',
          pesan: 'Periksa internet Anda, lalu coba lagi.',
          tombol: 'Coba Lagi',
          onTekan: _muatProduk,
        ),
      );
    }
    if (tampil != null && tampil.isEmpty) {
      return const SliverFillRemaining(
        hasScrollBody: false,
        child: KeadaanKosong(
          ikon: Icons.restaurant_menu,
          judul: 'Belum ada menu',
          pesan: 'Menu di kategori ini belum tersedia.',
        ),
      );
    }

    // Lebar layar dikurangi jarak kiri, tengah, dan kanan
    final tinggiKartu = KartuProduk.tinggi(context, (lebar - 36) / 2);
    return SliverPadding(
      padding: const EdgeInsets.all(12),
      sliver: SliverGrid.builder(
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisExtent: tinggiKartu,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
        ),
        itemCount: tampil?.length ?? 6,
        itemBuilder: (_, i) {
          if (tampil == null) return Kerangka(tinggi: tinggiKartu);
          final produk = tampil[i];
          return KartuProduk(
            key: ValueKey(produk.kode),
            produk: produk,
            jumlah: _jumlah[produk.kode] ?? 0,
            onTambah: () => _tambah(produk),
            onKurang: () => _kurang(produk),
            onDetail: () => _bukaDetail(produk),
          );
        },
      ),
    );
  }

  // Total belanja, bisa diketuk untuk membuka pembayaran
  Widget _barTotal() {
    final adaPesanan = _jumlahItem > 0;
    return Material(
      color: AppColors.aksen,
      elevation: 8,
      child: SafeArea(
        child: Align(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(4, 8, 12, 8),
              child: Row(
                children: [
                  Expanded(
                    child: InkWell(
                      borderRadius: BorderRadius.circular(8),
                      onTap: adaPesanan ? _bukaPembayaran : null,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              adaPesanan ? 'Total ($_jumlahItem item)' : 'Total',
                              style: const TextStyle(color: AppColors.teksUtama),
                            ),
                            // Angka total bergerak naik atau turun sebentar
                            TweenAnimationBuilder<int>(
                              tween: IntTween(end: _total),
                              duration: MediaQuery.disableAnimationsOf(context)
                                  ? Duration.zero
                                  : const Duration(milliseconds: 200),
                              builder: (_, nilai, _) => Text(
                                formatRupiah(nilai),
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.teksUtama,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Flexible(
                    child: TombolUtama(
                      teks: 'Bayar',
                      ikon: Icons.arrow_forward,
                      onTekan: adaPesanan ? _bukaPembayaran : null,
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _appBar(),
      bottomNavigationBar: _barTotal(),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: LayoutBuilder(
            builder: (_, ukuran) => RefreshIndicator(
              onRefresh: _muatProduk,
              child: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: [
                  SliverToBoxAdapter(child: _pilihanKategori()),
                  _isi(ukuran.maxWidth),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
