<?php
// Fungsi bersama untuk halaman admin
// Di hosting, cookie login hanya dikirim lewat HTTPS
$https = ($_SERVER['HTTPS'] ?? 'off') !== 'off' || ($_SERVER['HTTP_X_FORWARDED_PROTO'] ?? '') === 'https';
session_set_cookie_params(['httponly' => true, 'samesite' => 'Lax', 'secure' => $https]);
session_start();
require __DIR__ . '/../koneksi.php';

$_SESSION['token'] ??= bin2hex(random_bytes(16));

// Transfer yang buktinya sudah dikirim dan pesanan tunai menunggu keputusan admin
const SYARAT_PERLU_DICEK = "(status = 'dicek' OR (metode = 'tunai' AND status = 'menunggu'))";

// Mengamankan teks sebelum ditampilkan di HTML
function e($teks)
{
    return htmlspecialchars((string) $teks, ENT_QUOTES);
}

function rupiah($angka)
{
    return 'Rp. ' . number_format($angka, 0, ',', '.');
}

// Halaman hanya boleh dibuka setelah login sebagai admin
function wajibLogin()
{
    if (empty($_SESSION['admin'])) {
        header('Location: login.php');
        exit;
    }
}

// Memastikan form benar-benar dikirim dari halaman admin
function cekToken()
{
    if (!hash_equals($_SESSION['token'], (string) ($_POST['token'] ?? ''))) {
        http_response_code(403);
        exit('Sesi tidak valid, silakan muat ulang halaman.');
    }
}

function inputToken()
{
    return '<input type="hidden" name="token" value="' . e($_SESSION['token']) . '">';
}

// Bagian atas halaman: menu samping dan judul
function kepala($judul)
{
    $pesan = $_SESSION['pesan'] ?? '';
    $gagal = $_SESSION['pesan_gagal'] ?? '';
    unset($_SESSION['pesan'], $_SESSION['pesan_gagal']);
    ?>
<!DOCTYPE html>
<html lang="id">
<head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title><?= e($judul) ?> | Admin Warung Kevin</title>
    <link rel="icon" href="logo.png">
    <link rel="stylesheet" href="style.css">
</head>
<body>
<aside>
    <div class="merek"><img src="logo.png" alt=""> Warung Kevin</div>
    <nav>
        <?php foreach (['index' => 'Dashboard', 'produk' => 'Produk', 'pesanan' => 'Pesanan',
            'konsumen' => 'Konsumen', 'laporan' => 'Laporan'] as $file => $menu): ?>
        <a href="<?= $file ?>.php" class="<?= str_contains($judul, $menu) ? 'aktif' : '' ?>"><?= $menu ?></a>
        <?php endforeach ?>
    </nav>
</aside>
<main>
    <header>
        <h1><?= e($judul) ?></h1>
        <form method="post" action="logout.php">
            <?= inputToken() ?>
            <?= e($_SESSION['admin']) ?>
            <button class="tombol garis">Logout</button>
        </form>
    </header>
    <?php if ($pesan): ?><p class="pesan"><?= e($pesan) ?></p><?php endif ?>
    <?php if ($gagal): ?><p class="pesan gagal"><?= e($gagal) ?></p><?php endif ?>
    <?php
}

function kaki()
{
    echo "</main>\n</body>\n</html>";
}
