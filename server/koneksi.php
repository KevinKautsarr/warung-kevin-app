<?php
// Koneksi ke database penjualan, dipakai oleh API dan web admin
require_once __DIR__ . '/env.php';
$connection = new mysqli(env('DB_HOST', 'localhost'), env('DB_USER', 'root'),
    env('DB_PASS'), env('DB_NAME', 'penjualan'));
$connection->set_charset('utf8mb4');
$connection->query("SET time_zone = '+07:00'");
