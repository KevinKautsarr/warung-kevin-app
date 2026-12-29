<?php
// Fungsi akun yang dipakai API dan login admin

const LAMA_TOKEN_HARI = 30;

function cariUser($c, $kolom, $nilai)
{
    // $kolom hanya diisi dari kode, bukan dari pengguna
    $stmt = $c->prepare("SELECT * FROM user WHERE $kolom = ?");
    $stmt->bind_param('s', $nilai);
    $stmt->execute();
    return $stmt->get_result()->fetch_assoc();
}

function cocokPassword($c, $user, $password)
{
    $tersimpan = $user['password'] ?? '';
    // Password dari praktikum 11 masih MD5, diganti ke hash yang lebih aman saat login berhasil
    if (strlen($tersimpan) === 32) {
        if (!hash_equals($tersimpan, md5($password))) {
            return false;
        }
        gantiPassword($c, $user['id'], $password);
        return true;
    }
    return $tersimpan !== '' && password_verify($password, $tersimpan);
}

// Di hosting baru admin belum punya password. Password pertamanya diambil dari ADMIN_PASSWORD
// di .env, lalu disimpan ke database dan ADMIN_PASSWORD tidak berlaku lagi
function passwordAwalCocok($user, $password, $awal)
{
    return $user['password'] === null && (int) $user['hak_akses'] === 1
        && strlen($awal) >= 8 && hash_equals($awal, $password);
}

// Menyimpan pembeli baru di tabel user dan konsumen, mengembalikan id user.
// Dipanggil di dalam transaksi agar tidak tersimpan separuh
function buatAkun($c, $d)
{
    // Akun Google tidak punya password
    $hash = isset($d['password']) ? password_hash($d['password'], PASSWORD_DEFAULT) : null;
    $stmt = $c->prepare('INSERT INTO user (user_id, name, password, hak_akses) VALUES (?, ?, ?, 2)');
    $stmt->bind_param('sss', $d['user_id'], $d['nama'], $hash);
    $stmt->execute();
    $idUser = $c->insert_id;
    $stmt = $c->prepare('INSERT INTO konsumen (id_user, nama, no_hp, alamat) VALUES (?, ?, ?, ?)');
    $stmt->bind_param('isss', $idUser, $d['nama'], $d['no_hp'], $d['alamat']);
    $stmt->execute();
    return $idUser;
}

function gantiPassword($c, $idUser, $password)
{
    $hash = password_hash($password, PASSWORD_DEFAULT);
    $stmt = $c->prepare('UPDATE user SET password = ? WHERE id = ?');
    $stmt->bind_param('si', $hash, $idUser);
    $stmt->execute();
}

// Lima kali salah password dalam 10 menit membuat username dikunci sementara
function terkunci($c, $userId)
{
    $stmt = $c->prepare('SELECT COUNT(*) FROM gagal_masuk
                         WHERE user_id = ? AND waktu > NOW() - INTERVAL 10 MINUTE');
    $stmt->bind_param('s', $userId);
    $stmt->execute();
    return $stmt->get_result()->fetch_row()[0] >= 5;
}

function catatGagal($c, $userId)
{
    $userId = mb_substr($userId, 0, 30);
    $stmt = $c->prepare('INSERT INTO gagal_masuk (user_id) VALUES (?)');
    $stmt->bind_param('s', $userId);
    $stmt->execute();
}

function buatToken($c, $idUser)
{
    $token = bin2hex(random_bytes(32));
    $hash = hash('sha256', $token);
    $hari = LAMA_TOKEN_HARI;
    $c->query('DELETE FROM token_login WHERE kedaluwarsa < NOW()');
    $stmt = $c->prepare('INSERT INTO token_login VALUES (?, ?, NOW() + INTERVAL ? DAY)');
    $stmt->bind_param('sii', $hash, $idUser, $hari);
    $stmt->execute();
    return $token;
}

// Hash dari token yang dikirim aplikasi lewat header Authorization
function hashToken()
{
    $header = $_SERVER['HTTP_AUTHORIZATION'] ?? $_SERVER['REDIRECT_HTTP_AUTHORIZATION'] ?? '';
    return preg_match('/^Bearer ([0-9a-f]{64})$/', $header, $m) ? hash('sha256', $m[1]) : '';
}

// Mengembalikan data pembeli yang sedang login, atau menjawab 401
function wajibToken($c)
{
    $hash = hashToken();
    $stmt = $c->prepare(
        'SELECT u.id AS id_user, k.id AS id_konsumen, u.user_id, u.password, k.nama, k.no_hp, k.alamat
         FROM token_login t
         JOIN user u ON u.id = t.id_user
         JOIN konsumen k ON k.id_user = u.id
         WHERE t.token_hash = ? AND t.kedaluwarsa > NOW()');
    $stmt->bind_param('s', $hash);
    $stmt->execute();
    $akun = $stmt->get_result()->fetch_assoc();
    if (!$akun) {
        kirim(401, ['message' => 'Sesi berakhir, silakan masuk lagi']);
    }
    return $akun;
}

// Memeriksa isian akun, mengembalikan pesan kesalahan atau teks kosong jika benar
function periksaAkun($d)
{
    return match (true) {
        isset($d['nama']) && ($d['nama'] === '' || mb_strlen($d['nama']) > 50)
            => 'Nama wajib diisi, maksimal 50 karakter',
        isset($d['no_hp']) && !preg_match('/^\+?\d{10,14}$/', $d['no_hp'])
            => 'Nomor HP harus 10 sampai 14 angka',
        isset($d['alamat']) && (mb_strlen($d['alamat']) < 5 || mb_strlen($d['alamat']) > 200)
            => 'Alamat wajib diisi, 5 sampai 200 karakter',
        isset($d['user_id']) && !preg_match('/^\w{4,30}$/', $d['user_id'])
            => 'Username 4 sampai 30 huruf, angka, atau garis bawah',
        isset($d['password']) && (strlen($d['password']) < 8 || strlen($d['password']) > 72)
            => 'Password 8 sampai 72 karakter',
        default => '',
    };
}

// Nomor HP dan alamat wajib ada sebelum memesan. Akun Google baru belum memilikinya
function dataLengkap($konsumen)
{
    return $konsumen['no_hp'] !== '' && $konsumen['alamat'] !== '';
}
