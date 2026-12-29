<?php
require 'sesi.php';
wajibLogin();

$ringkasan = $connection->query(
    "SELECT COUNT(*) AS jumlah, COALESCE(SUM(stok), 0) AS stok,
            COALESCE(SUM(stok <= stok_min), 0) AS menipis FROM produk")->fetch_assoc();
$jumlahUser = $connection->query("SELECT COUNT(*) AS jumlah FROM user")->fetch_assoc()['jumlah'];

kepala('Dashboard');
?>
<section class="ringkasan">
    <div><b><?= $ringkasan['jumlah'] ?></b> Produk</div>
    <div><b><?= $ringkasan['stok'] ?></b> Total Stok</div>
    <div><b><?= $ringkasan['menipis'] ?></b> Stok Menipis</div>
    <div><b><?= $jumlahUser ?></b> User</div>
</section>
<?php kaki();
