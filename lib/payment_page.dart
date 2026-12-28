import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'app_colors.dart';
import 'ongkir_api.dart';
import 'pesanan_api.dart';
import 'pilih_ongkir.dart';
import 'product.dart';
import 'riwayat.dart';
import 'server.dart';
import 'status_pesanan_page.dart';
import 'struk_kartu.dart';

// Halaman pembayaran dengan ringkasan pesanan, tombol cepat nominal, dan dialog sukses
class PaymentPage extends StatefulWidget {
  final int total;
  final List<ItemRiwayat> pesanan;

  const PaymentPage({
    super.key,
    required this.total,
    this.pesanan = const [],
  });

  @override
  State<PaymentPage> createState() => _PaymentPageState();
}

class _PaymentPageState extends State<PaymentPage> {
  final _bayarController = TextEditingController();

  // Flag untuk pencegahan penyimpanan ganda jika tombol bayar ditekan berulang
  bool _sudahDisimpan = false;

  // Perkiraan berat tiap porsi atau gelas dalam gram, untuk menghitung ongkir
  static const int _beratPerItem = 500;

  Tujuan? _tujuan;
  Ongkir? _ongkir;
  MetodeBayar _metode = MetodeBayar.midtrans;

  bool get _tunai => _metode == MetodeBayar.tunai;

  int get _berat =>
      widget.pesanan.fold<int>(0, (jumlah, i) => jumlah + i.jumlah) * _beratPerItem;

  // Total pembayaran sudah termasuk ongkir
  int get _totalBayar => widget.total + (_ongkir?.biaya ?? 0);

  int get _jumlahBayar => int.tryParse(_bayarController.text) ?? 0;
  int get _kembalian => _jumlahBayar - _totalBayar;

