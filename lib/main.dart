import 'package:flutter/material.dart';
import 'login_page.dart';
import 'splash_screen.dart';
import 'tema.dart';

// Dipakai untuk kembali ke halaman Masuk dari mana saja saat sesi habis
final navigatorKey = GlobalKey<NavigatorState>();

void main() {
  runApp(const MyApp());
}

// Menutup semua halaman lalu membuka halaman Masuk
void keHalamanMasuk({String? pesan}) {
  navigatorKey.currentState?.pushAndRemoveUntil(
    MaterialPageRoute(builder: (_) => LoginPage(pesan: pesan)),
    (_) => false,
  );
}

// Widget utama aplikasi Warung Kevin
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Warung Kevin',
      debugShowCheckedModeBanner: false,
      navigatorKey: navigatorKey,
      theme: temaWarung(),
      home: const SplashScreen(),
    );
  }
}
