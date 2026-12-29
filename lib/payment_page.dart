import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'akun_api.dart';
import 'app_colors.dart';
import 'gambar_produk.dart';
import 'komponen.dart';
import 'ongkir_api.dart';
import 'pesanan_api.dart';
import 'pilih_ongkir.dart';
import 'product.dart';
import 'riwayat.dart';
import 'server.dart';
import 'status_pesanan_page.dart';
import 'update_user_page.dart';

// Halaman pembayaran: pesanan, tujuan, kurir, dan metode bayar
class PaymentPage extends StatefulWidget {
  final int total;
  final List<ItemRiwayat> pesanan;
  // Alamat foto per kode produk
  final Map<String, String> gambar;

  const PaymentPage({
    super.key,
    required this.total,
    this.pesanan = const [],
    this.gambar = const {},
  });

  @override
  State<PaymentPage> createState() => _PaymentPageState();
}

class _PaymentPageState extends State<PaymentPage> {
  // Perkiraan berat tiap porsi atau gelas dalam gram, untuk menghitung ongkir
  static const int _beratPerItem = 500;

  final _bayarController = TextEditingController();
  Profil? _profil;
  Tujuan? _tujuan;
  Ongkir? _ongkir;
  MetodeBayar _metode = MetodeBayar.midtrans;
  bool _sibuk = false;

  // Kunci membuat server mengenali pesanan yang dikirim ulang saat sinyal putus
  String _kunci = '';
  String _isiTerakhir = '';

  bool get _tunai => _metode == MetodeBayar.tunai;

  int get _berat =>
      widget.pesanan.fold<int>(0, (jumlah, i) => jumlah + i.jumlah) * _beratPerItem;

  // Total pembayaran sudah termasuk ongkir
  int get _totalBayar => widget.total + (_ongkir?.biaya ?? 0);

  int get _jumlahBayar => int.tryParse(_bayarController.text) ?? 0;
  int get _kembalian => _jumlahBayar - _totalBayar;

  // Hal yang masih kurang sebelum pesanan bisa dibuat, null jika sudah lengkap
  bool get _belumLengkap => _profil != null && !_profil!.lengkap;

  String? get _kurang {
    if (_belumLengkap) return 'Lengkapi nomor HP dan alamat dulu';
    if (_tujuan == null) return 'Pilih tujuan pengiriman dulu';
    if (_ongkir == null) return 'Pilih kurir dulu';
    if (_tunai && _kembalian < 0) return 'Isi jumlah uang tunai dulu';
    return null;
  }

  @override
  void initState() {
    super.initState();
    _muatProfil();
  }

  @override
  void dispose() {
    _bayarController.dispose();
    super.dispose();
  }

  // Alamat akun ditampilkan agar pembeli bisa memeriksanya sebelum memesan
  Future<void> _muatProfil() async {
    try {
      final profil = await AkunApi.profil();
      if (mounted) setState(() => _profil = profil);
    } on ServerGagal {
      // Alamat tidak tampil, tetapi server tetap memeriksanya saat memesan
    }
  }

