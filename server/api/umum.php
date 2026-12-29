<?php
// Bagian yang dipakai semua API: header, jawaban JSON, dan alamat server
header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Headers: Authorization');
header('Content-Type: application/json');

// Browser bertanya dulu dengan OPTIONS sebelum mengirim token
if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    exit;
}

function kirim($status, $data)
{
    http_response_code($status);
    echo json_encode($data);
    exit;
}

// Kesalahan database dijawab dengan pesan umum, rinciannya hanya dicatat di log
set_exception_handler(function ($e) {
    error_log($e);
    kirim(500, ['message' => 'Terjadi kesalahan di server, coba lagi']);
});

function wajibPost()
{
    if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
        kirim(405, ['message' => 'Hanya menerima method POST']);
    }
}

// Mengambil isian form sebagai teks
function isian($nama)
{
    $nilai = $_POST[$nama] ?? '';
    return is_string($nilai) ? trim($nilai) : '';
}

// Alamat folder server, contoh http://localhost/warung_kevin
function alamatServer()
{
    $https = ($_SERVER['HTTPS'] ?? 'off') !== 'off'
        || ($_SERVER['HTTP_X_FORWARDED_PROTO'] ?? '') === 'https';
    $folder = rtrim(dirname($_SERVER['SCRIPT_NAME'], 2), '/\\');
    return ($https ? 'https' : 'http') . "://{$_SERVER['HTTP_HOST']}$folder";
}
