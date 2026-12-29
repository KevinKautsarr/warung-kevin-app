<?php
require 'sesi.php';
wajibLogin();

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    cekToken();
    $kode = $_POST['kd_brg'] ?? '';
    $stmt = $connection->prepare("SELECT gambar FROM produk WHERE kd_brg = ?");
    $stmt->bind_param("s", $kode);
    $stmt->execute();
    $produk = $stmt->get_result()->fetch_assoc();

    if ($produk) {
        $stmt = $connection->prepare("DELETE FROM produk WHERE kd_brg = ?");
        $stmt->bind_param("s", $kode);
        $stmt->execute();
        if ($produk['gambar']) {
            @unlink('../gambar/' . basename($produk['gambar']));
        }
        $_SESSION['pesan'] = 'Produk berhasil dihapus';
    }
}
header('Location: produk.php');
