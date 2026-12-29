import 'package:flutter/material.dart';
import 'akun_api.dart';
import 'akun_page.dart';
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
import 'sesi.dart';
import 'sms_page.dart';
import 'tema.dart';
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
  final _cari = TextEditingController();

  // Halaman yang dipilih di menu bawah: Beranda, Riwayat, atau Akun
  int _halaman = 0;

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

  @override
  void dispose() {
    _cari.dispose();
    super.dispose();
  }

  // Membaca produk dari server saat dashboard dibuka dan saat ditarik ke bawah
  Future<void> _muatProduk() async {
    if (_gagal) setState(() => _gagal = false);
    try {
      final data = await ProdukApi.getAllProduk();
      // Diurutkan per kategori sesuai urutan pilihan kategori
      data.sort((a, b) {
        final beda = daftarKategori.indexOf(a.kategori) - daftarKategori.indexOf(b.kategori);
        return beda != 0 ? beda : a.kode.compareTo(b.kode);
      });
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
      gambar: {for (final p in _produk!) p.kode: p.gambar},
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

  // Pilihan di menu kanan atas, sama dengan isi halaman Akun
  List<PilihanMenu> get _pilihanMenu => [
        (
          ikon: Icons.call_rounded,
          teks: 'Call Center',
          aksi: () => _buka(const CallCenterPage()),
        ),
        (ikon: Icons.sms_rounded, teks: 'SMS Center', aksi: () => _buka(const SmsPage())),
        (
          ikon: Icons.location_on_rounded,
          teks: 'Lokasi / Maps',
          aksi: () => _buka(const MapsPage()),
        ),
        (
          ikon: Icons.manage_accounts_rounded,
          teks: 'Update User & Password',
          aksi: () async {
            await _buka(const UpdateUserPage());
            // Nama yang tampil ikut berubah
            if (mounted) setState(() {});
          },
        ),
      ];

  Widget _menuAtas() {
    PopupMenuItem<VoidCallback> baris(PilihanMenu pilihan, {Color warna = AppColors.teksUtama}) =>
        PopupMenuItem(
          value: pilihan.aksi,
          child: Row(
            children: [
              Icon(pilihan.ikon, color: warna == AppColors.teksUtama ? AppColors.utama : warna),
              const SizedBox(width: 14),
              Flexible(child: Text(pilihan.teks, style: TextStyle(color: warna))),
            ],
          ),
        );

    return PopupMenuButton<VoidCallback>(
      tooltip: 'Menu lainnya',
      position: PopupMenuPosition.under,
      style: IconButton.styleFrom(
        backgroundColor: Colors.white,
        fixedSize: const Size.square(48),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      icon: const Icon(Icons.more_vert),
      onSelected: (aksi) => aksi(),
      itemBuilder: (_) => [
        for (final pilihan in _pilihanMenu) baris(pilihan),
        const PopupMenuDivider(),
        baris((ikon: Icons.logout_rounded, teks: 'Logout', aksi: _logout), warna: AppColors.bahaya),
      ],
    );
  }

  // Logo, sapaan, menu, dan kolom cari
  Widget _kepala(BuildContext context) {
    final nama = Sesi.nama.trim().split(' ').first;
    OutlineInputBorder tepi(Color warna, double tebal) => OutlineInputBorder(
          borderRadius: BorderRadius.circular(28),
          borderSide: BorderSide(color: warna, width: tebal),
        );
    return Padding(
      padding: EdgeInsets.fromLTRB(16, MediaQuery.paddingOf(context).top + 8, 16, 0),
      child: Column(
        children: [
          Row(
            children: [
              ClipOval(
                child: Image.asset(
                  'assets/images/logo_icon.png',
                  width: 46,
                  height: 46,
                  excludeFromSemantics: true,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Warung Kevin', style: Theme.of(context).textTheme.titleLarge),
                    Text(
                      nama.isEmpty ? 'Ikan bakar dan minuman segar' : 'Halo, $nama',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: AppColors.teksRedup),
                    ),
                  ],
                ),
              ),
              _menuAtas(),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _cari,
            onChanged: (_) => setState(() {}),
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              hintText: 'Cari menu',
              fillColor: Colors.white,
              contentPadding: const EdgeInsets.symmetric(vertical: 12),
              enabledBorder: tepi(AppColors.garis, 1),
              focusedBorder: tepi(AppColors.utama, 2),
              prefixIcon: const Icon(Icons.search_rounded),
              suffixIcon: _cari.text.isEmpty
                  ? null
                  : IconButton(
                      tooltip: 'Hapus pencarian',
                      icon: const Icon(Icons.close_rounded),
                      onPressed: () => setState(_cari.clear),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  // Banner dengan gambar ikan yang keluar dari tepi atasnya
  Widget _banner() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 26, 16, 0),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Material(
            color: AppColors.persik,
            borderRadius: BorderRadius.circular(28),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () => setState(() {
                _kategori = 'Menu Ikan';
                _cari.clear();
              }),
              child: Container(
                constraints: const BoxConstraints(minHeight: 104),
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(20, 14, 148, 14),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Mau makan ikan bakar?',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(height: 1.15),
                    ),
                    const SizedBox(height: 8),
                    const Row(
                      children: [
                        Flexible(
                          child: Text(
                            'Lihat menu ikan',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: AppColors.utamaTua,
                            ),
                          ),
                        ),
                        SizedBox(width: 4),
                        Icon(Icons.arrow_forward_rounded, size: 18, color: AppColors.utamaTua),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            right: 10,
            bottom: 12,
            child: IgnorePointer(
              child: Image.asset(
                'assets/images/ikan_api.png',
                width: 132,
                excludeFromSemantics: true,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _pilihanKategori() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.fromLTRB(16, 14, 8, 0),
      child: Row(
        children: [
          for (final kategori in daftarKategori)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(
                avatar: Icon(
                  ikonKategori(kategori),
                  color: _kategori == kategori ? Colors.white : AppColors.utama,
                ),
                label: Text(kategori),
                labelStyle: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: _kategori == kategori ? Colors.white : AppColors.teksUtama,
                ),
                selected: _kategori == kategori,
                side: BorderSide(
                  color: _kategori == kategori ? AppColors.utama : AppColors.garis,
                ),
                onSelected: (_) => setState(() => _kategori = kategori),
              ),
            ),
        ],
      ),
    );
  }

  // Isi di bawah pilihan kategori: gagal, kosong, memuat, atau daftar produk
  Widget _isi(BuildContext context, double lebar) {
    final bawah = MediaQuery.paddingOf(context).bottom + 16;
    Widget kosong(Widget isi) => SliverFillRemaining(
          hasScrollBody: false,
          child: Padding(padding: EdgeInsets.only(bottom: bawah), child: isi),
        );
    if (_gagal) {
      return kosong(KeadaanKosong(
        ikon: Icons.cloud_off_rounded,
        judul: 'Menu gagal dimuat',
        pesan: 'Periksa internet Anda, lalu coba lagi.',
        tombol: 'Coba Lagi',
        onTekan: _muatProduk,
      ));
    }
    final kata = _cari.text.trim().toLowerCase();
    final tampil = _produk
        ?.where((p) =>
            (_kategori == 'Semua' || p.kategori == _kategori) &&
            p.nama.toLowerCase().contains(kata))
        .toList();
    if (tampil != null && tampil.isEmpty) {
      return kosong(kata.isEmpty
          ? const KeadaanKosong(
              ikon: Icons.restaurant_menu_rounded,
              judul: 'Belum ada menu',
              pesan: 'Menu di kategori ini belum tersedia.',
            )
          : KeadaanKosong(
              ikon: Icons.search_off_rounded,
              judul: 'Menu tidak ditemukan',
              pesan: 'Tidak ada "${_cari.text.trim()}"'
                  '${_kategori == 'Semua' ? '' : ' di kategori $_kategori'}. Coba kata lain.',
              tombol: 'Tampilkan Semua',
              onTekan: () => setState(() {
                _cari.clear();
                _kategori = 'Semua';
              }),
            ));
    }

    // Lebar layar dikurangi jarak kiri, tengah, dan kanan
    final tinggiKartu = KartuProduk.tinggi(context, (lebar - 44) / 2);
    return SliverPadding(
      padding: EdgeInsets.fromLTRB(16, 14, 16, bawah),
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

  Widget _beranda() {
    return IsiTengah(
      child: LayoutBuilder(
        builder: (context, ukuran) => RefreshIndicator(
          onRefresh: _muatProduk,
          edgeOffset: MediaQuery.paddingOf(context).top,
          child: CustomScrollView(
            key: const PageStorageKey('beranda'),
            physics: const AlwaysScrollableScrollPhysics(),
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            slivers: [
              SliverToBoxAdapter(child: _kepala(context)),
              // Di layar pendek dan saat mencari, menu langsung terlihat tanpa banner
              if (MediaQuery.sizeOf(context).height >= 700 && _cari.text.isEmpty)
                SliverToBoxAdapter(child: _banner()),
              SliverToBoxAdapter(child: _pilihanKategori()),
              _isi(context, ukuran.maxWidth),
            ],
          ),
        ),
      ),
    );
  }

  // Total belanja, bisa diketuk untuk membuka pembayaran
  Widget _barTotal() {
    final adaPesanan = _jumlahItem > 0;
    return Material(
      color: AppColors.gelap,
      borderRadius: BorderRadius.circular(34),
      clipBehavior: Clip.antiAlias,
      child: Row(
        children: [
          Expanded(
            child: InkWell(
              onTap: adaPesanan ? _bukaPembayaran : null,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(22, 8, 8, 8),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      adaPesanan ? 'Total ($_jumlahItem item)' : 'Total',
                      style: const TextStyle(fontSize: 13, color: AppColors.teksDiGelap),
                    ),
                    // Angka total bergerak naik atau turun sebentar
                    TweenAnimationBuilder<int>(
                      tween: IntTween(end: _total),
                      curve: Curves.easeOutCubic,
                      duration: MediaQuery.disableAnimationsOf(context)
                          ? Duration.zero
                          : const Duration(milliseconds: 250),
                      builder: (_, nilai, _) => FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          formatRupiah(nilai),
                          style: const TextStyle(
                            fontSize: 20,
                            height: 1.25,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                            fontFeatures: [FontFeature.tabularFigures()],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8),
            child: TombolUtama(
              teks: 'Bayar',
              ikon: Icons.arrow_forward_rounded,
              onTekan: adaPesanan ? _bukaPembayaran : null,
            ),
          ),
        ],
      ),
    );
  }

  // Menu bawah yang mengambang
  Widget _menuBawah() {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(34),
        boxShadow: bayangan,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(34),
        child: MediaQuery.removePadding(
          context: context,
          removeBottom: true,
          child: NavigationBar(
            selectedIndex: _halaman,
            onDestinationSelected: (i) {
              FocusScope.of(context).unfocus();
              setState(() => _halaman = i);
            },
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.home_outlined),
                selectedIcon: Icon(Icons.home_rounded),
                label: 'Beranda',
              ),
              NavigationDestination(
                icon: Icon(Icons.receipt_long_outlined),
                selectedIcon: Icon(Icons.receipt_long_rounded),
                label: 'Riwayat',
                tooltip: 'Riwayat Pesanan',
              ),
              NavigationDestination(
                icon: Icon(Icons.person_outline_rounded),
                selectedIcon: Icon(Icons.person_rounded),
                label: 'Akun',
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Tombol Kembali di HP membuka Beranda dulu sebelum keluar aplikasi
    return PopScope(
      canPop: _halaman == 0,
      onPopInvokedWithResult: (sudahKeluar, _) {
        if (!sudahKeluar) setState(() => _halaman = 0);
      },
      child: Scaffold(
        extendBody: true,
        bottomNavigationBar: DecoratedBox(
          // Isi halaman memudar di belakang bar
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              stops: [0, 0.4],
              colors: [Color(0x00F6F5F8), AppColors.latar],
            ),
          ),
          child: SafeArea(
            top: false,
            child: Align(
              heightFactor: 1,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (_halaman == 0) ...[_barTotal(), const SizedBox(height: 8)],
                      _menuBawah(),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        body: switch (_halaman) {
          0 => _beranda(),
          1 => RiwayatPage(onLihatMenu: () => setState(() => _halaman = 0)),
          _ => AkunPage(menu: _pilihanMenu, onLogout: _logout),
        },
      ),
    );
  }
}
