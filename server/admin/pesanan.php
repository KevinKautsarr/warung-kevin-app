<?php
require 'sesi.php';
require '../midtrans.php';
wajibLogin();
$perlu = isset($_GET['perlu']);

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    cekToken();
    $orderId = $_POST['order_id'] ?? '';
    $aksi = $_POST['aksi'] ?? '';
    if ($aksi === 'cek') {
        // Menanyakan status terbaru ke Midtrans
        $stmt = $connection->prepare("SELECT * FROM jual WHERE order_id = ?");
        $stmt->bind_param("s", $orderId);
        $stmt->execute();
        if ($jual = $stmt->get_result()->fetch_assoc()) {
            $_SESSION['pesan'] = 'Status dari Midtrans: ' . cekMidtrans($connection, $jual);
        }
    } elseif (in_array($aksi, ['lunas', 'ditolak'], true)) {
        // Yang bisa diputuskan: transfer yang buktinya sudah dikirim, dan pesanan tunai.
        // Pesanan tunai yang ditolak langsung batal karena tidak ada bukti untuk dikirim ulang
        $stmt = $connection->prepare(
            "UPDATE jual SET status = IF(metode = 'tunai' AND ? = 'ditolak', 'gagal', ?)
             WHERE order_id = ? AND " . SYARAT_PERLU_DICEK);
        $stmt->bind_param("sss", $aksi, $aksi, $orderId);
        $stmt->execute();
        if ($stmt->affected_rows) {
            $_SESSION['pesan'] = $aksi === 'lunas' ? 'Pembayaran diterima' : 'Pembayaran ditolak';
        }
    }
    header('Location: pesanan.php' . ($perlu ? '?perlu=1' : ''));
    exit;
}

$pesanan = $connection->query(
    "SELECT j.*, k.no_hp, k.alamat, (SELECT GROUP_CONCAT(CONCAT(d.jumlah, 'x ', d.nm_brg) SEPARATOR ', ')
                  FROM detailjual d WHERE d.order_id = j.order_id) AS isi
     FROM jual j LEFT JOIN konsumen k ON k.id = j.id_konsumen
     WHERE " . ($perlu ? SYARAT_PERLU_DICEK : '1') . " ORDER BY j.waktu DESC LIMIT 200")->fetch_all(MYSQLI_ASSOC);

kepala('Pesanan');
?>
<nav class="tab">
    <a href="pesanan.php" <?= $perlu ? '' : 'aria-current="page"' ?>>Semua</a>
    <a href="pesanan.php?perlu=1" <?= $perlu ? 'aria-current="page"' : '' ?>>Perlu Dicek</a>
</nav>
<div class="kartu gulir">
<table class="susun pesanan">
    <tr>
        <th>Waktu</th><th>Pembeli</th><th>Pesanan</th>
        <th class="angka">Total</th><th>Metode</th><th>Status</th><th>Aksi</th>
    </tr>
    <?php foreach ($pesanan as $p): ?>
    <tr>
        <td data-judul="Waktu"><?= e(date('d/m/Y H:i', strtotime($p['waktu']))) ?></td>
        <td class="panjang" data-judul="Pembeli"><span><b><?= e($p['pembeli']) ?></b><?php if ($p['alamat']): ?><br><small><?= e("{$p['no_hp']}, {$p['alamat']}") ?></small><?php endif ?></span></td>
        <td class="panjang" data-judul="Pesanan"><span><?= e($p['isi']) ?><br><small><?= e("{$p['kurir']} ke {$p['tujuan']}") ?></small></span></td>
        <td class="angka" data-judul="Total"><?= rupiah($p['total']) ?></td>
        <td data-judul="Metode"><span><?= e(ucfirst($p['metode'])) ?>
            <?php if ($p['metode'] === 'tunai'): ?><br><small>Bayar <?= rupiah($p['dibayar']) ?><br>Kembali <?= rupiah($p['kembali']) ?></small><?php endif ?></span>
        </td>
        <td data-judul="Status"><?= lencanaStatus($p['status']) ?></td>
        <td class="aksi">
            <?php if ($p['bukti']): ?>
            <a class="tombol garis" href="bukti.php?order_id=<?= e(urlencode($p['order_id'])) ?>" target="_blank">Bukti</a>
            <?php endif ?>
            <form method="post">
                <?= inputToken() ?>
                <input type="hidden" name="order_id" value="<?= e($p['order_id']) ?>">
                <?php if ($p['status'] === 'dicek' || ($p['metode'] === 'tunai' && $p['status'] === 'menunggu')): ?>
                <button class="tombol" name="aksi" value="lunas">Terima</button>
                <button class="tombol merah" name="aksi" value="ditolak">Tolak</button>
                <?php elseif ($p['metode'] === 'midtrans' && $p['status'] === 'menunggu'): ?>
                <button class="tombol garis" name="aksi" value="cek">Cek Status</button>
                <?php endif ?>
            </form>
        </td>
    </tr>
    <?php endforeach ?>
</table>
<?php if (!$pesanan): ?><p class="kosong"><?= $perlu ? 'Tidak ada pesanan yang perlu dicek' : 'Belum ada pesanan' ?></p><?php endif ?>
</div>
<?php kaki();
