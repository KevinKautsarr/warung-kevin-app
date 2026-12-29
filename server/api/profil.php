<?php
require 'umum.php';
require '../koneksi.php';
require '../akun.php';
$akun = wajibToken($connection);

if ($_SERVER['REQUEST_METHOD'] === 'GET') {
    kirim(200, ['user_id' => $akun['user_id'], 'nama' => $akun['nama'],
        'no_hp' => $akun['no_hp'], 'alamat' => $akun['alamat'],
        'punya_password' => $akun['password'] !== null]);
}
wajibPost();

// Isian yang tidak dikirim tetap memakai data lama
$d = [];
foreach (['user_id', 'nama', 'no_hp', 'alamat'] as $kolom) {
    if (isset($_POST[$kolom])) {
        $d[$kolom] = isian($kolom);
    }
}
$passwordBaru = (string) ($_POST['password_baru'] ?? '');
if ($passwordBaru !== '') {
    $d['password'] = $passwordBaru;
}
if ($salah = periksaAkun($d)) {
    kirim(400, ['message' => $salah]);
}
$d += $akun;

// Username dan password hanya bisa diganti jika password lama benar
$gantiLogin = $passwordBaru !== '' || $d['user_id'] !== $akun['user_id'];
if ($gantiLogin && $akun['password'] !== null) {
    if (terkunci($connection, $akun['user_id'])) {
        kirim(429, ['message' => 'Terlalu banyak percobaan, coba lagi 10 menit lagi']);
    }
    $user = ['id' => $akun['id_user'], 'password' => $akun['password']];
    if (!cocokPassword($connection, $user, (string) ($_POST['password_lama'] ?? ''))) {
        catatGagal($connection, $akun['user_id']);
        // Bukan 401 agar aplikasi tidak menganggap sesi sudah berakhir
        kirim(403, ['message' => 'Password lama salah']);
    }
}

$connection->begin_transaction();
try {
    $stmt = $connection->prepare('UPDATE user SET user_id = ?, name = ? WHERE id = ?');
    $stmt->bind_param('ssi', $d['user_id'], $d['nama'], $akun['id_user']);
    $stmt->execute();
    $stmt = $connection->prepare('UPDATE konsumen SET nama = ?, no_hp = ?, alamat = ? WHERE id = ?');
    $stmt->bind_param('sssi', $d['nama'], $d['no_hp'], $d['alamat'], $akun['id_konsumen']);
    $stmt->execute();
    if ($passwordBaru !== '') {
        gantiPassword($connection, $akun['id_user'], $passwordBaru);
        // Perangkat lain harus masuk ulang
        $hash = hashToken();
        $stmt = $connection->prepare('DELETE FROM token_login WHERE id_user = ? AND token_hash <> ?');
        $stmt->bind_param('is', $akun['id_user'], $hash);
        $stmt->execute();
    }
    $connection->commit();
} catch (mysqli_sql_exception $e) {
    $connection->rollback();
    if ($e->getCode() === 1062) {
        kirim(409, ['message' => 'Username sudah dipakai, coba yang lain']);
    }
    throw $e;
}
kirim(200, ['nama' => $d['nama']]);
