import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'app_colors.dart';

// Bayangan lembut untuk bagian yang mengambang
const List<BoxShadow> bayangan = [
  BoxShadow(color: Color(0x1F231F2A), blurRadius: 24, offset: Offset(0, 8)),
];

// Ukuran huruf seluruh aplikasi
const TextTheme _huruf = TextTheme(
  headlineMedium: TextStyle(fontSize: 28, fontWeight: FontWeight.w800, height: 1.2),
  headlineSmall: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, height: 1.25),
  titleLarge: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, height: 1.25),
  titleMedium: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, height: 1.3),
  titleSmall: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, height: 1.35),
  bodyLarge: TextStyle(fontSize: 16, height: 1.5),
  bodyMedium: TextStyle(fontSize: 14, height: 1.45),
  bodySmall: TextStyle(fontSize: 12, height: 1.4),
);

// Tema yang dipakai semua halaman, selalu terang di semua HP
ThemeData temaWarung() {
  const teksTombol = TextStyle(fontSize: 16, fontWeight: FontWeight.w700);
  // Area sentuh minimal 48 dp
  const ukuranTombol = Size(64, 52);
  const mati = Color(0xFFE6E3EA);
  const teksMati = Color(0xFF66616F);

  OutlineInputBorder tepi(Color warna, [double tebal = 1]) => OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: warna, width: tebal),
      );

  return ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.utama,
      primary: AppColors.utama,
      secondary: AppColors.teksUtama,
      error: AppColors.bahaya,
      surface: Colors.white,
      onSurface: AppColors.teksUtama,
      onSurfaceVariant: AppColors.teksRedup,
      outline: AppColors.garis,
    ),
    textTheme: _huruf.apply(
      bodyColor: AppColors.teksUtama,
      displayColor: AppColors.teksUtama,
    ),
    scaffoldBackgroundColor: AppColors.latar,
    textSelectionTheme: const TextSelectionThemeData(
      cursorColor: AppColors.utama,
      selectionColor: AppColors.persik,
      selectionHandleColor: AppColors.utama,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.latar,
      foregroundColor: AppColors.teksUtama,
      surfaceTintColor: Colors.transparent,
      centerTitle: true,
      elevation: 0,
      scrolledUnderElevation: 0,
      toolbarHeight: 64,
      leadingWidth: 68,
      systemOverlayStyle: SystemUiOverlayStyle.dark,
      titleTextStyle: TextStyle(
        color: AppColors.teksUtama,
        fontSize: 18,
        fontWeight: FontWeight.w800,
      ),
    ),
    // Tombol kembali berupa kotak putih membulat di semua halaman
    actionIconTheme: ActionIconThemeData(
      backButtonIconBuilder: (_) => Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
        ),
        child: const Icon(Icons.arrow_back_rounded, size: 22),
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.utama,
        foregroundColor: Colors.white,
        disabledBackgroundColor: mati,
        disabledForegroundColor: teksMati,
        elevation: 0,
        minimumSize: ukuranTombol,
        shape: const StadiumBorder(),
        textStyle: teksTombol,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        backgroundColor: Colors.white,
        foregroundColor: AppColors.teksUtama,
        side: const BorderSide(color: AppColors.garis),
        minimumSize: ukuranTombol,
        shape: const StadiumBorder(),
        textStyle: teksTombol,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: AppColors.utamaTua,
        minimumSize: const Size(64, 48),
        shape: const StadiumBorder(),
        textStyle: const TextStyle(fontWeight: FontWeight.w700),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.latar,
      enabledBorder: tepi(AppColors.garis),
      focusedBorder: tepi(AppColors.utama, 2),
      errorBorder: tepi(AppColors.bahaya),
      focusedErrorBorder: tepi(AppColors.bahaya, 2),
      disabledBorder: tepi(AppColors.garis),
      labelStyle: const TextStyle(color: AppColors.teksRedup),
      prefixIconColor: AppColors.teksRedup,
      suffixIconColor: AppColors.teksRedup,
      helperStyle: const TextStyle(color: AppColors.teksRedup),
      // Pesan kesalahan panjang tidak boleh terpotong
      errorMaxLines: 3,
      helperMaxLines: 2,
    ),
    // Tanpa ini kartu bawaan Material 3 berwarna kemerahan
    cardTheme: CardThemeData(
      color: Colors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
    ),
    chipTheme: const ChipThemeData(
      backgroundColor: Colors.white,
      selectedColor: AppColors.utama,
      showCheckmark: false,
      shape: StadiumBorder(),
      side: BorderSide(color: AppColors.garis),
      labelStyle: TextStyle(fontWeight: FontWeight.w700, color: AppColors.teksUtama),
      padding: EdgeInsets.symmetric(horizontal: 10, vertical: 10),
    ),
    navigationBarTheme: NavigationBarThemeData(
      height: 64,
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      indicatorColor: AppColors.utamaLembut,
      iconTheme: WidgetStateProperty.resolveWith((keadaan) => IconThemeData(
            color: keadaan.contains(WidgetState.selected)
                ? AppColors.utama
                : AppColors.teksRedup,
          )),
      labelTextStyle: WidgetStateProperty.resolveWith((keadaan) => TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: keadaan.contains(WidgetState.selected)
                ? AppColors.utamaTua
                : AppColors.teksRedup,
          )),
    ),
    dividerTheme: const DividerThemeData(color: Color(0xFFECE9F0)),
    popupMenuTheme: PopupMenuThemeData(
      color: Colors.white,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: AppColors.gelap,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
  );
}
