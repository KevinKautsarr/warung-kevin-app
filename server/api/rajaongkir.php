<?php
require_once 'umum.php';
require_once __DIR__ . '/../simpanan.php';

// ID lokasi asal pengiriman: Bandungrejo, Mranggen, Demak
const ASAL = 66566;
const KURIR = 'jne:sicepat:jnt';

// Penghubung ke API RajaOngkir (Komerce). API key disimpan di server, bukan di aplikasi

// Menjawab dari simpanan jika permintaan yang sama belum lewat $umur detik,
// karena paket gratis RajaOngkir dibatasi per hari
function rajaOngkir($alamat, $data = null, $umur = 86400)
{
    try {
        return simpanan(__DIR__ . '/../simpanan', $alamat . json_encode($data), $umur,
            fn() => tanyaRajaOngkir($alamat, $data));
    } catch (RuntimeException $e) {
        kirim(502, ['message' => $e->getMessage()]);
    }
}

// Memanggil RajaOngkir, memakai POST jika ada $data
function tanyaRajaOngkir($alamat, $data)
{
    $file = __DIR__ . '/rajaongkir_key.php';
    $key = is_file($file) ? require $file : '';
    if (!$key || $key === 'ISI_API_KEY') {
        kirim(500, ['message' => 'API key RajaOngkir belum diisi']);
    }

    $curl = curl_init("https://rajaongkir.komerce.id/api/v1/$alamat");
    curl_setopt_array($curl, [
        CURLOPT_RETURNTRANSFER => true,
        CURLOPT_TIMEOUT => 15,
        CURLOPT_HTTPHEADER => ["key: $key"],
    ]);
    if ($data) {
        curl_setopt($curl, CURLOPT_POSTFIELDS, http_build_query($data));
    }
    $jawaban = curl_exec($curl);
    $status = curl_getinfo($curl, CURLINFO_RESPONSE_CODE);
    curl_close($curl);

    if ($jawaban === false) {
        throw new RuntimeException('Tidak dapat terhubung ke RajaOngkir');
    }
    $hasil = json_decode($jawaban, true);
    // RajaOngkir menjawab 404 jika lokasi atau layanan tidak ditemukan
    if ($status === 404) {
        return [];
    }
    if ($status !== 200) {
        throw new RuntimeException('RajaOngkir: ' . ($hasil['meta']['message'] ?? "HTTP $status"));
    }
    return $hasil['data'] ?? [];
}

// Menghitung ongkir, hasilnya diurutkan dari yang termurah
function hitungOngkir($tujuan, $berat)
{
    $data = rajaOngkir('calculate/domestic-cost', [
        'origin' => ASAL,
        'destination' => $tujuan,
        'weight' => $berat,
        'courier' => KURIR,
        'price' => 'lowest',
    ]);
    // Layanan kargo truk (JTR dan GOKIL) tidak cocok untuk paket kecil, jadi tidak ditampilkan
    $layanan = array_values(array_filter($data,
        fn($d) => $d['cost'] > 0 && !preg_match('/^(JTR|GOKIL)/', $d['service'])));
    usort($layanan, fn($a, $b) => $a['cost'] <=> $b['cost']);
    return array_map(fn($d) => [
        'kurir' => strtoupper($d['code']),
        'layanan' => $d['service'],
        'biaya' => $d['cost'],
        'estimasi' => str_ireplace('day', 'hari', $d['etd'] ?? ''),
    ], $layanan);
}
