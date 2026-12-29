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

  // Urutan langkah pesanan, langkah yang sudah lewat diberi centang
  Widget _langkah() {
    final selesai = switch (_transaksi.status) { 'lunas' => 3, 'dicek' => 2, _ => 1 };
    const nama = ['Pesanan dibuat', 'Dibayar', 'Lunas'];
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < nama.length; i++)
          Expanded(
            child: Column(
              children: [
                Icon(
                  i < selesai ? Icons.check_circle : Icons.radio_button_unchecked,
                  color: i < selesai ? AppColors.sekunder : AppColors.teksRedup,
                  semanticLabel: i < selesai ? 'Selesai' : 'Belum',
                ),
                const SizedBox(height: 4),
                Text(
                  nama[i],
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontWeight: i < selesai ? FontWeight.bold : FontWeight.normal,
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
            TombolUtama(teks: 'Pilih Foto Bukti', ikon: Icons.photo_library, onTekan: _pilihBukti)
          else ...[
            TombolUtama(
                teks: 'Kirim Bukti Bayar', ikon: Icons.upload, sibuk: _sibuk, onTekan: _kirimBukti),
            TombolGaris(
                teks: 'Ganti Foto', ikon: Icons.photo_library, onTekan: _sibuk ? null : _pilihBukti),
          ],
        if (_midtrans && _transaksi.status == 'menunggu')
          TombolUtama(teks: 'Bayar Sekarang', ikon: Icons.open_in_new, onTekan: _bukaMidtrans),
        if (_transaksi.belumSelesai && !_perluBukti)
          TombolGaris(teks: 'Cek Status', ikon: Icons.refresh, sibuk: _sibuk, onTekan: _cekStatus),
        if (_transaksi.status == 'lunas') ...[
          TombolUtama(teks: 'Cetak Nota', ikon: Icons.print, onTekan: _cetak),
          TombolGaris(teks: 'Bagikan Struk', ikon: Icons.share, onTekan: _bagikan),
        ],
      ];

  Widget _rincian() {
    return KartuPutih(
      child: Column(
        children: [
          const Text('Total Pembayaran'),
          Text(
            formatRupiah(_transaksi.total),
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.bold,
              color: AppColors.utama,
            ),
          ),
          if (_transaksi.tunai)
            Text(
              'Uang ${formatRupiah(_transaksi.uangDiterima)}, '
              'kembali ${formatRupiah(_transaksi.kembalian)}',
              textAlign: TextAlign.center,
            ),
          const SizedBox(height: 4),
          SelectableText(
            'No. Pesanan ${_transaksi.id}',
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 12),
          ),
          const Divider(height: 24),
          for (final item in _transaksi.items)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Row(
                children: [
                  Expanded(child: Text('${item.jumlah} x ${item.nama}')),
                  const SizedBox(width: 12),
                  Text(formatRupiah(item.subtotal)),
                ],
              ),
            ),
          Row(
            children: [
              Expanded(child: Text('Ongkir ${_transaksi.kurir}')),
              const SizedBox(width: 12),
              Text(formatRupiah(_transaksi.ongkir)),
            ],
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
    return Scaffold(
      appBar: AppBar(title: const Text('Status Pesanan')),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Center(
                child: LencanaStatus(
                  status: _transaksi.status,
                  label: _transaksi.labelStatus,
                ),
              ),
              const SizedBox(height: 12),
              Text(_petunjuk, textAlign: TextAlign.center),
              const SizedBox(height: 16),
              _langkah(),
              const SizedBox(height: 16),
              if (_transaksi.status == 'lunas')
                RepaintBoundary(
                  key: _kunciStruk,
                  child: StrukKartu(transaksi: _transaksi),
                )
              else
                _rincian(),
              if (_perluBukti && _isiBukti != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.memory(
                      _isiBukti!,
                      height: 200,
                      fit: BoxFit.contain,
                      semanticLabel: 'Foto bukti bayar',
                      errorBuilder: (_, _, _) =>
                          const Text('File ini bukan gambar', textAlign: TextAlign.center),
                    ),
                  ),
                ),
              for (final tombol in _tombol)
                Padding(padding: const EdgeInsets.only(top: 12), child: tombol),
            ],
          ),
        ),
      ),
    );
  }
}
