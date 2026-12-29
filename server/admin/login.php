<?php
require 'sesi.php';
require '../akun.php';

if (!empty($_SESSION['admin'])) {
    header('Location: index.php');
    exit;
}

$error = '';
if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    cekToken();
    // hak_akses 1 berarti admin
    $userId = trim($_POST['user_id'] ?? '');
    $user = cariUser($connection, 'user_id', $userId);
    $terkunci = terkunci($connection, $userId);
    $password = (string) ($_POST['password'] ?? '');
    if (!$terkunci && $user && passwordAwalCocok($user, $password, env('ADMIN_PASSWORD'))) {
        gantiPassword($connection, $user['id'], $password);
        $user = cariUser($connection, 'user_id', $userId);
    }

    if (!$terkunci && $user && (int) $user['hak_akses'] === 1
        && cocokPassword($connection, $user, $password)) {
        session_regenerate_id(true);
        $_SESSION['admin'] = $user['name'];
        header('Location: index.php');
        exit;
    }
    if (!$terkunci) {
        catatGagal($connection, $userId);
    }
    $error = $terkunci
        ? 'Terlalu banyak percobaan, coba lagi 10 menit lagi'
        : 'User ID atau password salah';
}
?>
<!DOCTYPE html>
<html lang="id">
<head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Login | Admin Warung Kevin</title>
    <link rel="icon" href="logo.png">
    <link rel="stylesheet" href="style.css">
</head>
<body class="login">
<form method="post" class="kartu">
    <img src="ikan_api.png" alt="">
    <h1>Admin Warung Kevin</h1>
    <?php if ($error): ?><p class="pesan gagal"><?= e($error) ?></p><?php endif ?>
    <?= inputToken() ?>
    <label>User ID <input name="user_id" autocomplete="username" value="<?= e($_POST['user_id'] ?? '') ?>" required autofocus></label>
    <label>Password <input type="password" name="password" autocomplete="current-password" required></label>
    <button class="tombol">Login</button>
</form>
</body>
</html>
