<?php
require 'umum.php';
require '../koneksi.php';

// REST API untuk membaca data produk dalam format JSON
$produk = $connection->query(
    'SELECT kd_brg, nm_brg, satuan, CAST(harga AS SIGNED) AS harga, stok, deskripsi, kategori, gambar
     FROM produk ORDER BY kd_brg')->fetch_all(MYSQLI_ASSOC);

// Nama file gambar diubah menjadi alamat lengkap agar bisa dibuka aplikasi
foreach ($produk as &$p) {
    $p['harga'] = (int) $p['harga'];
    if ($p['gambar'] != '') {
        $p['gambar'] = alamatServer() . '/gambar/' . rawurlencode($p['gambar']);
    }
}
unset($p);
kirim(200, $produk);
