<?php
// REST API untuk membaca data produk dalam format JSON
header("Access-Control-Allow-Origin: *");
header("Content-Type: application/json");

if ($_SERVER['REQUEST_METHOD'] !== 'GET') {
    http_response_code(405);
    echo json_encode(['message' => 'Hanya menerima method GET']);
    exit;
}

try {
    require '../koneksi.php';
    $stmt = $connection->prepare(
        "SELECT kd_brg, nm_brg, satuan, harga, stok, deskripsi, kategori, gambar
         FROM produk ORDER BY kd_brg");
    $stmt->execute();
    $produk = $stmt->get_result()->fetch_all(MYSQLI_ASSOC);
} catch (mysqli_sql_exception $e) {
    http_response_code(500);
    echo json_encode(['message' => 'Data produk gagal dibaca']);
    exit;
}

// Nama file gambar diubah menjadi alamat lengkap agar bisa dibuka aplikasi
$skema = empty($_SERVER['HTTPS']) || $_SERVER['HTTPS'] === 'off' ? 'http' : 'https';
$folder = dirname($_SERVER['SCRIPT_NAME'], 2);
foreach ($produk as &$b) {
    if ($b['gambar'] != '') {
        $b['gambar'] = "$skema://{$_SERVER['HTTP_HOST']}$folder/gambar/" . rawurlencode($b['gambar']);
    }
}
unset($b);
echo json_encode($produk);
