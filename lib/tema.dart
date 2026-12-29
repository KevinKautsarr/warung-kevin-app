import 'package:flutter/material.dart';
import 'app_colors.dart';

// Tema "Bara & Laut" yang dipakai semua halaman, selalu terang di semua HP
ThemeData temaWarung() {
  final bentukTombol =
      RoundedRectangleBorder(borderRadius: BorderRadius.circular(8));
  const teksTombol = TextStyle(fontSize: 16, fontWeight: FontWeight.bold);
  // Area sentuh minimal 48 dp
  const ukuranTombol = Size(64, 48);

  return ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.utama,
      primary: AppColors.utama,
      secondary: AppColors.sekunder,
      error: AppColors.bahaya,
      surface: Colors.white,
      onSurface: AppColors.teksUtama,
    ),
    scaffoldBackgroundColor: AppColors.latar,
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
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.utama,
        foregroundColor: Colors.white,
        minimumSize: ukuranTombol,
        shape: bentukTombol,
        textStyle: teksTombol,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.sekunder,
        side: const BorderSide(color: AppColors.sekunder),
        minimumSize: ukuranTombol,
        shape: bentukTombol,
        textStyle: teksTombol,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: AppColors.sekunder,
        minimumSize: ukuranTombol,
        textStyle: const TextStyle(fontWeight: FontWeight.bold),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
      prefixIconColor: AppColors.sekunder,
      suffixIconColor: AppColors.sekunder,
      helperStyle: const TextStyle(color: AppColors.teksRedup),
      // Pesan kesalahan panjang tidak boleh terpotong
      errorMaxLines: 3,
      helperMaxLines: 2,
    ),
    // Tanpa ini kartu bawaan Material 3 berwarna kemerahan
    cardTheme: const CardThemeData(color: Colors.white, elevation: 2),
    popupMenuTheme: const PopupMenuThemeData(
      color: Colors.white,
      surfaceTintColor: Colors.transparent,
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
    snackBarTheme: const SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: AppColors.teksUtama,
    ),
  );
}