  @override
  void initState() {
    super.initState();
    // Bersihkan sisa SnackBar dari dashboard agar tidak tampil di halaman pembayaran
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        ScaffoldMessenger.of(context).clearSnackBars();
      }
    });
  }

  @override
  void dispose() {
    _bayarController.dispose();
    super.dispose();
  }

  void _ongkirDipilih(Tujuan? tujuan, Ongkir? ongkir) {
    setState(() {
      _tujuan = tujuan;
      _ongkir = ongkir;
      // Total berubah, jadi nominal uang perlu diisi ulang
      _bayarController.clear();
    });
  }

  // Mengirim pesanan ke server lalu membuka halaman status untuk membayar
  Future<void> _buatPesanan() async {
    if (_sudahDisimpan) return;
    setState(() => _sudahDisimpan = true);
    try {
      final prefs = await SharedPreferences.getInstance();
      final pesanan = await PesananApi.buat(
        items: widget.pesanan,
        tujuan: _tujuan!,
        ongkir: _ongkir!,
        pembeli: prefs.getString('nama') ?? '',
        metode: _metode,
      );
      final transaksi = Transaksi(
        id: pesanan.orderId,
        waktu: DateTime.now(),
        items: widget.pesanan,
        total: pesanan.total,
        ongkir: pesanan.ongkir,
        kurir: _ongkir!.nama,
        tujuan: _tujuan!.label,
        uangDiterima: 0,
        kembalian: 0,
        metode: _metode.kode,
        status: 'menunggu',
        linkBayar: pesanan.link,
      );
      // Disimpan sekarang agar pembayaran bisa dilanjutkan dari Riwayat Pesanan
      await RiwayatStorage.simpan(transaksi);
      if (!mounted) return;
      // Nilai true membuat dashboard mengosongkan keranjang
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => StatusPesananPage(transaksi: transaksi)),
        result: true,
      );
    } on ServerGagal catch (e) {
      if (!mounted) return;
      setState(() => _sudahDisimpan = false);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(e.pesan)));
    }
  }

  // Memproses pembayaran: bangun Transaksi, simpan ke riwayat SATU KALI saja, lalu tampilkan dialog sukses
  void _prosesBayar() {
    // Pencegahan penyimpanan ganda jika tombol ditekan berulang kali
    if (_sudahDisimpan) return;
    setState(() {
      _sudahDisimpan = true;
    });

    final transaksi = Transaksi(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      waktu: DateTime.now(),
      items: widget.pesanan,
      total: _totalBayar,
      ongkir: _ongkir!.biaya,
      kurir: _ongkir!.nama,
      tujuan: _tujuan!.label,
      uangDiterima: _jumlahBayar,
      kembalian: _kembalian,
    );

    // Simpan riwayat transaksi ke storage via SharedPreferences
    RiwayatStorage.simpan(transaksi);

    // Tampilkan dialog konfirmasi sukses pembayaran
    _tampilkanDialogSukses(transaksi);
  }

  // Dialog sukses pembayaran menampilkan kartu struk bergambar, tombol bagikan struk, dan tombol selesai
  void _tampilkanDialogSukses(Transaksi transaksi) {
    final GlobalKey kunciStruk = GlobalKey();
    bool sedangMenyiapkan = false;
    bool gagal = false;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Row(
          children: [
            Icon(Icons.check_circle, color: Colors.green, size: 28),
            SizedBox(width: 8),
            Flexible(
              child: Text('Pembayaran Berhasil', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
            ),
          ],
        ),
        // StrukKartu sebagai isi dialog yang dapat digulir bila panjang
        content: SizedBox(
          width: 320,
          child: SingleChildScrollView(
            child: RepaintBoundary(
              key: kunciStruk,
              child: StrukKartu(transaksi: transaksi),
            ),
          ),
        ),
        actions: [
          StatefulBuilder(
            builder: (ctx, setBtnState) {
              return Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Tombol Bagikan Struk
                  OutlinedButton.icon(
                    icon: sedangMenyiapkan
                        ? const SizedBox(
                            width: 14,
                            height: 14,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: AppColors.sekunder,
                            ),
                          )
                        : const Icon(Icons.share, size: 18),
                    label: Text(
                      sedangMenyiapkan
                          ? 'Menyiapkan...'
                          : (gagal ? 'Gagal, coba lagi' : 'Bagikan Struk'),
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                    ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.sekunder,
                      side: const BorderSide(color: AppColors.sekunder),
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    ),
                    onPressed: sedangMenyiapkan
                        ? null
                        : () async {
                            setBtnState(() {
                              sedangMenyiapkan = true;
                              gagal = false;
                            });
                            final berhasil = await bagikanStruk(kunciStruk);
                            try {
                              setBtnState(() {
                                sedangMenyiapkan = false;
                                gagal = !berhasil;
                              });
                            } catch (_) {}
                          },
                  ),
                  const SizedBox(width: 8),
                  // Tombol Selesai (mengosongkan pesanan dan kembali ke Dashboard)
                  ElevatedButton(
                    onPressed: () {
                      Navigator.pop(dialogContext);
                      Navigator.pop(context, true);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.utama,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    ),
                    child: const Text('Selesai'),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _barisBiaya(String label, String nilai) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: AppColors.teksUtama)),
          Text(
            nilai,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: AppColors.sekunder,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const textJudul = TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.bold,
      color: AppColors.sekunder,
    );

    // Ongkir harus dipilih dulu sebelum bisa membayar
    final bool bisaBayar =
        _ongkir != null && _totalBayar > 0 && (!_tunai || _kembalian >= 0);

    // Daftar menu yang dipesan untuk ditampilkan di ringkasan
    final itemDipesan = widget.pesanan;

    return Scaffold(
      backgroundColor: AppColors.latar,
      appBar: AppBar(
        title: const Text('Pembayaran'),
        centerTitle: true,
      ),
      // Konten rata atas dengan jarak 16 px dari AppBar, dibatasi lebar maks 480 px dan rata tengah horizontal
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
            child: Card(
              color: Colors.white,
              elevation: 2,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Ringkasan Pesanan (nama, jumlah x harga, subtotal)
                    if (itemDipesan.isNotEmpty) ...[
                      const Row(
                        children: [
                          Icon(Icons.receipt_long, color: AppColors.sekunder, size: 22),
                          SizedBox(width: 8),
                          Text('Ringkasan Pesanan', style: textJudul),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Container(
                        decoration: BoxDecoration(
                          color: AppColors.latar,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: Colors.orange.shade100),
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        child: Column(
                          children: itemDipesan.map((item) {
                            return Padding(
                              padding: const EdgeInsets.symmetric(vertical: 4),
                              child: Row(
                                children: [
                                  Expanded(
                                    flex: 3,
                                    child: Text(
                                      item.nama,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.teksUtama,
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    flex: 2,
                                    child: Text(
                                      '${item.jumlah} x ${formatRupiah(item.harga)}',
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: Colors.grey,
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    flex: 2,
                                    child: Text(
                                      formatRupiah(item.subtotal),
                                      textAlign: TextAlign.right,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: AppColors.sekunder,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                      const SizedBox(height: 20),
                    ],

                    // Pengiriman: pilihan ongkir dari RajaOngkir
                    const Row(
                      children: [
                        Icon(Icons.local_shipping, color: AppColors.sekunder, size: 22),
                        SizedBox(width: 8),
                        Text('Pengiriman', style: textJudul),
                      ],
                    ),
                    const SizedBox(height: 12),
                    PilihOngkir(
                      berat: _berat,
                      onDipilih: _ongkirDipilih,
                    ),
                    const SizedBox(height: 16),
                    _barisBiaya('Subtotal Pesanan', formatRupiah(widget.total)),
                    _barisBiaya(
                      'Ongkos Kirim',
                      _ongkir == null ? 'Belum dipilih' : formatRupiah(_ongkir!.biaya),
                    ),
                    const SizedBox(height: 16),

                    const Text('Total Transaksi', style: textJudul, textAlign: TextAlign.center),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      decoration: BoxDecoration(
                        color: AppColors.aksen,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        formatRupiah(_totalBayar),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: AppColors.teksUtama,
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Pilihan cara membayar
                    const Text('Metode Pembayaran', style: textJudul, textAlign: TextAlign.center),
                    RadioGroup<MetodeBayar>(
                      groupValue: _metode,
                      onChanged: (metode) => setState(() => _metode = metode!),
                      child: Column(
                        children: [
                          for (final metode in MetodeBayar.values)
                            RadioListTile<MetodeBayar>(
                              value: metode,
                              dense: true,
                              contentPadding: EdgeInsets.zero,
                              activeColor: AppColors.utama,
                              title: Text(
                                metode.nama,
                                style: const TextStyle(fontWeight: FontWeight.bold),
                              ),
                              subtitle: Text(metode.keterangan),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Nominal uang dan kembalian hanya untuk pembayaran tunai
                    if (_tunai) ...[
                      const Text('Jumlah Pembayaran', style: textJudul, textAlign: TextAlign.center),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _bayarController,
                        keyboardType: TextInputType.number,
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                        onChanged: (_) {
                          // Memperbarui tampilan secara otomatis saat nominal diketik
                          setState(() {});
                        },
                        decoration: const InputDecoration(
                          hintText: 'Masukkan nominal uang',
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.money, color: AppColors.sekunder),
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Tombol cepat nominal: Uang Pas, 50.000, 100.000
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        alignment: WrapAlignment.center,
                        children: [
                          ActionChip(
                            avatar: (_jumlahBayar == _totalBayar && _totalBayar > 0)
                                ? const Icon(Icons.check, size: 16, color: AppColors.sekunder)
                                : null,
                            label: const Text('Uang Pas'),
                            backgroundColor: AppColors.latar,
                            labelStyle: const TextStyle(
                              color: AppColors.sekunder,
                              fontWeight: FontWeight.bold,
                            ),
                            onPressed: () {
                              setState(() {
                                _bayarController.text = _totalBayar.toString();
                              });
                            },
                          ),
                          ActionChip(
                            label: const Text('Rp 50.000'),
                            backgroundColor: AppColors.latar,
                            labelStyle: const TextStyle(
                              color: AppColors.sekunder,
                              fontWeight: FontWeight.bold,
                            ),
                            onPressed: () {
                              setState(() {
                                _bayarController.text = '50000';
                              });
                            },
                          ),
                          ActionChip(
                            label: const Text('Rp 100.000'),
                            backgroundColor: AppColors.latar,
                            labelStyle: const TextStyle(
                              color: AppColors.sekunder,
                              fontWeight: FontWeight.bold,
                            ),
                            onPressed: () {
                              setState(() {
                                _bayarController.text = '100000';
                              });
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),

                      const Text('Kembalian', style: textJudul, textAlign: TextAlign.center),
                      const SizedBox(height: 8),
                      Text(
                        _jumlahBayar == 0
                            ? '-'
                            : (_kembalian >= 0
                                ? formatRupiah(_kembalian)
                                : 'Uang kurang ${formatRupiah(-_kembalian)}'),
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: (_kembalian < 0 && _jumlahBayar > 0)
                              ? Colors.red
                              : AppColors.sekunder,
                        ),
                      ),
                      const SizedBox(height: 24),
                    ],

                    // Teks petunjuk saat tombol Bayar belum aktif (nominal belum mencukupi/diisi)
                    if (!bisaBayar) ...[
                      Text(
                        _ongkir == null
                            ? 'Pilih ongkos kirim terlebih dahulu'
                            : 'Masukkan nominal uang untuk membayar',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.teksUtama.withAlpha(160),
                        ),
                      ),
                      const SizedBox(height: 8),
                    ],

                    // Tombol Bayar
                    ElevatedButton(
                      onPressed: (bisaBayar && !_sudahDisimpan)
                          ? (_tunai ? _prosesBayar : _buatPesanan)
                          : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.utama,
                        foregroundColor: Colors.white,
                        disabledBackgroundColor: Colors.grey.shade300,
                        disabledForegroundColor: Colors.grey.shade600,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: Text(
                        _tunai
                            ? 'Bayar'
                            : (_sudahDisimpan ? 'Memproses...' : 'Buat Pesanan'),
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Tombol Kembali ke Menu
                    OutlinedButton(
                      onPressed: () {
                        // Navigator pop kembali tanpa menyelesaikan transaksi
                        Navigator.pop(context, false);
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
                        'Kembali ke Menu',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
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
