<?php
require 'sesi.php';

if (!empty($_SESSION['admin'])) {
    header('Location: index.php');
    exit;
}

$error = '';
if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    cekToken();
    // Password di tabel user disimpan dalam bentuk MD5, hak_akses 1 berarti admin
    $userId = trim($_POST['user_id'] ?? '');
    $password = md5($_POST['password'] ?? '');
    $stmt = $connection->prepare(
        "SELECT name FROM user WHERE user_id = ? AND password = ? AND hak_akses = 1");
    $stmt->bind_param("ss", $userId, $password);
    $stmt->execute();
    $user = $stmt->get_result()->fetch_assoc();

    if ($user) {
        session_regenerate_id(true);
        $_SESSION['admin'] = $user['name'];
        header('Location: index.php');
        exit;
    }
    $error = 'User ID atau password salah';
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
    <img src="logo.png" alt="">
    <h1>Admin Warung Kevin</h1>
    <?php if ($error): ?><p class="pesan gagal"><?= e($error) ?></p><?php endif ?>
    <?= inputToken() ?>
    <label>User ID <input name="user_id" value="<?= e($_POST['user_id'] ?? '') ?>" required autofocus></label>
    <label>Password <input type="password" name="password" required></label>
    <button class="tombol">Login</button>
</form>
</body>
</html>
