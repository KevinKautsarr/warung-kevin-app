<?php
require 'umum.php';
require '../koneksi.php';
require '../gambar.php';
require '../akun.php';
wajibPost();
$akun = wajibToken($connection);

// Menerima foto bukti transfer dari pembeli
$orderId = isian('order_id');
$stmt = $connection->prepare("SELECT status, bukti FROM jual WHERE order_id = ? AND id_konsumen = ? AND metode = 'transfer'");
$stmt->bind_param("si", $orderId, $akun['id_konsumen']);
$stmt->execute();
$jual = $stmt->get_result()->fetch_assoc();
if (!$jual) {
    kirim(404, ['message' => 'Pesanan tidak ditemukan']);
}
if (!in_array($jual['status'], ['menunggu', 'ditolak'], true)) {
    kirim(409, ['message' => 'Bukti bayar sudah dikirim']);
}

$ekstensi = isset($_FILES['bukti']) ? cekGambar($_FILES['bukti']) : null;
if (!$ekstensi) {
    kirim(400, ['message' => 'Bukti harus JPG, PNG, atau WEBP, maksimal 2 MB']);
}
$nama = bin2hex(random_bytes(8)) . ".$ekstensi";
if (!move_uploaded_file($_FILES['bukti']['tmp_name'], "../bukti/$nama")) {
    kirim(500, ['message' => 'Bukti bayar gagal disimpan']);
}
$stmt = $connection->prepare("UPDATE jual SET bukti = ?, status = 'dicek' WHERE order_id = ?");
$stmt->bind_param("ss", $nama, $orderId);
$stmt->execute();
// Bukti lama yang ditolak diganti dengan yang baru
if ($jual['bukti']) {
    @unlink('../bukti/' . basename($jual['bukti']));
}
kirim(200, ['status' => 'dicek']);
