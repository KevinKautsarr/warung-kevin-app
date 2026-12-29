import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'akun_api.dart';
import 'app_colors.dart';
import 'dashboard_page.dart';
import 'google_akun.dart';
import 'komponen.dart';
import 'logo_google.dart';
import 'server.dart';
import 'tombol_google.dart' if (dart.library.js_interop) 'tombol_google_web.dart';
import 'update_user_page.dart';

// Halaman masuk dan daftar, akunnya tersimpan di database server
class LoginPage extends StatefulWidget {
  // Pesan dari halaman sebelumnya, misalnya saat sesi habis
  final String? pesan;

  const LoginPage({super.key, this.pesan});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _nama = TextEditingController();
  final _noHp = TextEditingController();
  final _alamat = TextEditingController();
  final _user = TextEditingController();
  final _password = TextEditingController();

  GlobalKey<FormState> _form = GlobalKey<FormState>();
  bool _daftar = false;
  bool _sibuk = false;
  late String? _pesan = widget.pesan;
  String? _salahUser;
  String? _salahPassword;

  @override
  void dispose() {
    for (final c in [_nama, _noHp, _alamat, _user, _password]) {
      c.dispose();
    }
    super.dispose();
  }

  void _hapusPesan() {
    if (_pesan == null && _salahUser == null && _salahPassword == null) return;
    setState(() => _pesan = _salahUser = _salahPassword = null);
  }

  void _gantiMode() {
    _hapusPesan();
    setState(() {
      _daftar = !_daftar;
      _form = GlobalKey<FormState>();
    });
  }

  // Mengirim isian ke server, lalu membuka dashboard jika berhasil
  Future<void> _kirim() async {
    if (_sibuk || !periksaForm(_form)) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _sibuk = true;
      _pesan = null;
    });
    try {
      if (_daftar) {
        await AkunApi.daftar(
          Profil(
            userId: _user.text.trim(),
            nama: _nama.text.trim(),
            noHp: rapikanNoHp(_noHp.text),
            alamat: _alamat.text.trim(),
          ),
          _password.text,
        );
      } else {
        await AkunApi.masuk(_user.text.trim(), _password.text);
      }
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const DashboardPage()),
      );
    } on ServerGagal catch (e) {
      if (!mounted) return;
      // Pesan ditampilkan di bawah kolom yang salah
      setState(() {
        _sibuk = false;
        switch (e.kode) {
          case 401:
            _salahPassword = e.pesan;
          case 409:
            _salahUser = e.pesan;
          default:
            _pesan = e.pesan;
        }
      });
    }
  }

  // Tombol Google di Android: pilih akun dulu, lalu kirim buktinya ke server
  Future<void> _tekanGoogle() async {
    setState(() {
      _sibuk = true;
      _pesan = null;
    });
    try {
      final idToken = await GoogleAkun.mintaIdToken();
      if (idToken != null) return await _masukGoogle(idToken);
      if (mounted) setState(() => _sibuk = false);
    } on ServerGagal catch (e) {
      if (mounted) _gagalGoogle(e.pesan);
    }
  }

  Future<void> _masukGoogle(String idToken) async {
    setState(() => _sibuk = true);
    try {
      final lengkap = await AkunApi.masukGoogle(idToken);
      if (!mounted) return;
      final navigator = Navigator.of(context);
      navigator.pushReplacement(MaterialPageRoute(builder: (_) => const DashboardPage()));
      if (!lengkap) {
        navigator.push(MaterialPageRoute(
          builder: (_) => const UpdateUserPage(
              pesan: 'Lengkapi nomor HP dan alamat agar pesanan bisa dikirim.'),
        ));
      }
    } on ServerGagal catch (e) {
      if (mounted) _gagalGoogle(e.pesan);
    }
  }

  void _gagalGoogle(String pesan) => setState(() {
        _sibuk = false;
        _pesan = pesan;
      });

  // Nama warung dan gambar ikan di bagian atas
  Widget _kepala() {
    return Padding(
      padding: EdgeInsets.fromLTRB(24, MediaQuery.paddingOf(context).top + 20, 16, 20),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Warung Kevin', style: Theme.of(context).textTheme.headlineMedium),
                const SizedBox(height: 4),
                const Text('Ikan bakar dan minuman segar', style: TextStyle(fontSize: 16)),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Image.asset('assets/images/ikan_api.png', width: 148, excludeFromSemantics: true),
        ],
      ),
    );
  }

  Widget _isiForm() {
    return Form(
      key: _form,
      child: AutofillGroup(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              _daftar ? 'Buat Akun Baru' : 'Selamat Datang',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 4),
            Text(
              _daftar
                  ? 'Nomor HP dan alamat dipakai untuk pengiriman'
                  : 'Masuk untuk memesan dan melihat riwayat',
              style: const TextStyle(color: AppColors.teksRedup),
            ),
            const SizedBox(height: 20),
            if (_pesan != null) KotakPesan(_pesan!),
            if (_daftar) ...[
              KolomIsian(
                controller: _nama,
                label: 'Nama Lengkap',
                ikon: Icons.badge_outlined,
                keyboard: TextInputType.name,
                isiOtomatis: const [AutofillHints.name],
                periksa: periksaNama,
              ),
              KolomIsian(
                controller: _noHp,
                label: 'Nomor HP',
                ikon: Icons.phone_outlined,
                keyboard: TextInputType.phone,
                isiOtomatis: const [AutofillHints.telephoneNumber],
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
            ],
            KolomIsian(
              controller: _user,
              label: 'Username',
              ikon: Icons.person_outline,
              kesalahan: _salahUser,
              onUbah: _hapusPesan,
              isiOtomatis: const [AutofillHints.username],
              periksa: _daftar
                  ? periksaUsername
                  : (nilai) => nilai.trim().isEmpty ? 'Username wajib diisi' : null,
            ),
            KolomIsian(
              controller: _password,
              label: 'Password',
              ikon: Icons.lock_outline,
              sandi: true,
              kesalahan: _salahPassword,
              onUbah: _hapusPesan,
              onSelesai: _kirim,
              isiOtomatis: [_daftar ? AutofillHints.newPassword : AutofillHints.password],
              bantuan: _daftar ? 'Minimal 8 karakter' : null,
              periksa: _daftar
                  ? periksaPassword
                  : (nilai) => nilai.isEmpty ? 'Password wajib diisi' : null,
            ),
            const SizedBox(height: 4),
            TombolUtama(
              teks: _daftar ? 'Daftar' : 'Masuk',
              sibuk: _sibuk,
              onTekan: _kirim,
            ),
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Row(
                children: [
                  Expanded(child: Divider()),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 12),
                    child: Text('atau', style: TextStyle(color: AppColors.teksRedup)),
                  ),
                  Expanded(child: Divider()),
                ],
              ),
            ),
            if (kIsWeb)
              tombolGoogleWeb(_masukGoogle)
            else
              TombolGaris(
                teks: 'Masuk dengan Google',
                gambar: const LogoGoogle(),
                onTekan: _sibuk ? null : _tekanGoogle,
              ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: _sibuk ? null : _gantiMode,
              child: Text(_daftar ? 'Punya akun? Login!' : 'Belum punya akun? Registrasi'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: Colors.white,
        body: SingleChildScrollView(
          child: ColoredBox(
            color: AppColors.persik,
            child: Column(
              children: [
                IsiTengah(child: _kepala()),
                Container(
                  width: double.infinity,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
                  ),
                  padding: EdgeInsets.fromLTRB(
                      24, 28, 24, 16 + MediaQuery.paddingOf(context).bottom),
                  child: IsiTengah(child: _isiForm()),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
