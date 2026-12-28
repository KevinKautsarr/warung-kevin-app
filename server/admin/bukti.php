<?php
require 'sesi.php';
wajibLogin();

// Menampilkan foto bukti bayar, hanya untuk admin yang sudah login
$orderId = $_GET['order_id'] ?? '';
$stmt = $connection->prepare("SELECT bukti FROM jual WHERE order_id = ?");
$stmt->bind_param("s", $orderId);
$stmt->execute();
$bukti = $stmt->get_result()->fetch_assoc()['bukti'] ?? '';
$file = '../bukti/' . basename($bukti);
if (!$bukti || !is_file($file)) {
    http_response_code(404);
    exit('Bukti bayar tidak ditemukan');
}
header('Content-Type: ' . mime_content_type($file));
header('X-Content-Type-Options: nosniff');
readfile($file);
