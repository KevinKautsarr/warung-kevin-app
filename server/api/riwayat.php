<?php
require 'umum.php';
require '../koneksi.php';
require '../akun.php';
$akun = wajibToken($connection);

// Riwayat belanja milik pembeli yang sedang login, terbaru dulu
$stmt = $connection->prepare('SELECT * FROM jual WHERE id_konsumen = ? ORDER BY waktu DESC, order_id LIMIT 200');
$stmt->bind_param('i', $akun['id_konsumen']);
$stmt->execute();
$jual = $stmt->get_result()->fetch_all(MYSQLI_ASSOC);

$stmt = $connection->prepare(
    'SELECT d.* FROM detailjual d JOIN jual j USING (order_id) WHERE j.id_konsumen = ? ORDER BY d.id');
$stmt->bind_param('i', $akun['id_konsumen']);
$stmt->execute();
$items = [];
foreach ($stmt->get_result() as $d) {
    $items[$d['order_id']][] = ['kode' => $d['kd_brg'], 'nama' => $d['nm_brg'],
        'harga' => (int) $d['harga'], 'jumlah' => (int) $d['jumlah']];
}

kirim(200, array_map(fn($j) => [
    'order_id' => $j['order_id'],
    'waktu' => date('c', strtotime($j['waktu'])),
    'total' => (int) $j['total'],
    'ongkir' => (int) $j['ongkir'],
    'kurir' => $j['kurir'],
    'tujuan' => $j['tujuan'],
    'metode' => $j['metode'],
    'status' => $j['status'],
    'dibayar' => (int) $j['dibayar'],
    'kembali' => (int) $j['kembali'],
    'link' => $j['link'],
    'items' => $items[$j['order_id']] ?? [],
], $jual));
