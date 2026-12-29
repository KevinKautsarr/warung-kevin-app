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

function ujiGoogle()
{
    global $connection;
    require __DIR__ . '/../server/google.php';
    $jumlah = fn() => $connection->query('SELECT COUNT(*) FROM user')->fetch_row()[0];
    $awal = $jumlah();
    $palsu = implode('.', array_map(fn($x) => rtrim(strtr(base64_encode($x), '+/', '-_'), '='),
        ['{"alg":"RS256","kid":"x"}', '{"sub":"1"}', 'tandatangan']));
    foreach (['' => 'kosong', 'abc' => 'asal', $palsu => 'palsu'] as $token => $nama) {
        cek("token Google $nama ditolak", panggil('POST', 'google.php', ['id_token' => $token])[0] === 401);
    }
    cek('token salah tidak membuat akun', $jumlah() === $awal);

    // Komentar # yang memuat tanda kutip tidak boleh merusak pembacaan .env
    $isi = bacaEnv("# Contoh \"0812\" | (baru)\nKONTAK_HP=\"0812\"\r\n\nREKENING=\"Bank A 1#2|a.n. B\"\n");
    cek('.env dengan komentar bertanda kutip terbaca', $isi === ['KONTAK_HP' => '0812', 'REKENING' => 'Bank A 1#2|a.n. B']);
    cek('.env.example bisa dibaca', isset(bacaEnv(file_get_contents(__DIR__ . '/../server/.env.example'))['ADMIN_PASSWORD']));

    // Password awal admin dari .env hanya berlaku selama admin belum punya password
    $admin = ['password' => null, 'hak_akses' => 1];
    cek('password awal admin diterima', passwordAwalCocok($admin, 'awal12345', 'awal12345'));
    cek('password awal salah ditolak', !passwordAwalCocok($admin, 'lain12345', 'awal12345'));
    cek('password awal kosong ditolak', !passwordAwalCocok($admin, '', ''));
    cek('password awal pendek ditolak', !passwordAwalCocok($admin, 'admin', 'admin'));
    cek('password awal tidak berlaku untuk pembeli', !passwordAwalCocok(['hak_akses' => 2] + $admin, 'awal12345', 'awal12345'));
    cek('password awal tidak berlaku lagi setelah diganti', !passwordAwalCocok(['password' => 'x'] + $admin, 'awal12345', 'awal12345'));

    $sub = 'uji-' . bin2hex(random_bytes(6));
    $data = ['aud' => 'id-kita', 'iss' => 'https://accounts.google.com', 'exp' => (string) (time() + 600),
        'email_verified' => 'true', 'sub' => $sub, 'name' => 'Uji Google', 'email' => 'kevin@example.com'];
    cek('data Google yang benar diterima', googleSah($data, 'id-kita'));
    foreach (['aud' => 'aplikasi-lain', 'iss' => 'https://penipu.example', 'exp' => (string) (time() - 1),
        'email_verified' => 'false', 'sub' => ''] as $kolom => $salah) {
        cek("Google dengan $kolom salah ditolak", !googleSah([$kolom => $salah] + $data, 'id-kita'));
    }
    cek('Client ID kosong menolak semua', !googleSah(['aud' => ''] + $data, ''));

    $id = akunGoogle($connection, $data);
    $userId = 'uji_' . bin2hex(random_bytes(4));
    $connection->query("UPDATE user SET user_id = '$userId' WHERE id = $id");
    cek('masuk ulang memakai akun yang sama', akunGoogle($connection, $data) === $id);
    require_once __DIR__ . '/../server/akun.php';
    $token = buatToken($connection, $id);
    $profil = panggil('GET', 'profil.php', [], $token)[1];
    cek('akun Google belum punya password dan alamat', $profil['nama'] === 'Uji Google'
        && $profil['punya_password'] === false && $profil['alamat'] === '');
    cek('akun Google tidak bisa masuk dengan password kosong',
        panggil('POST', 'masuk.php', ['user_id' => $userId, 'password' => ''])[0] === 401);
    cek('akun Google tanpa nomor HP dan alamat belum lengkap', !dataLengkap($profil));
    [$s, $isi] = panggil('POST', 'pesan.php', ['items' => '{"B-0001":1}', 'id_tujuan' => 65042,
        'tujuan' => 'PENDRIKAN KIDUL', 'kurir' => 'JNE REG', 'metode' => 'transfer',
        'kunci' => bin2hex(random_bytes(16))], $token);
    cek('pesanan tanpa nomor HP dan alamat ditolak', $s === 400
        && $isi['message'] === 'Lengkapi nomor HP dan alamat dulu di Update User & Password');
    cek('akun Google bisa membuat password', panggil('POST', 'profil.php',
        ['no_hp' => '081200000000', 'alamat' => 'Mranggen', 'password_baru' => 'baru12345'], $token)[0] === 200);
    cek('masuk Google lagi setelah diisi tidak diminta melengkapi',
        akunGoogle($connection, $data) === $id && dataLengkap(panggil('GET', 'profil.php', [], $token)[1]));
    cek('akun biasa tercatat punya password', panggil('GET', 'profil.php', [], $token)[1]['punya_password'] === true);
}

