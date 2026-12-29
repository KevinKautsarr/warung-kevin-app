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

// Membuat akun uji baru, mengembalikan [data akun, token]
function akunUji()
{
    $akun = ['nama' => "O'Neil", 'no_hp' => '081200000000', 'alamat' => 'Mranggen',
        'user_id' => 'uji_' . bin2hex(random_bytes(4)), 'password' => 'rahasia1'];
    return [$akun, panggil('POST', 'daftar.php', $akun)];
}

function ujiAkun()
{
    [$akun, [$s, $isi]] = akunUji();
    $u = $akun['user_id'];
    cek('daftar berhasil', $s === 200 && strlen($isi['token'] ?? '') === 64 && $isi['nama'] === "O'Neil");
    $token = $isi['token'] ?? '';
    cek('username kembar ditolak', panggil('POST', 'daftar.php', $akun)[0] === 409);
    foreach (['password' => '123', 'user_id' => 'a b', 'no_hp' => 'abc', 'nama' => '', 'alamat' => ''] as $kolom => $salah) {
        $data = [$kolom => $salah] + ['user_id' => $kolom === 'user_id' ? $salah : $u . 'x'] + $akun;
        cek("$kolom salah ditolak", panggil('POST', 'daftar.php', $data)[0] === 400);
    }
    [$s, $isi] = panggil('POST', 'masuk.php', ['user_id' => $u, 'password' => 'rahasia1']);
    cek('masuk berhasil', $s === 200 && $isi['nama'] === "O'Neil");
    $token2 = $isi['token'] ?? '';
    cek('admin tidak bisa masuk aplikasi', panggil('POST', 'masuk.php', ['user_id' => 'admin', 'password' => 'admin123'])[0] === 403);
    [$s, $isi] = panggil('GET', 'profil.php', [], $token);
    cek('profil terbaca', $s === 200 && $isi['no_hp'] === '081200000000' && !isset($isi['password']));
    [$s, $isi] = panggil('GET', 'kontak.php', [], $token);
    cek('kontak terbaca', $s === 200 && preg_match('/^(62\d+)?$/', $isi['nomor']) && isset($isi['rekening']));
    cek('ganti password butuh password lama', panggil('POST', 'profil.php',
        ['password_lama' => 'salah123', 'password_baru' => 'baru12345'], $token)[0] === 403);
    cek('username milik orang lain ditolak', panggil('POST', 'profil.php',
        ['user_id' => 'admin', 'password_lama' => 'rahasia1'], $token)[0] === 409);
    [$s, $isi] = panggil('POST', 'profil.php', ['user_id' => $u . '2', 'password_lama' => 'rahasia1',
        'password_baru' => 'baru12345', 'alamat' => 'Demak'], $token);
    cek('profil berhasil diubah', $s === 200);
    cek('alamat baru tersimpan', panggil('GET', 'profil.php', [], $token)[1]['alamat'] === 'Demak');
    cek('token perangkat lain mati setelah ganti password', panggil('GET', 'profil.php', [], $token2)[0] === 401);
    cek('masuk dengan akun baru', panggil('POST', 'masuk.php', ['user_id' => $u . '2', 'password' => 'baru12345'])[0] === 200);
    panggil('POST', 'keluar.php', [], $token);
    cek('token mati setelah keluar', panggil('GET', 'profil.php', [], $token)[0] === 401);
    for ($i = 0; $i < 5; $i++) {
        $s = panggil('POST', 'masuk.php', ['user_id' => $u . '2', 'password' => 'salah123'])[0];
    }
    cek('password salah ditolak', $s === 401);
    cek('percobaan keenam dikunci', panggil('POST', 'masuk.php', ['user_id' => $u . '2', 'password' => 'baru12345'])[0] === 429);
}

