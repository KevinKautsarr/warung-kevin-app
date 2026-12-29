import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'sesi.dart';
import 'app_colors.dart';
import 'dashboard_page.dart';
import 'latar_hangat.dart';
import 'login_page.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _gerak = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1800),
  );

  // Seperlima waktu terakhir diam agar tulisan sempat dibaca.
  // Api menyala dari bawah ke atas, disusul tulisan satu per satu
  late final Animation<double> _nyala = _bagian(0, 0.42);
  late final Animation<double> _sambutan = _bagian(0.25, 0.54);
  late final Animation<double> _nama = _bagian(0.32, 0.67);
  late final Animation<double> _slogan = _bagian(0.46, 0.8);

  bool _sudahMulai = false;

  Animation<double> _bagian(double awal, double akhir) => CurvedAnimation(
        parent: _gerak,
        curve: Interval(awal, akhir, curve: Curves.easeOutQuart),
      );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_sudahMulai) return;
    _sudahMulai = true;
    precacheImage(const AssetImage('assets/images/ikan_api.png'), context);
    _mulai();
  }

  // Sesi login dibaca bersamaan dengan animasi, seluruhnya paling lama 2 detik
  Future<void> _mulai() async {
    final sesi = Sesi.muat();
    // Hormati pengaturan HP yang mematikan animasi
    if (MediaQuery.disableAnimationsOf(context)) {
      _gerak.value = 1;
    } else {
      await _gerak.forward();
    }
    await sesi;
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 550),
        pageBuilder: (_, _, _) =>
            Sesi.token != null ? const DashboardPage() : const LoginPage(),
        transitionsBuilder: (_, animasi, _, child) => FadeTransition(
          opacity: CurvedAnimation(parent: animasi, curve: Curves.easeOut),
          child: child,
        ),
      ),
    );
  }

  @override
  void dispose() {
    _gerak.dispose();
    super.dispose();
  }

  // Tulisan muncul sambil naik sedikit
  Widget _muncul(Animation<double> animasi, Widget child) => FadeTransition(
        opacity: animasi,
        child: SlideTransition(
          position: Tween(begin: const Offset(0, 0.6), end: Offset.zero).animate(animasi),
          child: child,
        ),
      );

  @override
  Widget build(BuildContext context) {
    final huruf = Theme.of(context).textTheme;
    final lebar = min(MediaQuery.sizeOf(context).width * 0.68, 320.0);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: AppColors.persik,
        body: Stack(
          fit: StackFit.expand,
          children: [
            FadeTransition(opacity: _nyala, child: const LatarHangat()),
            CustomPaint(painter: _PercikanBara(_gerak)),
            SafeArea(
              child: Center(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AnimatedBuilder(
                        animation: _nyala,
                        builder: (_, gambar) => ClipRect(
                          clipper: _DariBawah(_nyala.value),
                          child: Transform.scale(
                            scaleY: 0.8 + 0.2 * _nyala.value,
                            alignment: Alignment.bottomCenter,
                            child: gambar,
                          ),
                        ),
                        // Gambar ini terbang ke tempatnya di halaman Masuk
                        child: Hero(
                          tag: 'ikan-api',
                          child: Image.asset(
                            'assets/images/ikan_api.png',
                            width: lebar,
                            excludeFromSemantics: true,
                          ),
                        ),
                      ),
                      const SizedBox(height: 32),
                      _muncul(
                        _sambutan,
                        Text('Selamat Datang di', style: huruf.titleMedium),
                      ),
                      const SizedBox(height: 4),
                      _muncul(
                        _nama,
                        Text(
                          'Warung Kevin',
                          style: huruf.headlineMedium?.copyWith(
                            fontSize: 44,
                            height: 1.1,
                            fontWeight: FontWeight.w900,
                            letterSpacing: -1.2,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      _muncul(
                        _slogan,
                        Text(
                          'Ikan Bakar Segar',
                          style: huruf.titleMedium?.copyWith(color: AppColors.utamaTua),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Menampilkan gambar mulai dari bawah, seperti api yang membesar
class _DariBawah extends CustomClipper<Rect> {
  const _DariBawah(this.bagian);

  final double bagian;

  @override
  Rect getClip(Size size) =>
      Rect.fromLTRB(0, size.height * (1 - bagian), size.width, size.height);

  @override
  bool shouldReclip(_DariBawah lama) => lama.bagian != bagian;
}

// Percikan bara yang naik dari api lalu padam sebelum splash selesai
class _PercikanBara extends CustomPainter {
  _PercikanBara(this.gerak) : super(repaint: gerak);

  final Animation<double> gerak;

  // (posisi mendatar, saat mulai, tinggi naik, jari-jari)
  static const _titik = [
    (-0.24, 0.20, 0.34, 3.5),
    (-0.13, 0.32, 0.42, 2.5),
    (-0.04, 0.14, 0.46, 4.0),
    (0.05, 0.38, 0.38, 3.0),
    (0.12, 0.24, 0.48, 2.5),
    (0.20, 0.30, 0.36, 4.0),
    (0.28, 0.16, 0.30, 2.5),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    for (final (x, mulai, naik, jari) in _titik) {
      final t = ((gerak.value - mulai) / 0.55).clamp(0.0, 1.0);
      if (t == 0 || t == 1) continue;
      final jalan = Curves.easeOut.transform(t);
      canvas.drawCircle(
        Offset(
          size.width * (0.5 + x) + sin(t * pi * 2 + x * 20) * 6,
          size.height * (0.46 - naik * jalan),
        ),
        jari * (1 - t * 0.5),
        Paint()..color = AppColors.utama.withValues(alpha: sin(t * pi) * 0.8),
      );
    }
  }

  @override
  bool shouldRepaint(_PercikanBara lama) => lama.gerak != gerak;
}
