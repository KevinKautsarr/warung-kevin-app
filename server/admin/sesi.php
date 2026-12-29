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

// Ikon garis untuk menu, digambar dengan ketebalan yang sama
function ikon($nama)
{
    $gambar = [
        'index' => '<path d="M4 11l8-7 8 7v8a1 1 0 0 1-1 1h-4v-6H9v6H5a1 1 0 0 1-1-1z"/>',
        'produk' => '<path d="M3 12s3.5-6 9-6c3.5 0 6 2.5 7 4l2.5-2v8L19 14c-1 1.5-3.5 4-7 4-5.5 0-9-6-9-6z"/><path d="M8 11.5v.01"/>',
        'pesanan' => '<path d="M6 3h12v18l-3-2-3 2-3-2-3 2z"/><path d="M9.5 8.5h5M9.5 12.5h5"/>',
        'konsumen' => '<circle cx="12" cy="8" r="4"/><path d="M4 20c.8-3.6 4-5.5 8-5.5s7.2 1.9 8 5.5"/>',
        'laporan' => '<path d="M4 20h16M7 16v-5M12 16V5M17 16V9"/>',
        'tambah' => '<path d="M12 5v14M5 12h14"/>',
        'unduh' => '<path d="M12 4v11M7 11l5 5 5-5M5 20h14"/>',
    ];
    return '<svg class="ikon" viewBox="0 0 24 24" aria-hidden="true">' . $gambar[$nama] . '</svg>';
}

// Foto produk, atau kotak lembut jika belum ada fotonya
function fotoProduk($gambar)
{
    return $gambar
        ? '<img class="foto" src="../gambar/' . e(rawurlencode($gambar)) . '" alt="">'
        : '<span class="foto"></span>';
}

// Tulisan status yang sama dengan di aplikasi
function lencanaStatus($status)
{
    $nama = ['lunas' => 'Lunas', 'dicek' => 'Bukti perlu dicek', 'ditolak' => 'Bukti ditolak',
        'gagal' => 'Gagal', 'menunggu' => 'Menunggu bayar'][$status] ?? ucfirst($status);
    return '<span class="status ' . e($status) . '">' . e($nama) . '</span>';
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
    <nav aria-label="Menu admin">
        <?php foreach (['index' => 'Dashboard', 'produk' => 'Produk', 'pesanan' => 'Pesanan',
            'konsumen' => 'Konsumen', 'laporan' => 'Laporan'] as $file => $menu): ?>
        <a href="<?= $file ?>.php" <?= str_contains($judul, $menu) ? 'class="aktif" aria-current="page"' : '' ?>><?= ikon($file), $menu ?></a>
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