function ujiPesanan()
{
    global $connection;
    $a = akunUji()[1][1]['token'];
    $b = akunUji()[1][1]['token'];
    $kunci = fn() => bin2hex(random_bytes(16));
    $o = panggil('POST', 'ongkir.php', ['tujuan' => 65042, 'berat' => 1000])[1][0];
    $pesanan = ['items' => '{"B-0001":2}', 'id_tujuan' => 65042, 'tujuan' => 'PENDRIKAN KIDUL',
        'kurir' => "{$o['kurir']} {$o['layanan']}", 'metode' => 'transfer', 'kunci' => $kunci()];

    [$s1, $p1] = panggil('POST', 'pesan.php', $pesanan, $a);
    [$s2, $p2] = panggil('POST', 'pesan.php', $pesanan, $a);
    $id = $p1['order_id'] ?? '';
    cek('pesanan transfer dibuat', $s1 === 200 && $p1['total'] === 50000 + $o['biaya'] && $p1['status'] === 'menunggu');
    cek('kunci sama hanya membuat satu pesanan', $s2 === 200 && $id === $p2['order_id'] && $p1 === $p2);
    cek('kunci milik orang lain ditolak', panggil('POST', 'pesan.php', $pesanan, $b)[0] === 409);
    cek('pesanan tanpa kunci ditolak', panggil('POST', 'pesan.php', ['kunci' => ''] + $pesanan, $a)[0] === 400);

    $tunai = ['metode' => 'tunai', 'kunci' => $kunci()] + $pesanan;
    cek('uang tunai kurang ditolak', panggil('POST', 'pesan.php', ['dibayar' => 1000] + $tunai, $a)[0] === 400);
    [$s, $t] = panggil('POST', 'pesan.php', ['dibayar' => 100000] + $tunai, $a);
    cek('kembalian tunai dihitung server', $s === 200 && $t['kembali'] === 100000 - $t['total'] && $t['status'] === 'menunggu');

    [$s, $m] = panggil('POST', 'pesan.php', ['metode' => 'midtrans', 'kunci' => $kunci()] + $pesanan, $a);
    cek('link Midtrans dibuat', $s === 200 && str_starts_with($m['link'], 'https://app.sandbox.midtrans.com/'));

    [$s, $r] = panggil('GET', 'riwayat.php', [], $a);
    cek('riwayat berisi semua pesanan sendiri', $s === 200 && count($r) === 3);
    $isi = array_column($r, null, 'order_id')[$id] ?? [];
    cek('rincian riwayat lengkap', ($isi['items'] ?? null) === [['kode' => 'B-0001', 'nama' => 'Nila Bakar Kecap', 'harga' => 25000, 'jumlah' => 2]]
        && str_ends_with($isi['waktu'], '+07:00') && abs(strtotime($isi['waktu']) - time()) < 120);
    cek('riwayat akun lain kosong', panggil('GET', 'riwayat.php', [], $b) === [200, []]);
    cek('status pesanan sendiri terbaca', panggil('GET', "status.php?order_id=$id", [], $a) === [200, ['status' => 'menunggu']]);
    cek('status akun lain ditolak', panggil('GET', "status.php?order_id=$id", [], $b)[0] === 404);
    cek('bukti untuk pesanan orang lain ditolak', panggil('POST', 'bukti.php', ['order_id' => $id], $b)[0] === 404);
    cek('bukti tanpa file ditolak', panggil('POST', 'bukti.php', ['order_id' => $id], $a)[0] === 400);
    $nama = $connection->query("SELECT pembeli FROM jual WHERE order_id = '$id'")->fetch_row()[0];
    cek('nama pembeli diambil dari akun', $nama === "O'Neil");
}

// Menghapus semua akun berawalan uji_ beserta datanya
function hapusDataUji($c)
{
    $uji = "(SELECT k.id FROM konsumen k JOIN user u ON u.id = k.id_user WHERE u.user_id LIKE 'uji\\_%')";
    $c->query("DELETE d FROM detailjual d JOIN jual j USING (order_id) WHERE j.id_konsumen IN $uji");
    $c->query("DELETE FROM jual WHERE id_konsumen IN $uji");
    $c->query("DELETE k FROM konsumen k JOIN user u ON u.id = k.id_user WHERE u.user_id LIKE 'uji\\_%'");
    $c->query("DELETE FROM user WHERE user_id LIKE 'uji\\_%'");
    $c->query("DELETE FROM gagal_masuk WHERE user_id LIKE 'uji\\_%'");
}

[$s, $isi] = panggil('GET', 'produk.php');
cek('produk terbaca', $s === 200 && count($isi ?? []) >= 8 && isset($isi[0]['kd_brg']));
cek('.env tidak bisa dibuka', panggil('GET', '../.env')[0] === 403);
cek('folder bukti tidak bisa dibuka', panggil('GET', '../bukti/')[0] === 403);

cek('profil tanpa token ditolak', panggil('GET', 'profil.php')[0] === 401);
cek('pesan tanpa token ditolak', panggil('POST', 'pesan.php')[0] === 401);
cek('kontak tanpa token ditolak', panggil('GET', 'kontak.php')[0] === 401);
cek('riwayat tanpa token ditolak', panggil('GET', 'riwayat.php')[0] === 401);
cek('token palsu ditolak', panggil('GET', 'profil.php', [], str_repeat('a', 64))[0] === 401);

if ($lokal) {
    require __DIR__ . '/../server/koneksi.php';
    try {
        ujiAkun();
        ujiPesanan();
    } finally {
        hapusDataUji($connection);
    }
}

echo $gagal ? "$gagal tes GAGAL" . PHP_EOL : 'Semua tes LULUS' . PHP_EOL;
exit($gagal ? 1 : 0);
