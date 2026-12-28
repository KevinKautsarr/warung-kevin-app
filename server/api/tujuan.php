<?php
require 'rajaongkir.php';

// Mencari lokasi tujuan berdasarkan kelurahan, kecamatan, atau kota
$cari = trim($_GET['cari'] ?? '');
if (strlen($cari) < 3) {
    kirim(400, ['message' => 'Ketik minimal 3 huruf']);
}

$data = rajaOngkir('destination/domestic-destination?' .
    http_build_query(['search' => $cari, 'limit' => 10, 'offset' => 0]));
kirim(200, array_map(fn($d) => ['id' => $d['id'], 'label' => $d['label']], $data));
