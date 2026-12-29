import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'akun_api.dart';
import 'app_colors.dart';
import 'komponen.dart';
import 'ongkir_api.dart';
import 'pesanan_api.dart';
import 'pilih_ongkir.dart';
import 'product.dart';
import 'riwayat.dart';
import 'server.dart';
import 'status_pesanan_page.dart';

// Halaman pembayaran: pesanan, tujuan, kurir, dan metode bayar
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
  String? get _kurang {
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
      // Tanpa alamat akun, pesanan tetap bisa dibuat
    }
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
              const Expanded(child: JudulBagian('Pesanan')),
              TextButton(onPressed: _hapusPesanan, child: const Text('Hapus')),
            ],
          ),
          for (final item in widget.pesanan)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: Text('${item.jumlah} x ${item.nama}')),
                  const SizedBox(width: 12),
                  Text(formatRupiah(item.subtotal)),
                ],
              ),
            ),
          if (_ongkir != null)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: [
                  const Expanded(child: Text('Ongkos kirim')),
                  Text(formatRupiah(_ongkir!.biaya)),
                ],
              ),
            ),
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
            Text(
              '${profil.nama}, ${profil.noHp}\n${profil.alamat}',
              style: const TextStyle(color: AppColors.teksRedup),
            ),
            const SizedBox(height: 16),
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
          const JudulBagian('3. Metode bayar'),
          RadioGroup<MetodeBayar>(
            groupValue: _metode,
            onChanged: (metode) => setState(() => _metode = metode!),
            child: Column(
              children: [
                for (final metode in MetodeBayar.values)
                  RadioListTile<MetodeBayar>(
                    value: metode,
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      metode.nama,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(metode.keterangan),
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
          prefixIcon: Icon(Icons.payments),
        ),
      ),
      const SizedBox(height: 8),
      Wrap(
        spacing: 8,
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
    return Material(
      color: Colors.white,
      elevation: 8,
      child: SafeArea(
        child: Align(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (_kurang != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Text(
                        _kurang!,
                        style: const TextStyle(color: AppColors.teksRedup),
                      ),
                    ),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(_ongkir == null ? 'Total belum ongkir' : 'Total'),
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                formatRupiah(_totalBayar),
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.sekunder,
                                ),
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
            ),
          ),
        ),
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
        body: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: AbsorbPointer(
              absorbing: _sibuk,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(12),
                child: Column(
                  children: [
                    _bagianPesanan(),
                    _bagianPengiriman(),
                    _bagianMetode(),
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
