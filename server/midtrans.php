<?php
// Penghubung ke Midtrans Sandbox (mode uji coba). Server Key dibaca dari file .env
const MIDTRANS_SNAP = 'https://app.sandbox.midtrans.com/snap/v1/transactions';
const MIDTRANS_API = 'https://api.sandbox.midtrans.com/v2';

// Mengembalikan [status HTTP, isi jawaban], status 0 berarti tidak terhubung
function midtrans($alamat, $data = null)
{
    $env = is_file(__DIR__ . '/.env') ? parse_ini_file(__DIR__ . '/.env') : [];
    $curl = curl_init($alamat);
    curl_setopt_array($curl, [
        CURLOPT_RETURNTRANSFER => true,
        CURLOPT_TIMEOUT => 20,
        CURLOPT_USERPWD => ($env['MIDTRANS_SERVER_KEY'] ?? '') . ':',
        CURLOPT_HTTPHEADER => ['Accept: application/json', 'Content-Type: application/json'],
    ]);
    if ($data) {
        curl_setopt($curl, CURLOPT_POSTFIELDS, json_encode($data));
    }
    $jawaban = curl_exec($curl);
    $status = curl_getinfo($curl, CURLINFO_RESPONSE_CODE);
    curl_close($curl);
    return [$status, json_decode($jawaban ?: '', true) ?? []];
}

// Menanyakan status pembayaran ke Midtrans lalu menyimpannya ke tabel jual
function cekMidtrans($connection, $jual)
{
    if ($jual['metode'] !== 'midtrans' || $jual['status'] !== 'menunggu') {
        return $jual['status'];
    }
    [, $hasil] = midtrans(MIDTRANS_API . "/{$jual['order_id']}/status");
    $transaksi = $hasil['transaction_status'] ?? '';
    $nominalCocok = (int) ($hasil['gross_amount'] ?? 0) === (int) $jual['total'];

    // capture dipakai untuk kartu kredit dan baru sah jika lolos cek penipuan
    $lunas = $transaksi === 'settlement'
        || ($transaksi === 'capture' && ($hasil['fraud_status'] ?? '') === 'accept');
    if ($lunas && $nominalCocok) {
        $status = 'lunas';
    } elseif (in_array($transaksi, ['deny', 'cancel', 'expire', 'failure'], true)) {
        $status = 'gagal';
    } else {
        return 'menunggu';
    }
    $stmt = $connection->prepare("UPDATE jual SET status = ? WHERE order_id = ?");
    $stmt->bind_param("ss", $status, $jual['order_id']);
    $stmt->execute();
    return $status;
}
