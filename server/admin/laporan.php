<?php
require 'sesi.php';
require '../laporan.php';
wajibLogin();

const BARIS_TAMPIL = 200;

$periodik = ($_GET['tab'] ?? '') === 'periodik';
$dari = $sampai = null;
$error = '';
if ($periodik) {
    // Bawaannya bulan ini
    $dari = $_GET['dari'] ?? date('Y-m-01');
    $sampai = $_GET['sampai'] ?? date('Y-m-t');
    $error = periksaPeriode($dari, $sampai);
}
$laporan = $error ? null : ambilLaporan($connection, $dari, $sampai);
$alamatExport = 'export.php?' . http_build_query(array_filter(['dari' => $dari, 'sampai' => $sampai]));

kepala('Laporan Penjualan');
?>
<nav class="tab">
    <a href="laporan.php" <?= $periodik ? '' : 'aria-current="page"' ?>>Global</a>
    <a href="laporan.php?tab=periodik" <?= $periodik ? 'aria-current="page"' : '' ?>>Periodik</a>
</nav>
<?php if ($periodik): ?>
<form class="baris">
    <input type="hidden" name="tab" value="periodik">
    <label>Dari <input type="date" name="dari" value="<?= is_string($dari) ? e($dari) : '' ?>" required></label>
    <label>Sampai <input type="date" name="sampai" value="<?= is_string($sampai) ? e($sampai) : '' ?>" required></label>
    <button class="tombol">Tampilkan</button>
</form>
<?php endif ?>
<?php if ($error): ?><p class="pesan gagal"><?= e($error) ?></p><?php endif ?>
<?php if ($laporan): $r = $laporan['ringkasan']; ?>
<section class="kartu angka-angka">
    <div><b><?= rupiah($r['penjualan']) ?></b> Penjualan tanpa ongkir</div>
    <div><b><?= $r['jumlah_pesanan'] ?></b> Pesanan lunas</div>
    <div><b><?= rupiah($r['ongkir']) ?></b> Ongkir</div>
</section>
<?php if (!$laporan['pesanan']): ?>
<p class="kartu kosong">Belum ada pesanan lunas <?= $periodik ? 'pada periode ini' : '' ?></p>
<?php else: ?>
<p>
    <a class="tombol" href="<?= e($alamatExport) ?>&amp;jenis=excel"><?= ikon('unduh') ?>Export Excel</a>
    <a class="tombol garis" href="<?= e($alamatExport) ?>&amp;jenis=pdf"><?= ikon('unduh') ?>Export PDF</a>
</p>
<h2>Penjualan per Produk</h2>
<div class="kartu gulir polos">
<table>
    <tr><th>Produk</th><th class="angka">Terjual</th><th class="angka">Subtotal</th></tr>
    <?php foreach ($laporan['per_produk'] as $d): ?>
    <tr><td><?= e($d['nm_brg']) ?></td><td class="angka"><?= $d['jumlah'] ?></td><td class="angka"><?= rupiah($d['subtotal']) ?></td></tr>
    <?php endforeach ?>
</table>
</div>
<h2>Daftar Pesanan</h2>
<?php if (count($laporan['pesanan']) > BARIS_TAMPIL): ?>
<p>Menampilkan <?= BARIS_TAMPIL ?> pesanan terakhir. Daftar lengkapnya ada di file export.</p>
<?php endif ?>
<div class="kartu gulir">
<table class="susun">
    <tr>
        <th>Waktu</th><th>Pembeli</th><th>Metode</th>
        <th class="angka">Penjualan</th><th class="angka">Ongkir</th><th class="angka">Total</th>
    </tr>
    <?php foreach (array_slice(array_reverse($laporan['pesanan']), 0, BARIS_TAMPIL) as $p): ?>
    <tr>
        <td data-judul="Waktu"><?= e(date('d/m/Y H:i', strtotime($p['waktu']))) ?></td>
        <td data-judul="Pembeli"><?= e($p['pembeli']) ?></td>
        <td data-judul="Metode"><?= e(ucfirst($p['metode'])) ?></td>
        <td data-judul="Penjualan" class="angka"><?= rupiah($p['penjualan']) ?></td>
        <td data-judul="Ongkir" class="angka"><?= rupiah($p['ongkir']) ?></td>
        <td data-judul="Total" class="angka"><?= rupiah($p['total']) ?></td>
    </tr>
    <?php endforeach ?>
</table>
</div>
<?php endif ?>
<?php endif ?>
<?php kaki();
