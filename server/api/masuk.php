<?php
require 'umum.php';
require '../koneksi.php';
require '../akun.php';
wajibPost();

$userId = isian('user_id');
if (terkunci($connection, $userId)) {
    kirim(429, ['message' => 'Terlalu banyak percobaan, coba lagi 10 menit lagi']);
}
$user = cariUser($connection, 'user_id', $userId);
if (!$user || !cocokPassword($connection, $user, (string) ($_POST['password'] ?? ''))) {
    catatGagal($connection, $userId);
    kirim(401, ['message' => 'Username atau password salah']);
}
if ((int) $user['hak_akses'] !== 2) {
    kirim(403, ['message' => 'Akun admin hanya bisa dipakai di web admin']);
}
kirim(200, ['token' => buatToken($connection, $user['id']), 'nama' => $user['name']]);
