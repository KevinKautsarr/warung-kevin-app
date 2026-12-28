<?php
// Koneksi ke database penjualan, dipakai oleh API dan web admin
$connection = new mysqli("localhost", "root", "", "penjualan");
$connection->set_charset("utf8mb4");
