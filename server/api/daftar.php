<?php
require 'umum.php';
require '../koneksi.php';
require '../akun.php';
wajibPost();

// Membuat akun pembeli baru di tabel user dan konsumen
$d = ['nama' => isian('nama'), 'no_hp' => isian('no_hp'), 'alamat' => isian('alamat'),
    'user_id' => isian('user_id'), 'password' => (string) ($_POST['password'] ?? '')];
if ($salah = periksaAkun($d)) {
    kirim(400, ['message' => $salah]);
}

$hash = password_hash($d['password'], PASSWORD_DEFAULT);
$connection->begin_transaction();
try {
    $stmt = $connection->prepare('INSERT INTO user (user_id, name, password, hak_akses) VALUES (?, ?, ?, 2)');
    $stmt->bind_param('sss', $d['user_id'], $d['nama'], $hash);
    $stmt->execute();
    $idUser = $connection->insert_id;
    $stmt = $connection->prepare('INSERT INTO konsumen (id_user, nama, no_hp, alamat) VALUES (?, ?, ?, ?)');
    $stmt->bind_param('isss', $idUser, $d['nama'], $d['no_hp'], $d['alamat']);
    $stmt->execute();
    $token = buatToken($connection, $idUser);
    $connection->commit();
} catch (mysqli_sql_exception $e) {
    $connection->rollback();
    // Kode 1062 berarti username sudah ada di tabel
    if ($e->getCode() === 1062) {
        kirim(409, ['message' => 'Username sudah dipakai, coba yang lain']);
    }
    throw $e;
}
kirim(200, ['token' => $token, 'nama' => $d['nama']]);