  Future<void> _lengkapiData() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const UpdateUserPage(pesan: pesanLengkapi)),
    );
    if (mounted) await _muatProfil();
  }

  void _ongkirDipilih(Tujuan? tujuan, Ongkir? ongkir) {
    setState(() {
      _tujuan = tujuan;
      _ongkir = ongkir;
      // Total berubah, jadi nominal uang perlu diisi ulang
      _bayarController.clear();
    });
  }

  // Kunci hanya diganti jika isi pesanannya berubah
  String _kunciPesanan() {
    final isi = '${_tujuan!.id}|${_ongkir!.nama}|${_metode.kode}|$_jumlahBayar';
    if (isi != _isiTerakhir) {
      final acak = Random.secure();
      _isiTerakhir = isi;
      _kunci = [
        for (var i = 0; i < 16; i++) acak.nextInt(256).toRadixString(16).padLeft(2, '0'),
      ].join();
    }
    return _kunci;
  }

  // Mengirim pesanan ke server lalu membuka halaman status
  Future<void> _buatPesanan() async {
    if (_sibuk || _kurang != null) return;
    FocusScope.of(context).unfocus();
    final kunci = _kunciPesanan();
    setState(() => _sibuk = true);
    try {
      final transaksi = await PesananApi.buat(
        items: widget.pesanan,
        tujuan: _tujuan!,
        ongkir: _ongkir!,
        metode: _metode,
        kunci: kunci,
        dibayar: _tunai ? _jumlahBayar : 0,
      );
      if (!mounted) return;
      // Nilai true membuat dashboard mengosongkan keranjang
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => StatusPesananPage(transaksi: transaksi)),
        result: true,
      );
    } on SesiHabis {
      return;
    } on ServerGagal catch (e) {
      if (!mounted) return;
      setState(() => _sibuk = false);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(e.pesan)));
    }
  }

  // Mengosongkan keranjang lalu kembali ke dashboard
  Future<void> _hapusPesanan() async {
    final yakin = await tanya(
      context,
      judul: 'Hapus pesanan ini?',
      pesan: 'Semua menu yang dipilih dikeluarkan dari pesanan.',
      tombol: 'Hapus Pesanan',
    );
    if (yakin && mounted) Navigator.pop(context, true);
  }

  Widget _bagianPesanan() {
    return KartuPutih(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text('Pesanan', style: Theme.of(context).textTheme.titleMedium),
              ),
              TextButton.icon(
                onPressed: _hapusPesanan,
                icon: const Icon(Icons.delete_outline_rounded, size: 20),
                label: const Text('Hapus'),
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.bahaya,
                  backgroundColor: AppColors.bahayaLembut,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          for (final item in widget.pesanan)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: SizedBox.square(
                      dimension: 60,
                      child: GambarProduk(
                        gambar: widget.gambar[item.kode] ?? '',
                        ukuranIkon: 26,
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(item.nama, style: const TextStyle(fontWeight: FontWeight.w600)),
                        Text(
                          '${item.jumlah} x ${formatRupiah(item.harga)}',
                          style: const TextStyle(color: AppColors.teksRedup),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    formatRupiah(item.subtotal),
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  // Rincian biaya, totalnya selalu tampil di bar bawah
  Widget _bagianRingkasan() {
    Widget baris(String kiri, String kanan) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(
            children: [
              Expanded(child: Text(kiri, style: const TextStyle(color: AppColors.teksRedup))),
              const SizedBox(width: 12),
              Text(kanan, style: const TextStyle(fontWeight: FontWeight.w700)),
            ],
          ),
        );
    return KartuPutih(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const JudulBagian('Ringkasan pesanan'),
          baris('Subtotal', formatRupiah(widget.total)),
          baris('Ongkos kirim', formatRupiah(_ongkir!.biaya)),
        ],
      ),
    );
  }

  Widget _bagianPengiriman() {
    final profil = _profil;
    return KartuPutih(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (profil != null) ...[
            const JudulBagian('Penerima'),
            if (_belumLengkap)
              TombolGaris(
                teks: 'Lengkapi Nomor HP dan Alamat',
                ikon: Icons.edit_location_alt_outlined,
                onTekan: _lengkapiData,
              )
            else
              Row(
              children: [
                const IkonBulat(Icons.person_rounded),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${profil.nama}, ${profil.noHp}',
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      Text(profil.alamat, style: const TextStyle(color: AppColors.teksRedup)),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
          ],
          PilihOngkir(berat: _berat, onDipilih: _ongkirDipilih),
        ],
      ),
    );
  }

  Widget _bagianMetode() {
    return KartuPutih(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const JudulBagian('Metode bayar'),
          RadioGroup<MetodeBayar>(
            groupValue: _metode,
            onChanged: (metode) => setState(() => _metode = metode!),
            child: Column(
              children: [
                for (final metode in MetodeBayar.values)
                  KotakPilihan(
                    nilai: metode,
                    terpilih: metode == _metode,
                    judul: metode.nama,
                    keterangan: metode.keterangan,
                  ),
              ],
            ),
          ),
          if (_tunai) ..._isianTunai(),
        ],
      ),
    );
  }

  // Nominal uang dan kembalian hanya untuk pembayaran tunai
  List<Widget> _isianTunai() {
    final nominal = {'Uang Pas': _totalBayar, for (final n in [50000, 100000]) formatRupiah(n): n};
    return [
      const SizedBox(height: 12),
      TextField(
        controller: _bayarController,
        keyboardType: TextInputType.number,
        inputFormatters: [
          FilteringTextInputFormatter.digitsOnly,
          LengthLimitingTextInputFormatter(9),
        ],
        onChanged: (_) => setState(() {}),
        decoration: const InputDecoration(
          labelText: 'Jumlah uang',
          prefixIcon: Icon(Icons.payments_outlined),
        ),
      ),
      const SizedBox(height: 8),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final MapEntry(:key, :value) in nominal.entries)
            ActionChip(
              label: Text(key),
              onPressed: () => setState(() => _bayarController.text = '$value'),
            ),
        ],
      ),
      if (_jumlahBayar > 0) ...[
        const SizedBox(height: 12),
        if (_kembalian < 0)
          Text(
            'Uang kurang ${formatRupiah(-_kembalian)}',
            style: const TextStyle(color: AppColors.bahaya, fontWeight: FontWeight.bold),
          )
        else
          Row(
            children: [
              const Expanded(child: Text('Kembalian')),
              Text(
                formatRupiah(_kembalian),
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ],
          ),
      ],
    ];
  }

  // Total dan tombol selalu terlihat di bawah layar
  Widget _barBawah() {
    return BarBawah(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_kurang != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                children: [
                  const Icon(Icons.info_outline_rounded, size: 18, color: AppColors.utama),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(_kurang!, style: const TextStyle(color: AppColors.teksRedup)),
                  ),
                ],
              ),
            ),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _ongkir == null ? 'Total belum ongkir' : 'Total',
                      style: const TextStyle(color: AppColors.teksRedup),
                    ),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        formatRupiah(_totalBayar),
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Flexible(
                child: TombolUtama(
                  teks: 'Buat Pesanan',
                  sibuk: _sibuk,
                  onTekan: _kurang == null ? _buatPesanan : null,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Halaman tidak bisa ditutup selama pesanan sedang dikirim
    return PopScope(
      canPop: !_sibuk,
      child: Scaffold(
        appBar: AppBar(title: const Text('Pembayaran')),
        bottomNavigationBar: _barBawah(),
        body: IsiTengah(
          child: AbsorbPointer(
            absorbing: _sibuk,
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
              child: Column(
                children: [
                  _bagianPesanan(),
                  _bagianPengiriman(),
                  _bagianMetode(),
                  if (_ongkir != null) _bagianRingkasan(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
