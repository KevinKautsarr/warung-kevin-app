import 'package:flutter/material.dart';
import 'app_colors.dart';
import 'komponen.dart';
import 'ongkir_api.dart';
import 'product.dart';
import 'server.dart';

// Form pengiriman: mencari tujuan lalu memilih layanan kurir
class PilihOngkir extends StatefulWidget {
  final int berat;
  // Bernilai null untuk yang belum dipilih atau tidak berlaku lagi
  final void Function(Tujuan? tujuan, Ongkir? ongkir) onDipilih;

  const PilihOngkir({super.key, required this.berat, required this.onDipilih});

  @override
  State<PilihOngkir> createState() => _PilihOngkirState();
}

class _PilihOngkirState extends State<PilihOngkir> {
  Tujuan? _tujuan;
  Ongkir? _ongkir;
  List<Ongkir> _pilihan = [];
  String? _pesan;
  bool _memuat = false;
  // Nomor permintaan terakhir, agar jawaban yang terlambat diabaikan
  int _urutanCari = 0;
  int _urutanHitung = 0;

  Future<Iterable<Tujuan>> _cari(TextEditingValue nilai) async {
    final teks = nilai.text.trim();
    final urutan = ++_urutanCari;
    if (teks.length < 3 || teks == _tujuan?.label) return const [];
    // Menunggu pengguna berhenti mengetik agar kuota API tidak boros
    await Future.delayed(const Duration(milliseconds: 500));
    if (!mounted || urutan != _urutanCari) return const [];
    try {
      final hasil = await OngkirApi.cariTujuan(teks);
      if (!mounted || urutan != _urutanCari) return const [];
      setState(() => _pesan = hasil.isEmpty ? 'Lokasi tidak ditemukan' : null);
      return hasil;
    } on ServerGagal catch (e) {
      if (mounted && urutan == _urutanCari) setState(() => _pesan = e.pesan);
      return const [];
    }
  }

  // Menghitung ongkir setelah tujuan dipilih
  Future<void> _hitung(Tujuan tujuan) async {
    final urutan = ++_urutanHitung;
    setState(() {
      _tujuan = tujuan;
      _ongkir = null;
      _pilihan = [];
      _pesan = null;
      _memuat = true;
    });
    widget.onDipilih(tujuan, null);
    List<Ongkir> hasil = [];
    String? pesan;
    try {
      hasil = await OngkirApi.hitung(tujuan.id, widget.berat);
      if (hasil.isEmpty) pesan = 'Tidak ada kurir untuk tujuan ini';
    } on ServerGagal catch (e) {
      pesan = e.pesan;
    }
    if (!mounted || urutan != _urutanHitung) return;
    setState(() {
      _pilihan = hasil;
      _pesan = pesan;
      _memuat = false;
    });
  }

  // Tujuan diubah, jadi ongkir yang lama tidak berlaku lagi
  void _ubahTujuan() {
    _urutanHitung++;
    setState(() {
      _tujuan = null;
      _ongkir = null;
      _pilihan = [];
      _pesan = null;
      _memuat = false;
    });
    widget.onDipilih(null, null);
  }

  // Dipanggil dengan null untuk menampilkan lagi semua pilihan kurir
  void _pilih(Ongkir? ongkir) {
    setState(() => _ongkir = ongkir);
    widget.onDipilih(_tujuan, ongkir);
  }

  Widget _kolomCari() {
    return LayoutBuilder(
      builder: (context, ukuran) => Autocomplete<Tujuan>(
        displayStringForOption: (tujuan) => tujuan.label,
        optionsBuilder: _cari,
        onSelected: _hitung,
        fieldViewBuilder: (context, controller, focusNode, _) => Semantics(
          container: true,
          child: TextField(
            controller: controller,
            focusNode: focusNode,
            decoration: const InputDecoration(
              labelText: 'Kelurahan/Kecamatan Tujuan',
              helperText: 'Ketik minimal 3 huruf lalu pilih dari daftar',
              prefixIcon: Icon(Icons.location_on),
            ),
          ),
        ),
        optionsViewBuilder: (context, onSelected, daftar) => Align(
          alignment: Alignment.topLeft,
          child: Material(
            elevation: 4,
            color: Colors.white,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: 220,
                maxWidth: ukuran.maxWidth,
              ),
              child: ListView(
                padding: EdgeInsets.zero,
                shrinkWrap: true,
                children: [
                  for (final tujuan in daftar)
                    ListTile(
                      title: Text(tujuan.label),
                      onTap: () => onSelected(tujuan),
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const JudulBagian('1. Kirim ke'),
        if (_tujuan == null)
          _kolomCari()
        else
          BarisTerpilih(
            ikon: Icons.location_on,
            judul: _tujuan!.label,
            namaTombol: 'Ubah tujuan',
            onUbah: _ubahTujuan,
          ),
        const SizedBox(height: 20),
        const JudulBagian('2. Kurir'),
        if (_tujuan == null)
          const Text(
            'Pilih tujuan dulu untuk melihat ongkir',
            style: TextStyle(color: AppColors.teksRedup),
          ),
        if (_memuat)
          const Padding(
            padding: EdgeInsets.all(12),
            child: Center(child: CircularProgressIndicator()),
          ),
        if (_pesan != null)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(_pesan!, style: const TextStyle(color: AppColors.bahaya)),
          ),
        if (_pesan != null && _tujuan != null)
          TextButton(
            onPressed: () => _hitung(_tujuan!),
            child: const Text('Coba Lagi'),
          ),
        if (_ongkir != null)
          BarisTerpilih(
            ikon: Icons.local_shipping,
            judul: _ongkir!.nama,
            keterangan: formatRupiah(_ongkir!.biaya),
            namaTombol: 'Ubah kurir',
            onUbah: () => _pilih(null),
          )
        else if (_pilihan.isNotEmpty)
          RadioGroup<Ongkir>(
            groupValue: _ongkir,
            onChanged: _pilih,
            child: Column(
              children: [
                for (final ongkir in _pilihan)
                  RadioListTile<Ongkir>(
                    value: ongkir,
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      ongkir.nama,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(ongkir.estimasi.isEmpty
                        ? 'Estimasi tidak tersedia'
                        : 'Estimasi ${ongkir.estimasi}'),
                    secondary: Text(
                      formatRupiah(ongkir.biaya),
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: AppColors.sekunder,
                      ),
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}
