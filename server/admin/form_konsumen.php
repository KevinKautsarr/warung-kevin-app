<?php
require 'sesi.php';
require '../akun.php';
wajibLogin();

// Jika ada id di alamat berarti mode edit
$id = (int) ($_GET['id'] ?? 0);
$k = ['nama' => '', 'no_hp' => '', 'alamat' => '', 'user_id' => ''];
if ($id) {
    $stmt = $connection->prepare(
        'SELECT k.*, u.user_id FROM konsumen k JOIN user u ON u.id = k.id_user WHERE k.id = ?');
    $stmt->execute([$id]);
    $k = $stmt->get_result()->fetch_assoc();
    if (!$k) {
        header('Location: konsumen.php');
        exit;
    }
}

$error = '';
if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    cekToken();
    $isian = [];
    foreach ($id ? ['nama', 'no_hp', 'alamat'] : ['nama', 'no_hp', 'alamat', 'user_id'] as $kolom) {
        $isian[$kolom] = $k[$kolom] = is_string($_POST[$kolom] ?? null) ? trim($_POST[$kolom]) : '';
    }
    // Saat edit, password yang kosong berarti tidak diganti
    $password = is_string($_POST['password'] ?? null) ? $_POST['password'] : '';
    if (!$id || $password !== '') {
        $isian['password'] = $password;
    }
    $error = periksaAkun($isian);

    if (!$error) {
        $connection->begin_transaction();
        try {
            if ($id) {
                $connection->prepare('UPDATE konsumen SET nama = ?, no_hp = ?, alamat = ? WHERE id = ?')
                    ->execute([$k['nama'], $k['no_hp'], $k['alamat'], $id]);
                $connection->prepare('UPDATE user SET name = ? WHERE id = ?')->execute([$k['nama'], $k['id_user']]);
                if ($password !== '') {
                    gantiPassword($connection, $k['id_user'], $password);
                    // Aplikasi konsumen harus masuk ulang dengan password baru
                    $connection->prepare('DELETE FROM token_login WHERE id_user = ?')->execute([$k['id_user']]);
                }
            } else {
                buatAkun($connection, $isian);
            }
            $connection->commit();
            $_SESSION['pesan'] = $id ? 'Konsumen berhasil diubah' : 'Konsumen berhasil ditambahkan';
            header('Location: konsumen.php');
            exit;
        } catch (mysqli_sql_exception $e) {
            $connection->rollback();
            // Kode 1062 berarti username sudah ada di tabel
            if ($e->getCode() !== 1062) {
                throw $e;
            }
            $error = 'Username sudah dipakai, coba yang lain';
        }
    }
}

kepala($id ? 'Edit Konsumen' : 'Tambah Konsumen');
?>
<?php if ($error): ?><p class="pesan gagal"><?= e($error) ?></p><?php endif ?>
<form method="post" class="kartu formulir">
    <?= inputToken() ?>
    <label>Nama <input name="nama" maxlength="50" value="<?= e($k['nama']) ?>" required></label>
    <label>Nomor HP <input name="no_hp" type="tel" maxlength="15" value="<?= e($k['no_hp']) ?>" required></label>
    <label class="lebar">Alamat <textarea name="alamat" maxlength="200" rows="2" required><?= e($k['alamat']) ?></textarea></label>
    <label>Username <input name="user_id" maxlength="30" autocomplete="off" value="<?= e($k['user_id']) ?>" <?= $id ? 'disabled' : 'required' ?>></label>
    <label><?= $id ? 'Password Baru (kosongkan jika tidak diganti)' : 'Password' ?>
        <input type="password" name="password" minlength="8" maxlength="72" autocomplete="new-password" <?= $id ? '' : 'required' ?>></label>
    <div class="lebar">
        <button class="tombol">Simpan</button>
        <a class="tombol garis" href="konsumen.php">Batal</a>
    </div>
</form>
<?php kaki();
