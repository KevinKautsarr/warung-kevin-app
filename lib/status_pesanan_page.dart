import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:url_launcher/url_launcher.dart';
import 'app_colors.dart';
import 'komponen.dart';
import 'kontak.dart';
import 'nota_pdf.dart';
import 'pesanan_api.dart';
import 'product.dart';
import 'riwayat.dart';
import 'server.dart';
import 'sesi.dart';
import 'struk_kartu.dart';

// Halaman untuk membayar pesanan dan melihat statusnya
class StatusPesananPage extends StatefulWidget {
  final Transaksi transaksi;

  const StatusPesananPage({super.key, required this.transaksi});

  @override
  State<StatusPesananPage> createState() => _StatusPesananPageState();
}

class _StatusPesananPageState extends State<StatusPesananPage> {
  late Transaksi _transaksi = widget.transaksi;
  late final AppLifecycleListener _pemantau;
  final GlobalKey _kunciStruk = GlobalKey();
  XFile? _bukti;
  Uint8List? _isiBukti;
  bool _sibuk = false;

  bool get _midtrans => _transaksi.metode == MetodeBayar.midtrans.kode;
  bool get _perluBukti =>
      _transaksi.metode == MetodeBayar.transfer.kode &&
      ['menunggu', 'ditolak'].contains(_transaksi.status);

  @override
  void initState() {
    super.initState();
    // Status dicek otomatis saat pembeli kembali dari halaman Midtrans
    _pemantau = AppLifecycleListener(onResume: () {
      if (_transaksi.belumSelesai && !_sibuk) _cekStatus(diam: true);
    });
    if (_perluBukti) _pulihkanBukti();
  }

  @override
  void dispose() {
    _pemantau.dispose();
    super.dispose();
  }

