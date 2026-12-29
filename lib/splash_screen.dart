import 'dart:async';
import 'package:flutter/material.dart';
import 'sesi.dart';
import 'app_colors.dart';
import 'dashboard_page.dart';
import 'login_page.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  // ─── Kontroler & Animasi ──────────────────────────────────────────────────
  late AnimationController _controller;

  // Logo: fade 0→1 dan scale 0.85→1.0 (Interval 0.0→0.55)
  late Animation<double> _logoFade;
  late Animation<double> _logoScale;

  // Teks "Warung Kevin": fade dan geser naik 16px (Interval 0.4→0.8)
  late Animation<double> _nameFade;
  late Animation<Offset> _nameSlide;

  // Teks "Selamat Datang" (Interval 0.4→0.8)
  late Animation<double> _greetFade;

  // Tagline "Ikan Bakar Segar" (Interval 0.6→1.0)
  late Animation<double> _tagFade;

  // Indikator progres dan versi (Interval 0.7→1.0)
  late Animation<double> _bottomFade;

  // Simpan future sesi agar bisa di-await paralel dengan animasi
  late Future<void> _sesiFuture;

  // Apakah precacheImage sudah dipanggil (untuk menghindari panggilan ganda)
  bool _imagePrecached = false;

  @override
  void initState() {
    super.initState();

    // Mulai muat sesi login BERSAMAAN dengan animasi (paralel)
    _sesiFuture = Sesi.muat();

    // ── Kontroler animasi: total 1,5 detik ──────────────────────────────────
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );

    // Logo fade
    _logoFade = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.55, curve: Curves.easeOut),
      ),
    );

    // Logo scale dengan easeOutBack untuk efek "melenting"
    _logoScale = Tween<double>(begin: 0.85, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.55, curve: Curves.easeOutBack),
      ),
    );

    // Teks sambutan
    _greetFade = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.4, 0.8, curve: Curves.easeOut),
      ),
    );

    // Nama toko: fade dan slide naik 16px
    _nameFade = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.4, 0.8, curve: Curves.easeOut),
      ),
    );
    _nameSlide = Tween<Offset>(
      begin: const Offset(0, 0.5), // ≈ 16px relatif terhadap tinggi teks
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.4, 0.8, curve: Curves.easeOut),
      ),
    );

    // Tagline muncul paling akhir
    _tagFade = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.6, 1.0, curve: Curves.easeOut),
      ),
    );

    // Progress bar & versi
    _bottomFade = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.7, 1.0, curve: Curves.easeOut),
      ),
    );

    // Mulai animasi, lalu navigasi segera setelah animasi + sesi keduanya selesai
    _mulaiSplash();
  }

  // Mulai animasi dan tunggu PARALEL: animasi selesai & sesi dimuat
  Future<void> _mulaiSplash() async {
    // Jalankan animasi (1,5 detik) dan sesi secara bersamaan (tipe eksplisit agar Dart tidak salah infer)
    await Future.wait<dynamic>([
      _controller.forward(),
      _sesiFuture,
    ]);

    // Tambah jeda singkat agar splash tidak terlalu kilat (total 2 detik)
    await Future.delayed(const Duration(milliseconds: 500));

    if (!mounted) return;
    _navigasi();
  }

  // Periksa status login lalu pindah halaman dengan FadeTransition 400 ms
  void _navigasi() {
    final bool sudahLogin = Sesi.token != null;

    Navigator.pushReplacement(
      context,
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 400),
        pageBuilder: (ctx, a1, a2) =>
            sudahLogin ? const DashboardPage() : const LoginPage(),
        // Efek fade halus saat berpindah halaman
        transitionsBuilder: (ctx2, anim, a3, child) =>
            FadeTransition(opacity: anim, child: child),
      ),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Pra-muat gambar logo agar tidak berkedip saat pertama tampil
    if (!_imagePrecached) {
      _imagePrecached = true;
      precacheImage(const AssetImage('assets/images/ikan_api.png'), context)
          .catchError((e) {
        debugPrint('[SplashScreen] precacheImage gagal: $e');
      });
    }
  }

  @override
  void dispose() {
    // Bersihkan kontroler animasi saat widget dihancurkan
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.persik,
      body: SafeArea(
        child: Stack(
          children: [
            // ── Konten utama di tengah ────────────────────────────────────
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // ── Logo + lingkaran berdenyut ─────────────────────────
                  SizedBox(
                    width: 260,
                    height: 260,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        // Logo dengan animasi fade + scale
                        FadeTransition(
                          opacity: _logoFade,
                          child: ScaleTransition(
                            scale: _logoScale,
                            child: Image.asset(
                              'assets/images/ikan_api.png',
                              width: 220,
                              // errorBuilder: tetap ada untuk fallback & debug
                              errorBuilder: (context, error, stackTrace) {
                                debugPrint(
                                  '[SplashScreen] Logo gagal dimuat: $error',
                                );
                                return const Icon(
                                  Icons.restaurant,
                                  size: 100,
                                  color: AppColors.teksUtama,
                                );
                              },
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // ── Teks sambutan kecil ───────────────────────────────
                  FadeTransition(
                    opacity: _greetFade,
                    child: const Text(
                      'Selamat Datang di',
                      style: TextStyle(
                        fontSize: 16,
                        color: AppColors.teksUtama,
                      ),
                    ),
                  ),

                  const SizedBox(height: 4),

                  // ── Nama toko: fade + slide naik ──────────────────────
                  FadeTransition(
                    opacity: _nameFade,
                    child: SlideTransition(
                      position: _nameSlide,
                      child: const Text(
                        'Warung Kevin',
                        style: TextStyle(
                          fontSize: 34,
                          fontWeight: FontWeight.w800,
                          color: AppColors.teksUtama,
                          letterSpacing: -0.5,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 8),

                  // ── Tagline kecil ─────────────────────────────────────
                  FadeTransition(
                    opacity: _tagFade,
                    child: Text(
                      'Ikan Bakar Segar',
                      style: TextStyle(
                        fontSize: 15,
                        color: AppColors.teksUtama,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // ── Progress bar tipis + versi di bagian bawah ───────────────
            Positioned(
              bottom: 32,
              left: 0,
              right: 0,
              child: FadeTransition(
                opacity: _bottomFade,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // LinearProgressIndicator lebar 120px, tinggi 3px
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: SizedBox(
                        width: 120,
                        height: 3,
                        child: LinearProgressIndicator(
                          backgroundColor:
                              AppColors.utama.withAlpha(40),
                          valueColor: const AlwaysStoppedAnimation<Color>(
                            AppColors.utama,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    // Label versi sangat kecil
                    Text(
                      'v1.0',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.teksUtama,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
