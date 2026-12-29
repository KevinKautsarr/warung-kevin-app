<?php
require 'sesi.php';
require '../gambar.php';
wajibLogin();

// Sama dengan pilihan kategori di aplikasi
const KATEGORI = ['Menu Ikan', 'Gorengan', 'Pelengkap', 'Minuman'];

// Jika ada kd_brg di alamat berarti mode edit
$kode = $_GET['kd_brg'] ?? '';
$edit = $kode !== '';
$b = ['kd_brg' => '', 'nm_brg' => '', 'satuan' => 'Porsi', 'harga' => '', 'harga_beli' => '',
    'stok' => '', 'stok_min' => '', 'deskripsi' => '', 'kategori' => 'Menu Ikan', 'gambar' => ''];
if ($edit) {
    $stmt = $connection->prepare("SELECT * FROM produk WHERE kd_brg = ?");
    $stmt->bind_param("s", $kode);
    $stmt->execute();
    $b = $stmt->get_result()->fetch_assoc();
    if (!$b) {
        header('Location: produk.php');
        exit;
    }
}

$error = '';
if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    cekToken();
    $gambarLama = $b['gambar'];
    foreach (['nm_brg', 'satuan', 'deskripsi', 'kategori', 'harga', 'harga_beli', 'stok', 'stok_min'] as $kolom) {
        $b[$kolom] = trim($_POST[$kolom] ?? '');
    }
    if (!$edit) {
        $b['kd_brg'] = strtoupper(trim($_POST['kd_brg'] ?? ''));
    }

    // Validasi isi form
    if (!preg_match('/^[A-Z0-9-]{1,6}$/', $b['kd_brg'])) {
        $error = 'Kode maksimal 6 karakter, contoh B-0009';
    } elseif ($b['nm_brg'] === '' || mb_strlen($b['nm_brg']) > 30) {
        $error = 'Nama produk wajib diisi, maksimal 30 karakter';
    } elseif ($b['satuan'] === '' || mb_strlen($b['satuan']) > 10) {
        $error = 'Satuan wajib diisi, maksimal 10 karakter';
    } elseif ($b['deskripsi'] === '' || mb_strlen($b['deskripsi']) > 255) {
        $error = 'Deskripsi wajib diisi, maksimal 255 karakter';
    } elseif (!in_array($b['kategori'], KATEGORI, true)) {
        $error = 'Kategori tidak dikenal';
    } else {
        foreach (['harga', 'harga_beli', 'stok', 'stok_min'] as $kolom) {
            if (!ctype_digit($b[$kolom]) || strlen($b[$kolom]) > 9) {
                $error = 'Harga dan stok harus berupa angka';
            }
        }
    }

    // Upload gambar jika ada file yang dipilih
    $adaGambar = ($_FILES['gambar']['error'] ?? UPLOAD_ERR_NO_FILE) !== UPLOAD_ERR_NO_FILE;
    if (!$error && $adaGambar) {
        $ekstensi = cekGambar($_FILES['gambar']);
        if ($ekstensi) {
            $b['gambar'] = bin2hex(random_bytes(8)) . ".$ekstensi";
            if (!move_uploaded_file($_FILES['gambar']['tmp_name'], "../gambar/{$b['gambar']}")) {
                $error = 'Gambar gagal disimpan';
            }
        } else {
            $error = 'Gambar harus JPG, PNG, atau WEBP, maksimal 2 MB';
        }
    }

    if (!$error) {
        $sql = $edit
            ? "UPDATE produk SET nm_brg = ?, satuan = ?, harga = ?, harga_beli = ?, stok = ?,
               stok_min = ?, deskripsi = ?, kategori = ?, gambar = ? WHERE kd_brg = ?"
            : "INSERT INTO produk (nm_brg, satuan, harga, harga_beli, stok, stok_min,
               deskripsi, kategori, gambar, kd_brg) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)";
        try {
            $stmt = $connection->prepare($sql);
            $stmt->bind_param("ssddiissss", $b['nm_brg'], $b['satuan'], $b['harga'], $b['harga_beli'],
                $b['stok'], $b['stok_min'], $b['deskripsi'], $b['kategori'], $b['gambar'], $b['kd_brg']);
            $stmt->execute();
            // Gambar lama dihapus setelah diganti
            if ($gambarLama && $gambarLama !== $b['gambar']) {
                @unlink('../gambar/' . basename($gambarLama));
            }
            $_SESSION['pesan'] = $edit ? 'Produk berhasil diubah' : 'Produk berhasil ditambahkan';
            header('Location: produk.php');
            exit;
        } catch (mysqli_sql_exception $e) {
            // Kode 1062 berarti kd_brg sudah ada di tabel
            $error = $e->getCode() == 1062 ? 'Kode produk sudah dipakai' : 'Produk gagal disimpan';
            if ($adaGambar) {
                @unlink("../gambar/{$b['gambar']}");
            }
        }
    }
    $b['gambar'] = $gambarLama;
}

kepala($edit ? 'Edit Produk' : 'Tambah Produk');
?>
<?php if ($error): ?><p class="pesan gagal"><?= e($error) ?></p><?php endif ?>
<form method="post" enctype="multipart/form-data" class="kartu formulir">
    <?= inputToken() ?>
    <label>Kode Produk <input name="kd_brg" maxlength="6" value="<?= e($b['kd_brg']) ?>" <?= $edit ? 'disabled' : 'required' ?>></label>
    <label>Nama Produk <input name="nm_brg" maxlength="30" value="<?= e($b['nm_brg']) ?>" required></label>
    <label>Harga Jual <input type="number" name="harga" min="0" value="<?= e($b['harga']) ?>" required></label>
    <label>Harga Beli <input type="number" name="harga_beli" min="0" value="<?= e($b['harga_beli']) ?>" required></label>
    <label>Stok <input type="number" name="stok" min="0" value="<?= e($b['stok']) ?>" required></label>
    <label>Stok Minimum <input type="number" name="stok_min" min="0" value="<?= e($b['stok_min']) ?>" required></label>
    <label>Satuan <input name="satuan" maxlength="10" value="<?= e($b['satuan']) ?>" required></label>
    <label>Kategori
        <select name="kategori">
            <?php foreach (KATEGORI as $k): ?>
            <option <?= $k === $b['kategori'] ? 'selected' : '' ?>><?= $k ?></option>
            <?php endforeach ?>
        </select>
    </label>
    <label class="lebar">Deskripsi <textarea name="deskripsi" maxlength="255" rows="3" required><?= e($b['deskripsi']) ?></textarea></label>
    <div class="lebar gambar-lama">
        <?php if ($b['gambar']): ?><?= fotoProduk($b['gambar']) ?><?php endif ?>
        <label>Gambar <input type="file" name="gambar" accept="image/jpeg,image/png,image/webp">
            <small>JPG, PNG, atau WEBP, maksimal 2 MB</small></label>
    </div>
    <div class="lebar">
        <button class="tombol">Simpan</button>
        <a class="tombol garis" href="produk.php">Batal</a>
    </div>
</form>
<?php kaki();
