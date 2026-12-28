import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';
import 'app_colors.dart';
import 'splash_screen.dart';

void main() {
  // SQLite di Chrome membutuhkan database factory khusus web
  if (kIsWeb) {
    databaseFactory = databaseFactoryFfiWeb;
  }
  runApp(const MyApp());
}

// Widget utama aplikasi Warung Kevin
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Warung Kevin',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        // Konfigurasi skema warna Bara & Laut
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.utama,
          secondary: AppColors.sekunder,
        ),
        scaffoldBackgroundColor: AppColors.latar,
        // Tema AppBar dengan teks putih tebal dan warna oranye bara
        appBarTheme: const AppBarTheme(
          backgroundColor: AppColors.utama,
          foregroundColor: Colors.white,
          centerTitle: true,
          elevation: 2,
          titleTextStyle: TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
          iconTheme: IconThemeData(color: Colors.white),
        ),
        // Tema tombol utama dengan latar oranye bara dan teks putih tebal
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.utama,
            foregroundColor: Colors.white,
            textStyle: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
      ),
      home: const SplashScreen(),
    );
  }
}
