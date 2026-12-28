import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:url_launcher/url_launcher.dart';
import 'app_colors.dart';
import 'pesanan_api.dart';
import 'product.dart';
import 'riwayat.dart';
import 'server.dart';
import 'struk_kartu.dart';

// Rekening contoh untuk transfer manual
const String rekeningTujuan = 'Bank Contoh 1234567890\na.n. Warung Kevin';

// Halaman untuk menyelesaikan pembayaran online atau transfer manual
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
      !_midtrans && ['menunggu', 'ditolak'].contains(_transaksi.status);

  @override
  void initState() {
    super.initState();
    // Status dicek otomatis saat pembeli kembali dari halaman Midtrans
    _pemantau = AppLifecycleListener(onResume: () {
      if (_transaksi.belumSelesai && !_sibuk) _cekStatus(diam: true);
    });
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

  // Menjalankan proses ke server lalu menyimpan status barunya di riwayat
  Future<void> _perbarui(Future<String> Function() proses, {bool diam = false}) async {
    setState(() => _sibuk = true);
    String? gagal;
    try {
      final baru = _transaksi.denganStatus(await proses());
      await RiwayatStorage.perbarui(baru);
      if (mounted) setState(() => _transaksi = baru);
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

  Future<void> _pilihBukti() async {
    try {
      // Ukuran foto diperkecil agar tidak melebihi batas 2 MB di server
      final file = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 1280,
        maxHeight: 1280,
        imageQuality: 80,
      );
      if (file == null) return;
      final isi = await file.readAsBytes();
      if (!mounted) return;
      setState(() {
        _bukti = file;
        _isiBukti = isi;
      });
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

  Widget _tombol(String teks, IconData ikon, VoidCallback? aksi, {bool utama = true}) {
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: FilledButton.icon(
        onPressed: _sibuk ? null : aksi,
        icon: Icon(ikon),
        label: Text(teks),
        style: FilledButton.styleFrom(
          backgroundColor: utama ? AppColors.utama : Colors.white,
          foregroundColor: utama ? Colors.white : AppColors.sekunder,
          side: utama ? null : const BorderSide(color: AppColors.sekunder),
          padding: const EdgeInsets.symmetric(vertical: 14),
        ),
      ),
    );
  }

  // Petunjuk sesuai metode dan status pesanan
  String get _petunjuk => switch (_transaksi.status) {
        'lunas' => 'Pembayaran sudah diterima. Pesanan segera dikirim.',
        'dicek' => 'Bukti bayar sudah dikirim dan sedang dicek admin.',
        'ditolak' => 'Bukti bayar ditolak admin. Silakan kirim bukti yang benar.',
        'gagal' => 'Pembayaran gagal atau kedaluwarsa. Silakan buat pesanan baru.',
        _ => _midtrans
            ? 'Buka halaman pembayaran, lalu kembali ke sini setelah membayar.'
            : 'Transfer sesuai total ke rekening ini, lalu kirim foto buktinya.',
      };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.latar,
      appBar: AppBar(title: const Text('Status Pesanan'), centerTitle: true),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Text(
                _transaksi.labelStatus,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: AppColors.sekunder,
                ),
              ),
              const SizedBox(height: 4),
              Text(_petunjuk, textAlign: TextAlign.center),
              const SizedBox(height: 16),
              if (_transaksi.status == 'lunas')
                RepaintBoundary(
                  key: _kunciStruk,
                  child: StrukKartu(transaksi: _transaksi),
                )
              else
                Card(
                  color: Colors.white,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        const Text('Total Pembayaran'),
                        Text(
                          formatRupiah(_transaksi.total),
                          style: const TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.bold,
                            color: AppColors.utama,
                          ),
                        ),
                        const SizedBox(height: 4),
                        SelectableText(
                          'No. Pesanan ${_transaksi.id}',
                          style: const TextStyle(fontSize: 12),
                        ),
                        if (_perluBukti) ...[
                          const Divider(height: 24),
                          const SelectableText(
                            rekeningTujuan,
                            textAlign: TextAlign.center,
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              if (_perluBukti) ...[
                if (_isiBukti != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: Image.memory(
                        _isiBukti!,
                        height: 200,
                        fit: BoxFit.contain,
                        errorBuilder: (_, _, _) =>
                            const Text('File ini bukan gambar', textAlign: TextAlign.center),
                      ),
                    ),
                  ),
                _tombol(_isiBukti == null ? 'Pilih Foto Bukti' : 'Ganti Foto',
                    Icons.photo_library, _pilihBukti, utama: _isiBukti == null),
                if (_isiBukti != null)
                  _tombol('Kirim Bukti Bayar', Icons.upload, _kirimBukti),
              ],
              if (_midtrans && _transaksi.status == 'menunggu')
                _tombol('Bayar Sekarang', Icons.open_in_new, _bukaMidtrans),
              if (_transaksi.belumSelesai && !_perluBukti)
                _tombol('Cek Status', Icons.refresh, _cekStatus, utama: false),
              if (_transaksi.status == 'lunas')
                _tombol('Bagikan Struk', Icons.share, _bagikan),
              if (_sibuk)
                const Padding(
                  padding: EdgeInsets.all(16),
                  child: Center(child: CircularProgressIndicator()),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