  void _pesan(String teks) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(teks)));
  }

  // Menjalankan proses ke server lalu menampilkan status barunya
  Future<void> _perbarui(Future<String> Function() proses, {bool diam = false}) async {
    setState(() => _sibuk = true);
    String? gagal;
    try {
      final status = await proses();
      if (mounted) setState(() => _transaksi = _transaksi.denganStatus(status));
    } on SesiHabis {
      return;
    } on ServerGagal catch (e) {
      gagal = e.pesan;
    }
    if (!mounted) return;
    setState(() => _sibuk = false);
    if (!diam) _pesan(gagal ?? 'Status: ${_transaksi.labelStatus}');
  }

  Future<void> _cekStatus({bool diam = false}) =>
      _perbarui(() => PesananApi.cekStatus(_transaksi.id), diam: diam);

  // Membuka halaman pembayaran Midtrans di browser
  Future<void> _bukaMidtrans() async {
    final berhasil = await launchUrl(
      Uri.parse(_transaksi.linkBayar),
      mode: LaunchMode.externalApplication,
    );
    if (!berhasil && mounted) _pesan('Halaman pembayaran gagal dibuka');
  }

  Future<void> _pakaiBukti(XFile file) async {
    final isi = await file.readAsBytes();
    if (!mounted) return;
    setState(() {
      _bukti = file;
      _isiBukti = isi;
    });
  }

  // Di HP ber-RAM kecil, Android bisa menutup aplikasi saat galeri terbuka.
  // Foto yang terlanjur dipilih diambil kembali di sini
  Future<void> _pulihkanBukti() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return;
    try {
      final hilang = await ImagePicker().retrieveLostData();
      if (hilang.file != null) await _pakaiBukti(hilang.file!);
    } catch (_) {
      // Tidak ada foto yang perlu dipulihkan
    }
  }

  Future<void> _pilihBukti() async {
    try {
      // Ukuran foto diperkecil agar tidak melebihi batas 2 MB di server
      final file = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 1280,
        maxHeight: 1280,
        imageQuality: 80,
      );
      if (file != null) await _pakaiBukti(file);
    } catch (_) {
      if (mounted) _pesan('Gambar gagal dibuka');
    }
  }

  Future<void> _kirimBukti() => _perbarui(
      () => PesananApi.kirimBukti(_transaksi.id, _isiBukti!, _bukti!.name));

  Future<void> _bagikan() async {
    if (!await bagikanStruk(_kunciStruk) && mounted) {
      _pesan('Struk gagal dibagikan');
    }
  }

  Future<void> _cetak() async {
    try {
      await cetakNota(_transaksi, Sesi.nama);
    } catch (_) {
      if (mounted) _pesan('Nota gagal dicetak');
    }
  }

  // Status, petunjuk, dan urutan langkah pesanan
  Widget _kepala() {
    final (latar, warna) = warnaStatus(_transaksi.status);
    return KartuPutih(
      child: Column(
        children: [
          IkonBulat(ikonStatus(_transaksi.status), ukuran: 72, latar: latar, warna: warna),
          const SizedBox(height: 14),
          Text(
            _transaksi.labelStatus,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 4),
          Text(
            _petunjuk,
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.teksRedup),
          ),
          const SizedBox(height: 24),
          _langkah(),
        ],
      ),
    );
  }

  // Langkah yang sudah lewat diberi centang dan garis berwarna
  Widget _langkah() {
    final selesai = switch (_transaksi.status) { 'lunas' => 3, 'dicek' => 2, _ => 1 };
    const nama = ['Dibuat', 'Dibayar', 'Lunas'];
    Widget garis(bool tampil, bool lewat) => Expanded(
          child: Container(
            height: 4,
            color: !tampil ? Colors.transparent : (lewat ? AppColors.utama : AppColors.garis),
          ),
        );
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < nama.length; i++)
          Expanded(
            child: Column(
              children: [
                Row(
                  children: [
                    garis(i > 0, i < selesai),
                    CircleAvatar(
                      radius: 17,
                      backgroundColor: i < selesai ? AppColors.utama : AppColors.garis,
                      child: Icon(
                        i < selesai ? Icons.check_rounded : Icons.circle,
                        size: i < selesai ? 20 : 10,
                        color: Colors.white,
                        semanticLabel: i < selesai ? 'Selesai' : 'Belum',
                      ),
                    ),
                    garis(i < nama.length - 1, i + 1 < selesai),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  nama[i],
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontWeight: i < selesai ? FontWeight.w700 : FontWeight.w400,
                    color: i < selesai ? AppColors.teksUtama : AppColors.teksRedup,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  // Petunjuk sesuai metode dan status pesanan
  String get _petunjuk => switch (_transaksi.status) {
        'lunas' => 'Pembayaran sudah diterima. Pesanan segera dikirim.',
        'dicek' => 'Bukti bayar sudah dikirim dan sedang dicek admin.',
        'ditolak' => 'Bukti bayar ditolak admin. Silakan kirim bukti yang benar.',
        'gagal' => 'Pembayaran gagal atau kedaluwarsa. Silakan buat pesanan baru.',
        _ when _transaksi.tunai =>
          'Bayar tunai ke Warung Kevin. Status menjadi Lunas setelah uangnya diterima admin.',
        _ => _midtrans
            ? 'Buka halaman pembayaran, lalu kembali ke sini setelah membayar.'
            : 'Transfer sesuai total ke rekening ini, lalu kirim foto buktinya.',
      };

  // Tombol sesuai langkah berikutnya, hanya satu yang menjadi tombol utama
  List<Widget> get _tombol => [
        if (_perluBukti)
          if (_isiBukti == null)
            TombolUtama(teks: 'Pilih Foto Bukti', ikon: Icons.photo_library_rounded, onTekan: _pilihBukti)
          else ...[
            TombolUtama(
                teks: 'Kirim Bukti Bayar', ikon: Icons.upload_rounded, sibuk: _sibuk, onTekan: _kirimBukti),
            TombolGaris(
                teks: 'Ganti Foto', ikon: Icons.photo_library_rounded, onTekan: _sibuk ? null : _pilihBukti),
          ],
        if (_midtrans && _transaksi.status == 'menunggu')
          TombolUtama(teks: 'Bayar Sekarang', ikon: Icons.open_in_new_rounded, onTekan: _bukaMidtrans),
        if (_transaksi.belumSelesai && !_perluBukti)
          TombolGaris(teks: 'Cek Status', ikon: Icons.refresh_rounded, sibuk: _sibuk, onTekan: _cekStatus),
        if (_transaksi.status == 'lunas') ...[
          TombolUtama(teks: 'Cetak Nota', ikon: Icons.print_rounded, onTekan: _cetak),
          TombolGaris(teks: 'Bagikan Struk', ikon: Icons.share_rounded, onTekan: _bagikan),
        ],
      ];

  Widget _rincian() {
    Widget baris(String kiri, int nilai) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: Text(kiri)),
              const SizedBox(width: 12),
              Text(formatRupiah(nilai), style: const TextStyle(fontWeight: FontWeight.w600)),
            ],
          ),
        );

    return KartuPutih(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const JudulBagian('Ringkasan pembayaran'),
          for (final item in _transaksi.items)
            baris('${item.jumlah} x ${item.nama}', item.subtotal),
          baris('Ongkir ${_transaksi.kurir}', _transaksi.ongkir),
          const Divider(height: 24),
          Row(
            children: [
              const Text('Total'),
              const SizedBox(width: 12),
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerRight,
                  child: Text(
                    formatRupiah(_transaksi.total),
                    style: Theme.of(context)
                        .textTheme
                        .headlineSmall
                        ?.copyWith(color: AppColors.utama),
                  ),
                ),
              ),
            ],
          ),
          if (_transaksi.tunai)
            Text(
              'Uang ${formatRupiah(_transaksi.uangDiterima)}, '
              'kembali ${formatRupiah(_transaksi.kembalian)}',
            ),
          const SizedBox(height: 8),
          SelectableText(
            'No. Pesanan ${_transaksi.id}',
            style: const TextStyle(fontSize: 12, color: AppColors.teksRedup),
          ),
          if (_perluBukti) ...[
            const Divider(height: 24),
            MuatKontak(
              isi: (kontak) => kontak.rekening.isEmpty
                  ? const Text(
                      'Rekening belum diisi admin. Hubungi warung lewat Call Center.',
                      textAlign: TextAlign.center,
                    )
                  : TeksSalin(
                      teks: kontak.rekening, disalin: kontak.rekening, nama: 'rekening'),
            ),
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tombol = _tombol;
    return Scaffold(
      appBar: AppBar(title: const Text('Status Pesanan')),
      // Tindakan berikutnya selalu terlihat tanpa menggulir
      bottomNavigationBar: tombol.isEmpty
          ? null
          : BarBawah(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 10,
                children: tombol,
              ),
            ),
      body: IsiTengah(
        child: Builder(
          builder: (context) => ListView(
            padding: jarakHalaman(context),
            children: [
              _kepala(),
              if (_perluBukti && _isiBukti != null)
                KartuPutih(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const JudulBagian('Foto bukti bayar'),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(18),
                        child: Image.memory(
                          _isiBukti!,
                          height: 200,
                          fit: BoxFit.contain,
                          semanticLabel: 'Foto bukti bayar',
                          errorBuilder: (_, _, _) =>
                              const Text('File ini bukan gambar', textAlign: TextAlign.center),
                        ),
                      ),
                    ],
                  ),
                ),
              if (_transaksi.status == 'lunas')
                Center(
                  child: RepaintBoundary(
                    key: _kunciStruk,
                    child: StrukKartu(transaksi: _transaksi),
                  ),
                )
              else
                _rincian(),
            ],
          ),
        ),
      ),
    );
  }
}