// Membuka halaman web admin, mengembalikan [status HTTP, isi halaman]
function admin($path, $data = null)
{
    global $alamat;
    static $curl = null;
    $curl ??= curl_init();
    curl_setopt_array($curl, [
        CURLOPT_URL => $alamat . '../admin/' . $path,
        CURLOPT_RETURNTRANSFER => true,
        CURLOPT_FOLLOWLOCATION => true,
        CURLOPT_COOKIEFILE => '',
        CURLOPT_TIMEOUT => 60,
    ]);
    if ($data === null) {
        curl_setopt($curl, CURLOPT_HTTPGET, true);
    } else {
        curl_setopt($curl, CURLOPT_POSTFIELDS, http_build_query($data));
    }
    $isi = curl_exec($curl);
    return [curl_getinfo($curl, CURLINFO_RESPONSE_CODE), $isi];
}

function ujiAdmin()
{
    global $connection;
    foreach (['konsumen.php', 'form_konsumen.php', 'laporan.php', 'export.php?jenis=excel'] as $halaman) {
        cek("$halaman butuh login admin", str_contains(admin($halaman)[1], '<title>Login'));
    }
    preg_match('/name="token" value="(\w+)"/', admin('login.php')[1], $m);
    $token = $m[1];
    cek('admin berhasil login', str_contains(
        admin('login.php', ['token' => $token, 'user_id' => 'admin', 'password' => 'admin123'])[1], '<h1>Dashboard'));

    $u = 'uji_' . bin2hex(random_bytes(4));
    $baru = ['nama' => '<b>uji</b> 🐟', 'no_hp' => '081200000000', 'alamat' => "Jl. O'Neil 1",
        'user_id' => $u, 'password' => 'rahasia1'];
    cek('form tanpa token ditolak', admin('form_konsumen.php', $baru)[0] === 403);
    $baru['token'] = $token;
    cek('isian konsumen salah ditolak', str_contains(admin('form_konsumen.php', ['no_hp' => 'abc'] + $baru)[1], 'Nomor HP harus'));
    admin('form_konsumen.php', $baru);
    $isi = admin("konsumen.php?cari=$u")[1];
    cek('konsumen baru tampil sebagai teks', str_contains($isi, '&lt;b&gt;uji&lt;/b&gt; 🐟') && !str_contains($isi, '<b>uji'));
    cek('username kembar ditolak di admin', str_contains(admin('form_konsumen.php', $baru)[1], 'Username sudah dipakai'));
    cek('pencarian % tidak menampilkan semua', str_contains(admin('konsumen.php?cari=%25')[1], 'tidak ditemukan'));

    [$s, $masuk] = panggil('POST', 'masuk.php', ['user_id' => $u, 'password' => 'rahasia1']);
    cek('konsumen dari admin bisa masuk aplikasi', $s === 200);
    $id = $connection->query("SELECT k.id FROM konsumen k JOIN user u ON u.id = k.id_user WHERE u.user_id = '$u'")->fetch_row()[0];
    admin("form_konsumen.php?id=$id", ['nama' => 'Uji Ubah', 'password' => 'baru12345'] + $baru);
    cek('ganti password oleh admin mengakhiri sesi lama', panggil('GET', 'profil.php', [], $masuk['token'])[0] === 401);
    [$s, $masuk] = panggil('POST', 'masuk.php', ['user_id' => $u, 'password' => 'baru12345']);
    cek('data konsumen berhasil diubah', $s === 200 && $masuk['nama'] === 'Uji Ubah');

    ujiLaporan($id);
    $isi = admin('konsumen.php', ['token' => $token, 'hapus' => $id])[1];
    cek('konsumen dengan pesanan tidak bisa dihapus',
        str_contains($isi, 'Konsumen ini punya riwayat pesanan sehingga tidak bisa dihapus'));
    $connection->query("DELETE d FROM detailjual d JOIN jual j USING (order_id) WHERE j.id_konsumen = $id");
    $connection->query("DELETE FROM jual WHERE id_konsumen = $id");
    admin('konsumen.php', ['token' => $token, 'hapus' => $id]);
    cek('konsumen tanpa pesanan bisa dihapus', panggil('POST', 'masuk.php', ['user_id' => $u, 'password' => 'baru12345'])[0] === 401);
}

