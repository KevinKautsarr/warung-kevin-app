<?php
require 'sesi.php';
wajibLogin();

$barang = $connection->query("SELECT * FROM barang ORDER BY kd_brg")->fetch_all(MYSQLI_ASSOC);

kepala('Daftar Barang');
?>
<p><a class="tombol" href="form_barang.php">Tambah Barang</a></p>
<div class="kartu gulir">
<table>
    <tr>
        <th>Gambar</th><th>Kode</th><th>Nama Barang</th><th>Satuan</th>
        <th class="angka">Harga Jual</th><th class="angka">Harga Beli</th>
        <th class="angka">Stok</th><th class="angka">Stok Min</th><th>Aksi</th>
    </tr>
    <?php foreach ($barang as $b): ?>
    <tr>
        <td><?php if ($b['gambar']): ?><img src="../gambar/<?= e(rawurlencode($b['gambar'])) ?>" alt=""><?php endif ?></td>
        <td><?= e($b['kd_brg']) ?></td>
        <td><?= e($b['nm_brg']) ?></td>
        <td><?= e($b['satuan']) ?></td>
        <td class="angka"><?= rupiah($b['harga']) ?></td>
        <td class="angka"><?= rupiah($b['harga_beli']) ?></td>
        <td class="angka"><?= e($b['stok']) ?></td>
        <td class="angka"><?= e($b['stok_min']) ?></td>
        <td class="aksi">
            <a class="tombol garis" href="form_barang.php?kd_brg=<?= e(urlencode($b['kd_brg'])) ?>">Edit</a>
            <form method="post" action="hapus_barang.php" onsubmit="return confirm('Hapus barang ini?')">
                <?= inputToken() ?>
                <input type="hidden" name="kd_brg" value="<?= e($b['kd_brg']) ?>">
                <button class="tombol merah">Hapus</button>
            </form>
        </td>
    </tr>
    <?php endforeach ?>
</table>
<?php if (!$barang): ?><p>Belum ada data barang</p><?php endif ?>
</div>
<?php kaki();
