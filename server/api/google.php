<?php
require 'umum.php';
require '../koneksi.php';
require '../google.php';

// Client ID bukan rahasia. Aplikasi mengambilnya dari sini agar tidak perlu dibuild ulang
if ($_SERVER['REQUEST_METHOD'] === 'GET') {
    kirim(200, ['client_id' => env('GOOGLE_CLIENT_ID')]);
}
wajibPost();

$idToken = isian('id_token');
if (!preg_match('/^[\w-]+\.[\w-]+\.[\w-]+$/', $idToken)) {
    kirim(401, ['message' => 'Login Google gagal, silakan coba lagi']);
}
[$status, $data] = tanyaGoogle($idToken);
if ($status === 0 || $status >= 500) {
    kirim(502, ['message' => 'Server Google tidak bisa dihubungi, coba lagi']);
}
if ($status !== 200 || !googleSah($data, env('GOOGLE_CLIENT_ID'))) {
    kirim(401, ['message' => 'Login Google gagal, silakan coba lagi']);
}

$id = akunGoogle($connection, $data);
$stmt = $connection->prepare('SELECT nama, no_hp, alamat FROM konsumen WHERE id_user = ?');
$stmt->execute([$id]);
$konsumen = $stmt->get_result()->fetch_assoc();
kirim(200, [
    'token' => buatToken($connection, $id),
    'nama' => $konsumen['nama'],
    // Akun baru perlu mengisi nomor HP dan alamat
    'lengkap' => $konsumen['no_hp'] !== '' && $konsumen['alamat'] !== '',
]);
