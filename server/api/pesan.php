<?php
require 'rajaongkir.php';
require '../koneksi.php';
require '../midtrans.php';
require '../akun.php';
wajibPost();
$akun = wajibToken($connection);
if (!dataLengkap($akun)) {
    kirim(400, ['message' => 'Lengkapi nomor HP dan alamat dulu di Update User & Password']);
}

// Perkiraan berat tiap porsi dalam gram, sama dengan di aplikasi
const BERAT_PER_ITEM = 500;

// Mencari pesanan yang sudah dibuat dengan kunci yang sama
function pesananLama($c, $kunci, $idKonsumen)
{
    $stmt = $c->prepare('SELECT * FROM jual WHERE kunci = ?');
    $stmt->bind_param('s', $kunci);
    $stmt->execute();
    $jual = $stmt->get_result()->fetch_assoc();
    if ($jual && (int) $jual['id_konsumen'] !== $idKonsumen) {
        kirim(409, ['message' => 'Pesanan tidak valid, ulangi dari dashboard']);
    }
    return $jual;
}

function jawabPesanan($jual)
{
    kirim(200, [
        'order_id' => $jual['order_id'],
        'total' => (int) $jual['total'],
        'ongkir' => (int) $jual['ongkir'],
        'kembali' => (int) $jual['kembali'],
        'status' => $jual['status'],
        'link' => $jual['link'],
    ]);
}

// Harga dan ongkir dihitung ulang di server agar tidak bisa dimanipulasi
$pesanan = json_decode(isian('items'), true);
$tujuan = filter_var(isian('id_tujuan'), FILTER_VALIDATE_INT, ['options' => ['min_range' => 1]]);
$namaTujuan = mb_substr(isian('tujuan'), 0, 200);
$kurir = isian('kurir');
$metode = isian('metode');
$kunci = isian('kunci');
if (!is_array($pesanan) || !$pesanan || count($pesanan) > 50 || !$tujuan || $namaTujuan === ''
    || !in_array($metode, ['midtrans', 'transfer', 'tunai'], true)
    || !preg_match('/^[0-9a-f]{32}$/', $kunci)) {
    kirim(400, ['message' => 'Data pesanan tidak lengkap']);
}

// Tombol yang ditekan dua kali atau sinyal putus tidak membuat pesanan ganda
if ($lama = pesananLama($connection, $kunci, $akun['id_konsumen'])) {
    jawabPesanan($lama);
}

// Mengambil nama dan harga produk dari database
$items = [];
$total = 0;
$stmt = $connection->prepare('SELECT nm_brg, harga FROM produk WHERE kd_brg = ?');
foreach ($pesanan as $kode => $jumlah) {
    $kode = (string) $kode;
    if (!is_int($jumlah) || $jumlah < 1 || $jumlah > 1000) {
        kirim(400, ['message' => 'Jumlah pesanan tidak valid']);
    }
    $stmt->bind_param('s', $kode);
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

// Uang tunai harus cukup, kembaliannya dihitung server
$dibayar = $metode === 'tunai' ? (int) isian('dibayar') : 0;
if ($metode === 'tunai' && ($dibayar < $total || $dibayar > 1000000000)) {
    kirim(400, ['message' => 'Jumlah uang kurang dari total pembayaran']);
}
$kembali = $metode === 'tunai' ? $dibayar - $total : 0;

// Nomor pesanan dibuat acak agar tidak bisa ditebak orang lain
$orderId = 'WK-' . bin2hex(random_bytes(10));

$connection->begin_transaction();
try {
    $stmt = $connection->prepare(
        'INSERT INTO jual (order_id, id_konsumen, pembeli, tujuan, kurir, ongkir, total, metode, kunci, dibayar, kembali)
         VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)');
    $stmt->bind_param('sisssiissii', $orderId, $akun['id_konsumen'], $akun['nama'], $namaTujuan,
        $kurir, $ongkir, $total, $metode, $kunci, $dibayar, $kembali);
    $stmt->execute();
} catch (mysqli_sql_exception $e) {
    $connection->rollback();
    // Kode 1062 berarti permintaan yang sama sudah lebih dulu tersimpan
    if ($e->getCode() === 1062 && $lama = pesananLama($connection, $kunci, $akun['id_konsumen'])) {
        jawabPesanan($lama);
    }
    throw $e;
}
$stmt = $connection->prepare(
    'INSERT INTO detailjual (order_id, kd_brg, nm_brg, harga, jumlah) VALUES (?, ?, ?, ?, ?)');
foreach ($items as $i) {
    $stmt->bind_param('sssii', $orderId, $i['id'], $i['name'], $i['price'], $i['quantity']);
    $stmt->execute();
}

// Pesanan baru tersimpan permanen setelah Midtrans juga berhasil
$link = '';
if ($metode === 'midtrans') {
    $items[] = ['id' => 'ONGKIR', 'name' => mb_substr("Ongkir $kurir", 0, 50), 'price' => $ongkir, 'quantity' => 1];
    [$status, $hasil] = midtrans(MIDTRANS_SNAP, [
        'transaction_details' => ['order_id' => $orderId, 'gross_amount' => $total],
        'item_details' => $items,
        'customer_details' => ['first_name' => $akun['nama'], 'phone' => $akun['no_hp']],
        'callbacks' => ['finish' => alamatServer() . '/api/selesai.php'],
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
    $stmt = $connection->prepare('UPDATE jual SET link = ? WHERE order_id = ?');
    $stmt->bind_param('ss', $link, $orderId);
    $stmt->execute();
}
$connection->commit();

jawabPesanan(['order_id' => $orderId, 'total' => $total, 'ongkir' => $ongkir,
    'kembali' => $kembali, 'status' => 'menunggu', 'link' => $link]);
