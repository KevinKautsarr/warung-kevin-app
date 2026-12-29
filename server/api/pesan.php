<?php
require 'rajaongkir.php';
require '../koneksi.php';
require '../midtrans.php';

// Perkiraan berat tiap porsi dalam gram, sama dengan di aplikasi
const BERAT_PER_ITEM = 500;

// Membuat pesanan baru. Harga dan ongkir dihitung ulang di server agar tidak bisa dimanipulasi
$pesanan = json_decode($_POST['items'] ?? '', true);
$tujuan = filter_var($_POST['id_tujuan'] ?? '', FILTER_VALIDATE_INT, ['options' => ['min_range' => 1]]);
$namaTujuan = mb_substr(trim($_POST['tujuan'] ?? ''), 0, 200);
$pembeli = mb_substr(trim($_POST['pembeli'] ?? ''), 0, 50) ?: 'Pembeli';
$kurir = trim($_POST['kurir'] ?? '');
$metode = $_POST['metode'] ?? '';
if (!is_array($pesanan) || !$pesanan || count($pesanan) > 50 || !$tujuan || $namaTujuan === ''
    || !in_array($metode, ['midtrans', 'transfer'], true)) {
    kirim(400, ['message' => 'Data pesanan tidak lengkap']);
}

try {
    // Mengambil nama dan harga produk dari database
    $items = [];
    $total = 0;
    $stmt = $connection->prepare("SELECT nm_brg, harga FROM produk WHERE kd_brg = ?");
    foreach ($pesanan as $kode => $jumlah) {
        $kode = (string) $kode;
        if (!is_int($jumlah) || $jumlah < 1 || $jumlah > 1000) {
            kirim(400, ['message' => 'Jumlah pesanan tidak valid']);
        }
        $stmt->bind_param("s", $kode);
        $stmt->execute();
        $produk = $stmt->get_result()->fetch_assoc();
        if (!$produk) {
            kirim(409, ['message' => 'Ada menu yang sudah tidak tersedia']);
        }
        $harga = (int) $produk['harga'];
        $items[] = ['id' => $kode, 'name' => $produk['nm_brg'], 'price' => $harga, 'quantity' => $jumlah];
        $total += $harga * $jumlah;
    }

    $berat = array_sum(array_column($items, 'quantity')) * BERAT_PER_ITEM;
    $pilihan = array_filter(hitungOngkir($tujuan, $berat),
        fn($o) => "{$o['kurir']} {$o['layanan']}" === $kurir);
    if (!$pilihan) {
        kirim(409, ['message' => 'Layanan kurir tidak tersedia, pilih ulang ongkir']);
    }
    $ongkir = (int) reset($pilihan)['biaya'];
    $total += $ongkir;

    // Nomor pesanan dibuat acak agar tidak bisa ditebak orang lain
    $orderId = 'WK-' . bin2hex(random_bytes(10));

    // Pesanan baru tersimpan permanen setelah Midtrans juga berhasil
    $connection->begin_transaction();
    $stmt = $connection->prepare(
        "INSERT INTO jual (order_id, pembeli, tujuan, kurir, ongkir, total, metode)
         VALUES (?, ?, ?, ?, ?, ?, ?)");
    $stmt->bind_param("ssssiis", $orderId, $pembeli, $namaTujuan, $kurir, $ongkir, $total, $metode);
    $stmt->execute();
    $stmt = $connection->prepare(
        "INSERT INTO detailjual (order_id, kd_brg, nm_brg, harga, jumlah) VALUES (?, ?, ?, ?, ?)");
    foreach ($items as $i) {
        $stmt->bind_param("sssii", $orderId, $i['id'], $i['name'], $i['price'], $i['quantity']);
        $stmt->execute();
    }

    $link = '';
    if ($metode === 'midtrans') {
        $items[] = ['id' => 'ONGKIR', 'name' => mb_substr("Ongkir $kurir", 0, 50), 'price' => $ongkir, 'quantity' => 1];
        $selesai = "http://{$_SERVER['HTTP_HOST']}" . dirname($_SERVER['SCRIPT_NAME']) . '/selesai.php';
        [$status, $hasil] = midtrans(MIDTRANS_SNAP, [
            'transaction_details' => ['order_id' => $orderId, 'gross_amount' => $total],
            'item_details' => $items,
            'customer_details' => ['first_name' => $pembeli],
            'callbacks' => ['finish' => $selesai],
        ]);
        if ($status !== 201) {
            $connection->rollback();
            kirim(502, ['message' => match ($status) {
                0 => 'Tidak dapat terhubung ke Midtrans',
                401 => 'Server Key Midtrans belum diisi atau salah',
                default => "Midtrans menolak pesanan (HTTP $status)",
            }]);
        }
        $link = $hasil['redirect_url'];
    }
    $connection->commit();
} catch (mysqli_sql_exception $e) {
    kirim(500, ['message' => 'Pesanan gagal disimpan']);
}

kirim(200, ['order_id' => $orderId, 'total' => $total, 'ongkir' => $ongkir, 'link' => $link]);
