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

$connection->begin_transaction();
try {
    $token = buatToken($connection, buatAkun($connection, $d));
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
