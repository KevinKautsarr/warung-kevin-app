<?php
require 'sesi.php';
wajibLogin();

$produk = $connection->query("SELECT * FROM produk ORDER BY kd_brg")->fetch_all(MYSQLI_ASSOC);

kepala('Daftar Produk');
?>
<p><a class="tombol" href="form_produk.php"><?= ikon('tambah') ?>Tambah Produk</a></p>
<div class="kartu gulir">
<table class="susun produk">
    <tr>
        <th>Gambar</th><th>Kode</th><th>Nama Produk</th><th>Kategori</th><th>Satuan</th>
        <th class="angka">Harga Jual</th><th class="angka">Harga Beli</th>
        <th class="angka">Stok</th><th class="angka">Stok Min</th><th>Aksi</th>
    </tr>
    <?php foreach ($produk as $b): ?>
    <tr>
        <td><?= fotoProduk($b['gambar']) ?></td>
        <td data-judul="Kode"><?= e($b['kd_brg']) ?></td>
        <td data-judul="Nama"><b><?= e($b['nm_brg']) ?></b></td>
        <td data-judul="Kategori"><?= e($b['kategori']) ?></td>
        <td data-judul="Satuan"><?= e($b['satuan']) ?></td>
        <td class="angka" data-judul="Harga Jual"><?= rupiah($b['harga']) ?></td>
        <td class="angka" data-judul="Harga Beli"><?= rupiah($b['harga_beli']) ?></td>
        <td class="angka" data-judul="Stok"><?= e($b['stok']) ?></td>
        <td class="angka" data-judul="Stok Min"><?= e($b['stok_min']) ?></td>
        <td class="aksi">
            <a class="tombol garis" href="form_produk.php?kd_brg=<?= e(urlencode($b['kd_brg'])) ?>">Edit</a>
            <form method="post" action="hapus_produk.php" onsubmit="return confirm('Hapus produk ini?')">
                <?= inputToken() ?>
                <input type="hidden" name="kd_brg" value="<?= e($b['kd_brg']) ?>">
                <button class="tombol merah">Hapus</button>
            </form>
        </td>
    </tr>
    <?php endforeach ?>
</table>
<?php if (!$produk): ?><p class="kosong">Belum ada data produk</p><?php endif ?>
</div>
<?php kaki();
