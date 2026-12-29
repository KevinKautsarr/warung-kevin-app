import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'akun_api.dart';
import 'app_colors.dart';
import 'dashboard_page.dart';
import 'google_akun.dart';
import 'komponen.dart';
import 'latar_hangat.dart';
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
          builder: (_) => const UpdateUserPage(pesan: pesanLengkapi),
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

  // Gambar ikan dan nama warung di atas lembar isian. Saat mendaftar dibuat
  // lebih pendek karena isiannya lebih banyak
  Widget _kepala() {
    final ikan = Hero(
      tag: 'ikan-api',
      child: Image.asset('assets/images/ikan_api.png',
          width: _daftar ? 96 : 176, excludeFromSemantics: true),
    );
    final nama = Text('Warung Kevin', style: Theme.of(context).textTheme.headlineSmall);
    return Padding(
      padding: EdgeInsets.fromLTRB(8, MediaQuery.paddingOf(context).top + 12, 8, 20),
      child: _daftar
          ? Row(
              children: [
                TextButton.icon(
                  onPressed: _sibuk ? null : _gantiMode,
                  icon: const Icon(Icons.arrow_back_rounded, size: 20),
                  label: const Text('Kembali'),
                  style: TextButton.styleFrom(foregroundColor: AppColors.teksUtama),
                ),
                const Spacer(),
                ikan,
                const SizedBox(width: 16),
              ],
            )
          : Column(children: [const SizedBox(height: 12), ikan, const SizedBox(height: 12), nama]),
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
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 4),
            Text(
              _daftar
                  ? 'Nomor HP dan alamat dipakai untuk pengiriman'
                  : 'Masuk untuk memesan dan melihat riwayat',
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.teksRedup),
            ),
            const SizedBox(height: 24),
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
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Row(
                children: [
                  const Expanded(child: Divider()),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 220),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Text(
                        // Tombol Google di browser hanya berupa ikon
                        '${_daftar ? 'atau daftar dengan' : 'atau masuk dengan'}${kIsWeb ? ' Google' : ''}',
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: AppColors.teksRedup),
                      ),
                    ),
                  ),
                  const Expanded(child: Divider()),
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

  // Isian berbentuk pil dan tombol bergradasi, khusus halaman ini
  ThemeData _tema(BuildContext context) {
    final tema = Theme.of(context);
    InputBorder pil(InputBorder? tepi) => (tepi! as OutlineInputBorder)
        .copyWith(borderRadius: BorderRadius.circular(28));
    final isian = tema.inputDecorationTheme;
    return tema.copyWith(
      inputDecorationTheme: isian.copyWith(
        fillColor: Colors.white,
        enabledBorder: pil(isian.enabledBorder),
        focusedBorder: pil(isian.focusedBorder),
        errorBorder: pil(isian.errorBorder),
        focusedErrorBorder: pil(isian.focusedErrorBorder),
        disabledBorder: pil(isian.disabledBorder),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: tema.elevatedButtonTheme.style?.copyWith(
          backgroundBuilder: (_, keadaan, child) => keadaan.contains(WidgetState.disabled)
              ? child!
              : Ink(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(colors: [Color(0xFFD64300), Color(0xFF9E2A00)]),
                  ),
                  child: child,
                ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      // Tombol Kembali HP di halaman Daftar membuka Masuk, tidak menutup aplikasi
      child: PopScope(
        canPop: !_daftar,
        onPopInvokedWithResult: (keluar, _) {
          if (!keluar && !_sibuk) _gantiMode();
        },
        child: Theme(
          data: _tema(context),
          child: Scaffold(
            backgroundColor: Colors.white,
            body: SingleChildScrollView(
              child: Stack(
                children: [
                  const Positioned(top: 0, left: 0, right: 0, height: 360, child: LatarHangat()),
                  Column(
                    children: [
                      IsiTengah(child: _kepala()),
                      Container(
                        width: double.infinity,
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.vertical(top: Radius.circular(36)),
                        ),
                        padding: EdgeInsets.fromLTRB(
                            24, 28, 24, 16 + MediaQuery.paddingOf(context).bottom),
                        child: IsiTengah(child: _isiForm()),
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
}
