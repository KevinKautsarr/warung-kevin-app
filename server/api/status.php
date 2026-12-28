<?php
require 'rajaongkir.php';
require '../koneksi.php';
require '../midtrans.php';

// Membaca status pesanan, untuk Midtrans statusnya diperbarui dulu
$orderId = $_GET['order_id'] ?? '';
$stmt = $connection->prepare("SELECT * FROM jual WHERE order_id = ?");
$stmt->bind_param("s", $orderId);
$stmt->execute();
$jual = $stmt->get_result()->fetch_assoc();
if (!$jual) {
    kirim(404, ['message' => 'Pesanan tidak ditemukan']);
}
kirim(200, ['status' => cekMidtrans($connection, $jual)]);
