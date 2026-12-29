import 'package:flutter/material.dart';
import 'akun_api.dart';
import 'komponen.dart';
import 'server.dart';

// Petunjuk untuk akun Google yang belum punya data pengiriman
const pesanLengkapi =
    'Lengkapi nomor HP dan alamat agar pesanan bisa dikirim. '
    'Cukup diisi sekali.';

// Halaman untuk mengubah username, password, dan data pengiriman di server
class UpdateUserPage extends StatefulWidget {
  // Petunjuk di atas form, misalnya untuk akun Google yang baru dibuat
  final String? pesan;

  const UpdateUserPage({super.key, this.pesan});

  @override
  State<UpdateUserPage> createState() => _UpdateUserPageState();
}

class _UpdateUserPageState extends State<UpdateUserPage> {
  final _form = GlobalKey<FormState>();
  final _user = TextEditingController();
  final _passwordLama = TextEditingController();
  final _passwordBaru = TextEditingController();
  final _nama = TextEditingController();
  final _noHp = TextEditingController();
  final _alamat = TextEditingController();

  // Saat melengkapi data, username dan password tidak perlu ditanyakan
  bool get _hanyaPengiriman => widget.pesan != null;

  Profil? _profil;
  bool _sibuk = false;
  String? _gagalMuat;
  late String? _pesan = widget.pesan;
  String? _salahUser;
  String? _salahPassword;

  @override
  void initState() {
    super.initState();
    _muat();
  }

  @override
  void dispose() {
    for (final c in [_user, _passwordLama, _passwordBaru, _nama, _noHp, _alamat]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _muat() async {
    setState(() => _gagalMuat = null);
    try {
      final profil = await AkunApi.profil();
      if (!mounted) return;
      _user.text = profil.userId;
      _nama.text = profil.nama;
      _noHp.text = profil.noHp;
      _alamat.text = profil.alamat;
      setState(() => _profil = profil);
    } on SesiHabis {
      return;
    } on ServerGagal catch (e) {
      if (mounted) setState(() => _gagalMuat = e.pesan);
    }
  }

  void _hapusPesan() {
    if (_pesan == null && _salahUser == null && _salahPassword == null) return;
    setState(() => _pesan = _salahUser = _salahPassword = null);
  }

  // Password lama hanya diperlukan untuk mengganti username atau password
  String? _periksaPasswordLama(String nilai) {
    final ganti = _passwordBaru.text.isNotEmpty || _user.text.trim() != _profil!.userId;
    return _profil!.punyaPassword && ganti && nilai.isEmpty
        ? 'Isi password lama untuk mengganti username atau password'
        : null;
  }

  Future<void> _simpan() async {
    if (_sibuk || !periksaForm(_form)) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _sibuk = true;
      _pesan = null;
    });
    try {
      await AkunApi.ubah(
        Profil(
          userId: _user.text.trim(),
          nama: _nama.text.trim(),
          noHp: rapikanNoHp(_noHp.text),
          alamat: _alamat.text.trim(),
        ),
        passwordLama: _passwordLama.text,
        passwordBaru: _passwordBaru.text,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Data akun berhasil diperbarui')));
      Navigator.pop(context);
    } on SesiHabis {
      return;
    } on ServerGagal catch (e) {
      if (!mounted) return;
      setState(() {
        _sibuk = false;
        switch (e.kode) {
          case 403:
            _salahPassword = e.pesan;
          case 409:
            _salahUser = e.pesan;
          default:
            _pesan = e.pesan;
        }
      });
    }
  }

  Widget _isiForm() {
    return Form(
      key: _form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_pesan != null)
            KotakPesan(_pesan!, status: _pesan == widget.pesan ? 'dicek' : 'gagal'),
          if (!_hanyaPengiriman) ...[
            const JudulBagian('Username dan password'),
            KolomIsian(
              controller: _user,
              label: 'Username',
              ikon: Icons.person_outline,
              kesalahan: _salahUser,
              onUbah: _hapusPesan,
              // Username lama yang tidak diubah tetap boleh dipakai
              periksa: (nilai) => nilai.trim() == _profil!.userId ? null : periksaUsername(nilai),
            ),
            if (_profil!.punyaPassword)
              KolomIsian(
                controller: _passwordLama,
                label: 'Password Lama',
                ikon: Icons.lock_outline,
                sandi: true,
                kesalahan: _salahPassword,
                onUbah: _hapusPesan,
                periksa: _periksaPasswordLama,
              ),
            KolomIsian(
              controller: _passwordBaru,
              label: 'Password Baru',
              ikon: Icons.lock_reset,
              sandi: true,
              bantuan: _profil!.punyaPassword
                  ? 'Kosongkan jika tidak ingin diganti'
                  : 'Boleh dikosongkan, Anda masuk dengan Google',
              periksa: (nilai) => nilai.isEmpty ? null : periksaPassword(nilai),
            ),
            const SizedBox(height: 16),
          ],
          const JudulBagian('Data pengiriman'),
          KolomIsian(
            controller: _nama,
            label: 'Nama Lengkap',
            ikon: Icons.badge_outlined,
            keyboard: TextInputType.name,
            periksa: periksaNama,
          ),
          KolomIsian(
            controller: _noHp,
            label: 'Nomor HP',
            ikon: Icons.phone_outlined,
            keyboard: TextInputType.phone,
            periksa: periksaNoHp,
          ),
          KolomIsian(
            controller: _alamat,
            label: 'Alamat',
            ikon: Icons.home_outlined,
            keyboard: TextInputType.streetAddress,
            baris: 3,
            periksa: periksaAlamat,
          ),
          TombolUtama(
            teks: _hanyaPengiriman ? 'Simpan' : 'Update',
            sibuk: _sibuk,
            onTekan: _simpan,
          ),
          const SizedBox(height: 12),
          TombolGaris(
            teks: _hanyaPengiriman ? 'Nanti Saja' : 'Cancel',
            onTekan: _sibuk ? null : () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_hanyaPengiriman ? 'Lengkapi Data' : 'Update User & Password')),
      body: _gagalMuat != null
          ? KeadaanKosong(
              ikon: Icons.cloud_off_rounded,
              judul: 'Data akun gagal dimuat',
              pesan: _gagalMuat!,
              tombol: 'Coba Lagi',
              onTekan: _muat,
            )
          : IsiTengah(
              child: SingleChildScrollView(
                padding: jarakHalaman(context),
                child: _profil == null
                    ? const Column(children: [Kerangka(tinggi: 260), Kerangka(tinggi: 260)])
                    : KartuPutih(child: _isiForm()),
              ),
            ),
    );
  }
}
