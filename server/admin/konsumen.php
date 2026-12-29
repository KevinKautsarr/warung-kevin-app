<?php
require 'sesi.php';
wajibLogin();

const PER_HALAMAN = 25;

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    cekToken();
    $id = (int) ($_POST['hapus'] ?? 0);
    $stmt = $connection->prepare('SELECT id_user FROM konsumen WHERE id = ?');
    $stmt->execute([$id]);
    $idUser = $stmt->get_result()->fetch_row()[0] ?? null;
    if ($idUser) {
        $connection->begin_transaction();
        try {
            $connection->prepare('DELETE FROM konsumen WHERE id = ?')->execute([$id]);
            $connection->prepare('DELETE FROM user WHERE id = ?')->execute([$idUser]);
            $connection->commit();
            $_SESSION['pesan'] = 'Konsumen berhasil dihapus';
        } catch (mysqli_sql_exception $e) {
            $connection->rollback();
            // Kode 1451 berarti datanya masih dipakai tabel jual
            if ($e->getCode() !== 1451) {
                throw $e;
            }
            $_SESSION['pesan_gagal'] = 'Konsumen ini punya riwayat pesanan sehingga tidak bisa dihapus';
        }
    }
    header('Location: konsumen.php');
    exit;
}

$cari = is_string($_GET['cari'] ?? null) ? trim($_GET['cari']) : '';
// Tanda % dan _ dicari apa adanya
$pola = '%' . addcslashes($cari, '%_\\') . '%';
$dari = 'FROM konsumen k JOIN user u ON u.id = k.id_user
         WHERE k.nama LIKE ? OR u.user_id LIKE ? OR k.no_hp LIKE ?';
$stmt = $connection->prepare("SELECT COUNT(*) $dari");
$stmt->execute([$pola, $pola, $pola]);
$jumlah = $stmt->get_result()->fetch_row()[0];
$halamanAkhir = max(1, (int) ceil($jumlah / PER_HALAMAN));
$halaman = min($halamanAkhir, max(1, (int) ($_GET['halaman'] ?? 1)));

$stmt = $connection->prepare(
    "SELECT k.*, u.user_id,
            (SELECT COUNT(*) FROM jual j WHERE j.id_konsumen = k.id) AS pesanan,
            (SELECT COALESCE(SUM(j.total), 0) FROM jual j
             WHERE j.id_konsumen = k.id AND j.status = 'lunas') AS belanja
     $dari ORDER BY k.nama, k.id LIMIT " . PER_HALAMAN . ' OFFSET ' . ($halaman - 1) * PER_HALAMAN);
$stmt->execute([$pola, $pola, $pola]);
$konsumen = $stmt->get_result()->fetch_all(MYSQLI_ASSOC);

kepala('Kelola Konsumen');
?>
<form class="baris">
    <label>Cari nama, username, atau nomor HP
        <input type="search" name="cari" value="<?= e($cari) ?>"></label>
    <button class="tombol garis">Cari</button>
    <a class="tombol kanan" href="form_konsumen.php"><?= ikon('tambah') ?>Tambah Konsumen</a>
</form>
<div class="kartu gulir">
<?php if (!$konsumen): ?>
<p class="kartu kosong"><?= $cari === '' ? 'Belum ada konsumen' : 'Konsumen tidak ditemukan' ?></p>
<?php else: ?>
<table class="susun">
    <tr>
        <th>Nama</th><th>Username</th><th>Nomor HP</th><th>Alamat</th>
        <th class="angka">Pesanan</th><th class="angka">Belanja Lunas</th><th>Aksi</th>
    </tr>
    <?php foreach ($konsumen as $k): ?>
    <tr>
        <td class="panjang" data-judul="Nama"><b><?= e($k['nama']) ?></b></td>
        <td data-judul="Username"><?= e($k['user_id']) ?></td>
        <td data-judul="Nomor HP"><?= e($k['no_hp'] ?: '-') ?></td>
        <td class="panjang" data-judul="Alamat"><?= e($k['alamat'] ?: '-') ?></td>
        <td class="angka" data-judul="Pesanan"><?= $k['pesanan'] ?></td>
        <td class="angka" data-judul="Belanja Lunas"><?= rupiah($k['belanja']) ?></td>
        <td class="aksi">
            <a class="tombol garis" href="form_konsumen.php?id=<?= $k['id'] ?>">Edit</a>
            <form method="post" onsubmit="return confirm('Hapus konsumen ini?')">
                <?= inputToken() ?>
                <button class="tombol merah" name="hapus" value="<?= $k['id'] ?>">Hapus</button>
            </form>
        </td>
    </tr>
    <?php endforeach ?>
</table>
<?php endif ?>
</div>
<?php if ($halamanAkhir > 1): ?>
<p class="halaman">
    <?php if ($halaman > 1): ?><a class="tombol garis" href="?<?= e(http_build_query(['cari' => $cari, 'halaman' => $halaman - 1])) ?>">Sebelumnya</a><?php endif ?>
    Halaman <?= $halaman ?> dari <?= $halamanAkhir ?>
    <?php if ($halaman < $halamanAkhir): ?><a class="tombol garis" href="?<?= e(http_build_query(['cari' => $cari, 'halaman' => $halaman + 1])) ?>">Berikutnya</a><?php endif ?>
</p>
<?php endif ?>
<?php kaki();
