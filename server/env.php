<?php
date_default_timezone_set('Asia/Jakarta');
// Rincian kesalahan PHP hanya dicatat di log, tidak ditampilkan ke pengunjung
ini_set('display_errors', '0');
ini_set('log_errors', '1');

// Mengubah isi .env menjadi daftar pengaturan. Baris komentar # dibuang dulu
// karena tanda kutip di dalamnya membuat PHP gagal membaca seluruh file
function bacaEnv($teks)
{
    return parse_ini_string(preg_replace('/^\s*#.*$/m', '', $teks), false, INI_SCANNER_RAW) ?: [];
}

// Membaca pengaturan dari file .env, misalnya env('DB_NAME', 'penjualan')
function env($nama, $bawaan = '')
{
    static $isi = null;
    $file = __DIR__ . '/.env';
    $isi ??= is_file($file) ? bacaEnv(file_get_contents($file)) : [];
    return $isi[$nama] ?? $bawaan;
}
