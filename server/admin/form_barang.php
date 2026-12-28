<?php
require 'sesi.php';
wajibLogin();

// Jika ada kd_brg di alamat berarti mode edit
$kode = $_GET['kd_brg'] ?? '';
$edit = $kode !== '';
$b = ['kd_brg' => '', 'nm_brg' => '', 'satuan' => 'Porsi', 'harga' => '', 'harga_beli' => '',
    'stok' => '', 'stok_min' => '', 'deskripsi' => '', 'kategori' => 'Menu Ikan', 'gambar' => ''];
if ($edit) {
    $stmt = $connection->prepare("SELECT * FROM barang WHERE kd_brg = ?");
    $stmt->bind_param("s", $kode);
    $stmt->execute();
    $b = $stmt->get_result()->fetch_assoc();
    if (!$b) {
        header('Location: barang.php');
        exit;
    }
}

// Memeriksa gambar yang diupload, mengembalikan ekstensi file jika benar
function cekGambar($file)
{
    $jenis = ['image/jpeg' => 'jpg', 'image/png' => 'png', 'image/webp' => 'webp'];
    if ($file['error'] !== UPLOAD_ERR_OK || $file['size'] > 2 * 1024 * 1024) {
        return null;
    }
    $info = @getimagesize($file['tmp_name']);
    return $info ? ($jenis[$info['mime']] ?? null) : null;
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
        $error = 'Nama barang wajib diisi, maksimal 30 karakter';
    } elseif ($b['satuan'] === '' || mb_strlen($b['satuan']) > 10) {
        $error = 'Satuan wajib diisi, maksimal 10 karakter';
    } elseif ($b['deskripsi'] === '' || mb_strlen($b['deskripsi']) > 255) {
        $error = 'Deskripsi wajib diisi, maksimal 255 karakter';
    } elseif (!in_array($b['kategori'], ['Menu Ikan', 'Minuman'], true)) {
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
            ? "UPDATE barang SET nm_brg = ?, satuan = ?, harga = ?, harga_beli = ?, stok = ?,
               stok_min = ?, deskripsi = ?, kategori = ?, gambar = ? WHERE kd_brg = ?"
            : "INSERT INTO barang (nm_brg, satuan, harga, harga_beli, stok, stok_min,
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
            $_SESSION['pesan'] = $edit ? 'Barang berhasil diubah' : 'Barang berhasil ditambahkan';
            header('Location: barang.php');
            exit;
        } catch (mysqli_sql_exception $e) {
            // Kode 1062 berarti kd_brg sudah ada di tabel
            $error = $e->getCode() == 1062 ? 'Kode barang sudah dipakai' : 'Barang gagal disimpan';
            if ($adaGambar) {
                @unlink("../gambar/{$b['gambar']}");
            }
        }
    }
    $b['gambar'] = $gambarLama;
}

kepala($edit ? 'Edit Barang' : 'Tambah Barang');
?>
<?php if ($error): ?><p class="pesan gagal"><?= e($error) ?></p><?php endif ?>
<form method="post" enctype="multipart/form-data" class="kartu formulir">
    <?= inputToken() ?>
    <label>Kode Barang <input name="kd_brg" maxlength="6" value="<?= e($b['kd_brg']) ?>" <?= $edit ? 'disabled' : 'required' ?>></label>
    <label>Nama Barang <input name="nm_brg" maxlength="30" value="<?= e($b['nm_brg']) ?>" required></label>
    <label>Harga Jual <input type="number" name="harga" min="0" value="<?= e($b['harga']) ?>" required></label>
    <label>Harga Beli <input type="number" name="harga_beli" min="0" value="<?= e($b['harga_beli']) ?>" required></label>
    <label>Stok <input type="number" name="stok" min="0" value="<?= e($b['stok']) ?>" required></label>
    <label>Stok Minimum <input type="number" name="stok_min" min="0" value="<?= e($b['stok_min']) ?>" required></label>
    <label>Satuan <input name="satuan" maxlength="10" value="<?= e($b['satuan']) ?>" required></label>
    <label>Kategori
        <select name="kategori">
            <?php foreach (['Menu Ikan', 'Minuman'] as $k): ?>
            <option <?= $k === $b['kategori'] ? 'selected' : '' ?>><?= $k ?></option>
            <?php endforeach ?>
        </select>
    </label>
    <label class="lebar">Deskripsi <textarea name="deskripsi" maxlength="255" rows="3" required><?= e($b['deskripsi']) ?></textarea></label>
    <label class="lebar">Gambar <input type="file" name="gambar" accept="image/jpeg,image/png,image/webp"></label>
    <div class="lebar">
        <button class="tombol">Simpan</button>
        <a class="tombol garis" href="barang.php">Batal</a>
    </div>
</form>
<?php kaki();
