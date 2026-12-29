<?php
require_once __DIR__ . '/env.php';
require_once __DIR__ . '/akun.php';

// Login Google: token dari aplikasi diperiksa langsung ke server Google
const GOOGLE_TOKENINFO = 'https://oauth2.googleapis.com/tokeninfo';

// Mengembalikan [status HTTP, data akun Google], status 0 berarti tidak terhubung
function tanyaGoogle($idToken)
{
    $curl = curl_init(GOOGLE_TOKENINFO);
    curl_setopt_array($curl, [
        CURLOPT_RETURNTRANSFER => true,
        CURLOPT_TIMEOUT => 15,
        CURLOPT_POSTFIELDS => http_build_query(['id_token' => $idToken]),
    ]);
    $jawaban = curl_exec($curl);
    $status = curl_getinfo($curl, CURLINFO_RESPONSE_CODE);
    curl_close($curl);
    return [$status, json_decode($jawaban ?: '', true) ?? []];
}

// Token harus dibuat Google untuk aplikasi ini, belum kedaluwarsa, dan emailnya terverifikasi
function googleSah($data, $clientId)
{
    return $clientId !== ''
        && ($data['aud'] ?? '') === $clientId
        && in_array($data['iss'] ?? '', ['accounts.google.com', 'https://accounts.google.com'], true)
        && (int) ($data['exp'] ?? 0) > time()
        && in_array($data['email_verified'] ?? '', ['true', true], true)
        && ($data['sub'] ?? '') !== '';
}

// Mencari akun lewat nomor akun Google (sub), atau membuatnya saat pertama kali masuk.
// Akun lama dengan email yang sama tidak digabung otomatis agar tidak bisa diambil alih
function akunGoogle($c, $data)
{
    if ($user = cariUser($c, 'google_sub', $data['sub'])) {
        return (int) $user['id'];
    }
    $c->begin_transaction();
    try {
        $id = buatAkun($c, [
            'user_id' => 'google_' . bin2hex(random_bytes(5)),
            'nama' => mb_substr(trim($data['name'] ?? '') ?: 'Pengguna Google', 0, 50),
            'no_hp' => '',
            'alamat' => '',
        ]);
        $c->prepare('UPDATE user SET google_sub = ? WHERE id = ?')->execute([$data['sub'], $id]);
        $c->prepare('UPDATE konsumen SET email = ? WHERE id_user = ?')
            ->execute([mb_substr($data['email'] ?? '', 0, 100), $id]);
        $c->commit();
        return (int) $id;
    } catch (mysqli_sql_exception $e) {
        $c->rollback();
        // Kode 1062: tombol tertekan dua kali dan akunnya sudah dibuat permintaan pertama
        if ($e->getCode() === 1062 && ($user = cariUser($c, 'google_sub', $data['sub']))) {
            return (int) $user['id'];
        }
        throw $e;
    }
}
