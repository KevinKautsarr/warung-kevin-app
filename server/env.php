<?php
date_default_timezone_set('Asia/Jakarta');

// Membaca pengaturan dari file .env, misalnya env('DB_NAME', 'penjualan')
function env($nama, $bawaan = '')
{
    static $isi = null;
    $isi ??= is_file(__DIR__ . '/.env')
        ? parse_ini_file(__DIR__ . '/.env', false, INI_SCANNER_RAW)
        : [];
    return $isi[$nama] ?? $bawaan;
}
