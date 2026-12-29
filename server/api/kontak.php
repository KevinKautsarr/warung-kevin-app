<?php
require 'umum.php';
require '../koneksi.php';
require '../akun.php';
wajibToken($connection);

// Nomor HP dan rekening warung dibaca dari .env agar bisa diganti tanpa membuat APK baru
$nomor = preg_replace('/\D/', '', env('KONTAK_HP'));
kirim(200, [
    'nomor' => preg_replace('/^0/', '62', $nomor),
    'rekening' => str_replace('|', "\n", env('REKENING')),
]);
