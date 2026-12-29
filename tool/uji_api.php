<?php
// Tes otomatis REST API. Jalankan: php tool/uji_api.php [alamat API]
// Jika alamatnya bukan localhost, hanya tes yang tidak menulis data yang dijalankan
$alamat = rtrim($argv[1] ?? 'http://localhost/warung_kevin/api', '/') . '/';
$lokal = in_array(parse_url($alamat, PHP_URL_HOST), ['localhost', '127.0.0.1'], true);
$gagal = 0;

// Mengembalikan [status HTTP, isi JSON]
function panggil($metode, $path, $data = [], $token = '')
{
    global $alamat;
    $curl = curl_init($alamat . $path);
    curl_setopt_array($curl, [
        CURLOPT_RETURNTRANSFER => true,
        CURLOPT_TIMEOUT => 60,
        CURLOPT_PATH_AS_IS => true,
        CURLOPT_CUSTOMREQUEST => $metode,
        CURLOPT_HTTPHEADER => $token ? ["Authorization: Bearer $token"] : [],
    ]);
    if ($metode === 'POST') {
        curl_setopt($curl, CURLOPT_POSTFIELDS, http_build_query($data));
    }
    $isi = curl_exec($curl);
    return [curl_getinfo($curl, CURLINFO_RESPONSE_CODE), json_decode($isi ?: '', true)];
}

function cek($nama, $benar)
{
    global $gagal;
    $gagal += $benar ? 0 : 1;
    echo ($benar ? 'LULUS ' : 'GAGAL ') . $nama . PHP_EOL;
}

[$s, $isi] = panggil('GET', 'produk.php');
cek('produk terbaca', $s === 200 && count($isi ?? []) >= 8 && isset($isi[0]['kd_brg']));
cek('.env tidak bisa dibuka', panggil('GET', '../.env')[0] === 403);
cek('folder bukti tidak bisa dibuka', panggil('GET', '../bukti/')[0] === 403);

echo $gagal ? "$gagal tes GAGAL" . PHP_EOL : 'Semua tes LULUS' . PHP_EOL;
exit($gagal ? 1 : 0);
