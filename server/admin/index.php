<?php
require 'sesi.php';
require '../laporan.php';
wajibLogin();

$hariIni = date('Y-m-d');
$penjualan = ambilLaporan($connection, $hariIni, $hariIni)['ringkasan']['penjualan'];
$hitung = $connection->query(
    'SELECT (SELECT COUNT(*) FROM jual WHERE ' . SYARAT_PERLU_DICEK . ') AS perlu,
            (SELECT COUNT(*) FROM produk) AS produk,
            (SELECT COUNT(*) FROM produk WHERE stok <= stok_min) AS menipis,
            (SELECT COUNT(*) FROM konsumen) AS konsumen')->fetch_assoc();

$terbaru = $connection->query(
    'SELECT order_id, waktu, pembeli, total, status FROM jual ORDER BY waktu DESC LIMIT 5')->fetch_all(MYSQLI_ASSOC);
$menipis = $connection->query(
    'SELECT kd_brg, nm_brg, stok, satuan, gambar FROM produk WHERE stok <= stok_min
     ORDER BY stok, nm_brg LIMIT 5')->fetch_all(MYSQLI_ASSOC);

kepala('Dashboard');
?>
<section class="sorotan">
    <?php if ($hitung['perlu']): ?>
    <h2><?= $hitung['perlu'] ?> pesanan perlu dicek</h2>
    <p>Pembeli menunggu keputusan pembayaran.</p>
    <a class="tombol" href="pesanan.php?perlu=1">Cek Sekarang</a>
    <?php else: ?>
    <h2>Semua pesanan sudah dicek</h2>
    <p>Belum ada pembayaran yang menunggu keputusan.</p>
    <a class="tombol" href="pesanan.php">Lihat Pesanan</a>
    <?php endif ?>
    <img src="ikan_api.png" alt="">
</section>
<section class="kartu angka-angka">
    <a href="laporan.php?tab=periodik&amp;dari=<?= $hariIni ?>&amp;sampai=<?= $hariIni ?>"><b><?= rupiah($penjualan) ?></b> Penjualan hari ini</a>
    <a href="produk.php"><b><?= $hitung['produk'] ?></b> Produk</a>
    <a href="produk.php"><b><?= $hitung['menipis'] ?></b> Stok menipis</a>
    <a href="konsumen.php"><b><?= $hitung['konsumen'] ?></b> Konsumen</a>
</section>
<div class="dua">
    <section>
        <div class="judul"><h2>Pesanan terbaru</h2> <a href="pesanan.php">Lihat semua</a></div>
        <?php if ($terbaru): ?>
        <ul class="kartu daftar">
            <?php foreach ($terbaru as $p): ?>
            <li>
                <div><b><?= e($p['pembeli']) ?></b> <small><?= e(date('d/m/Y H:i', strtotime($p['waktu']))) ?>, <?= rupiah($p['total']) ?></small></div>
                <?= lencanaStatus($p['status']) ?>
            </li>
            <?php endforeach ?>
        </ul>
        <?php else: ?><p class="kartu kosong">Belum ada pesanan</p><?php endif ?>
    </section>
    <section>
        <div class="judul"><h2>Stok menipis</h2> <a href="produk.php">Kelola produk</a></div>
        <?php if ($menipis): ?>
        <ul class="kartu daftar">
            <?php foreach ($menipis as $b): ?>
            <li>
                <?= fotoProduk($b['gambar']) ?>
                <div><b><?= e($b['nm_brg']) ?></b> <small>Sisa <?= e("{$b['stok']} {$b['satuan']}") ?></small></div>
                <a class="tombol garis" href="form_produk.php?kd_brg=<?= e(urlencode($b['kd_brg'])) ?>">Edit</a>
            </li>
            <?php endforeach ?>
        </ul>
        <?php else: ?><p class="kartu kosong">Stok semua produk masih cukup</p><?php endif ?>
    </section>
</div>
<?php kaki();
