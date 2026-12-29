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

kepala('Dashboard');
?>
<section class="ringkasan">
    <a href="laporan.php?tab=periodik&amp;dari=<?= $hariIni ?>&amp;sampai=<?= $hariIni ?>"><b><?= rupiah($penjualan) ?></b> Penjualan hari ini</a>
    <a href="pesanan.php?perlu=1"><b><?= $hitung['perlu'] ?></b> Pesanan perlu dicek</a>
    <a href="produk.php"><b><?= $hitung['produk'] ?></b> Produk, <?= $hitung['menipis'] ?> stoknya menipis</a>
    <a href="konsumen.php"><b><?= $hitung['konsumen'] ?></b> Konsumen</a>
</section>
<?php kaki();