function ujiLaporan($idKonsumen)
{
    global $connection;
    require __DIR__ . '/../server/laporan.php';
    // Tahun 2020 dipakai agar tidak tercampur pesanan asli
    foreach ([['2020-01-01 00:30:00', 'lunas'], ['2020-01-01 23:59:30', 'lunas'],
        ['2020-01-01 12:00:00', 'menunggu'], ['2020-01-02 00:00:00', 'lunas']] as $i => [$waktu, $status]) {
        $order = 'UJI-' . bin2hex(random_bytes(6));
        $connection->query("INSERT INTO jual (order_id, waktu, pembeli, tujuan, kurir, ongkir, total, metode, status, id_konsumen)
            VALUES ('$order', '$waktu', '=1+1', 'Uji', 'Uji', 9000, 59000, 'transfer', '$status', $idKonsumen)");
        $connection->query("INSERT INTO detailjual (order_id, kd_brg, nm_brg, harga, jumlah)
            VALUES ('$order', 'B-0001', '=2+2', 25000, 2)");
    }
    $l = ambilLaporan($connection, '2020-01-01', '2020-01-01');
    cek('tanggal akhir ikut dihitung', $l['ringkasan']['jumlah_pesanan'] === 2);
    cek('ongkir tidak masuk penjualan', $l['ringkasan']['penjualan'] === 100000 && $l['ringkasan']['ongkir'] === 18000);
    cek('total per produk benar', $l['per_produk'] === [['nm_brg' => '=2+2', 'jumlah' => 4, 'subtotal' => 100000]]);
    cek('daftar pesanan sesuai ringkasan', count($l['pesanan']) === 2
        && array_sum(array_column($l['pesanan'], 'total')) === 118000);
    cek('global mencakup semua', ambilLaporan($connection, null, null)['ringkasan']['jumlah_pesanan'] >= 3);
    cek('periode kosong bernilai nol', ambilLaporan($connection, '2019-01-01', '2019-01-31')['ringkasan']
        === ['jumlah_pesanan' => 0, 'penjualan' => 0, 'ongkir' => 0]);

    $periode = 'dari=2020-01-01&sampai=2020-01-01';
    cek('halaman periodik menampilkan total', str_contains(admin("laporan.php?tab=periodik&$periode")[1], 'Rp. 100.000'));
    foreach (['dari=2020-02-01&sampai=2020-01-01', 'dari=2020-02-31&sampai=2020-03-01', 'dari[]=1&sampai=x'] as $salah) {
        cek("$salah ditolak", str_contains(admin("laporan.php?tab=periodik&$salah")[1], 'pesan gagal')
            && admin("export.php?jenis=excel&$salah")[0] === 400);
    }
    [$s, $excel] = admin("export.php?jenis=excel&$periode");
    cek('Excel terunduh', $s === 200 && str_starts_with($excel, 'PK'));
    [$s, $pdf] = admin("export.php?jenis=pdf&$periode");
    cek('PDF terunduh', $s === 200 && str_starts_with($pdf, '%PDF'));
    // Disimpan untuk diperiksa isinya
    if ($folder = getenv('SIMPAN_EXPORT')) {
        file_put_contents("$folder/laporan.xlsx", $excel);
        file_put_contents("$folder/laporan.pdf", $pdf);
    }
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

// Jawaban RajaOngkir disimpan agar kuota hariannya tidak cepat habis
function ujiSimpanan()
{
    require_once __DIR__ . '/../server/simpanan.php';
    $folder = sys_get_temp_dir() . '/uji_simpanan_' . bin2hex(random_bytes(4));
    $panggilan = 0;
    $ambil = function () use (&$panggilan) {
        return ['ke' => ++$panggilan];
    };
    $rusak = function () {
        throw new RuntimeException('kuota habis');
    };
    $gagal = function ($kunci) use ($folder, $rusak) {
        try {
            simpanan($folder, $kunci, 3600, $rusak);
            return false;
        } catch (RuntimeException $e) {
            return $e->getMessage() === 'kuota habis';
        }
    };
    cek('permintaan pertama diambil', simpanan($folder, 'a', 3600, $ambil) === ['ke' => 1]);
    cek('permintaan sama memakai simpanan', simpanan($folder, 'a', 3600, $ambil) === ['ke' => 1] && $panggilan === 1);
    cek('permintaan lain tetap diambil', simpanan($folder, 'b', 3600, $ambil) === ['ke' => 2]);
    touch(glob("$folder/*.json")[0], time() - 7200);
    touch(glob("$folder/*.json")[1], time() - 7200);
    clearstatcache();
    cek('simpanan lama dipakai saat RajaOngkir gagal', simpanan($folder, 'a', 3600, $rusak) === ['ke' => 1]);
    cek('simpanan lama diperbarui', simpanan($folder, 'a', 3600, $ambil) === ['ke' => 3]);
    cek('tanpa simpanan kesalahannya diteruskan', $gagal('c'));
    cek('jawaban kosong tidak disimpan', simpanan($folder, 'd', 3600, fn() => []) === [] && $gagal('d'));
    array_map('unlink', glob("$folder/*"));
    rmdir($folder);
}

[$s, $isi] = panggil('GET', 'produk.php');
cek('produk terbaca', $s === 200 && count($isi ?? []) >= 8 && isset($isi[0]['kd_brg']));
cek('.env tidak bisa dibuka', panggil('GET', '../.env')[0] === 403);
cek('folder bukti tidak bisa dibuka', panggil('GET', '../bukti/')[0] === 403);

cek('folder simpanan tidak bisa dibuka', panggil('GET', '../simpanan/')[0] === 403);

cek('profil tanpa token ditolak', panggil('GET', 'profil.php')[0] === 401);
cek('pesan tanpa token ditolak', panggil('POST', 'pesan.php')[0] === 401);
cek('kontak tanpa token ditolak', panggil('GET', 'kontak.php')[0] === 401);
cek('riwayat tanpa token ditolak', panggil('GET', 'riwayat.php')[0] === 401);
cek('token palsu ditolak', panggil('GET', 'profil.php', [], str_repeat('a', 64))[0] === 401);

if ($lokal) {
    require __DIR__ . '/../server/koneksi.php';
    try {
        ujiSimpanan();
        ujiAkun();
        ujiPesanan();
        ujiAdmin();
        ujiGoogle();
    } finally {
        hapusDataUji($connection);
    }
}

echo $gagal ? "$gagal tes GAGAL" . PHP_EOL : 'Semua tes LULUS' . PHP_EOL;
exit($gagal ? 1 : 0);
