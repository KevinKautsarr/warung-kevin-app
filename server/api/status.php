<?php
require 'umum.php';
require '../koneksi.php';
require '../midtrans.php';
require '../akun.php';
$akun = wajibToken($connection);

// Membaca status pesanan milik sendiri, untuk Midtrans statusnya diperbarui dulu
$orderId = (string) ($_GET['order_id'] ?? '');
$stmt = $connection->prepare('SELECT * FROM jual WHERE order_id = ? AND id_konsumen = ?');
$stmt->bind_param('si', $orderId, $akun['id_konsumen']);
$stmt->execute();
$jual = $stmt->get_result()->fetch_assoc();
if (!$jual) {
    kirim(404, ['message' => 'Pesanan tidak ditemukan']);
}
kirim(200, ['status' => cekMidtrans($connection, $jual)]);
