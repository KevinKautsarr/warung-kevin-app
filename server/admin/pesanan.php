<?php
require 'sesi.php';
require '../midtrans.php';
wajibLogin();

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
        // Hanya pesanan transfer yang buktinya sudah dikirim yang bisa diputuskan
        $stmt = $connection->prepare("UPDATE jual SET status = ? WHERE order_id = ? AND status = 'dicek'");
        $stmt->bind_param("ss", $aksi, $orderId);
        $stmt->execute();
        $_SESSION['pesan'] = $aksi === 'lunas' ? 'Pembayaran diterima' : 'Bukti bayar ditolak';
    }
    header('Location: pesanan.php');
    exit;
}

$pesanan = $connection->query(
    "SELECT j.*, (SELECT GROUP_CONCAT(CONCAT(d.jumlah, 'x ', d.nm_brg) SEPARATOR ', ')
                  FROM detailjual d WHERE d.order_id = j.order_id) AS isi
     FROM jual j ORDER BY j.waktu DESC LIMIT 200")->fetch_all(MYSQLI_ASSOC);

kepala('Pesanan');
?>
<div class="kartu gulir">
<table class="pesanan">
    <tr>
        <th>Waktu</th><th>Pembeli</th><th>Pesanan</th>
        <th class="angka">Total</th><th>Metode</th><th>Status</th><th>Aksi</th>
    </tr>
    <?php foreach ($pesanan as $p): ?>
    <tr>
        <td><?= e(date('d/m/Y H:i', strtotime($p['waktu']))) ?></td>
        <td><?= e($p['pembeli']) ?></td>
        <td class="panjang"><?= e($p['isi']) ?><br><small><?= e("{$p['kurir']} ke {$p['tujuan']}") ?></small></td>
        <td class="angka"><?= rupiah($p['total']) ?></td>
        <td><?= e(ucfirst($p['metode'])) ?></td>
        <td><span class="status <?= e($p['status']) ?>"><?= e(ucfirst($p['status'])) ?></span></td>
        <td class="aksi">
            <?php if ($p['bukti']): ?>
            <a class="tombol garis" href="bukti.php?order_id=<?= e(urlencode($p['order_id'])) ?>" target="_blank">Bukti</a>
            <?php endif ?>
            <form method="post">
                <?= inputToken() ?>
                <input type="hidden" name="order_id" value="<?= e($p['order_id']) ?>">
                <?php if ($p['status'] === 'dicek'): ?>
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
<?php if (!$pesanan): ?><p>Belum ada pesanan</p><?php endif ?>
</div>
<?php kaki();
