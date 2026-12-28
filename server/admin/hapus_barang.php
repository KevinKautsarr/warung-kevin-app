<?php
require 'sesi.php';
wajibLogin();

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    cekToken();
    $kode = $_POST['kd_brg'] ?? '';
    $stmt = $connection->prepare("SELECT gambar FROM barang WHERE kd_brg = ?");
    $stmt->bind_param("s", $kode);
    $stmt->execute();
    $barang = $stmt->get_result()->fetch_assoc();

    if ($barang) {
        $stmt = $connection->prepare("DELETE FROM barang WHERE kd_brg = ?");
        $stmt->bind_param("s", $kode);
        $stmt->execute();
        if ($barang['gambar']) {
            @unlink('../gambar/' . basename($barang['gambar']));
        }
        $_SESSION['pesan'] = 'Barang berhasil dihapus';
    }
}
header('Location: barang.php');
