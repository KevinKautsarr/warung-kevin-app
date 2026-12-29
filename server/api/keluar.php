<?php
require 'umum.php';
require '../koneksi.php';
require '../akun.php';
wajibPost();

// Menghapus token agar tidak bisa dipakai lagi
$hash = hashToken();
$stmt = $connection->prepare('DELETE FROM token_login WHERE token_hash = ?');
$stmt->bind_param('s', $hash);
$stmt->execute();
kirim(200, ['message' => 'Berhasil keluar']);
