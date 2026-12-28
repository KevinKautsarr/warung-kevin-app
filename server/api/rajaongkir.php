<?php
// Penghubung ke API RajaOngkir (Komerce). API key disimpan di server, bukan di aplikasi
header("Access-Control-Allow-Origin: *");
header("Content-Type: application/json");

function kirim($status, $data)
{
    http_response_code($status);
    echo json_encode($data);
    exit;
}

// Memanggil RajaOngkir, memakai POST jika ada $data
function rajaOngkir($alamat, $data = null)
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
        kirim(502, ['message' => 'Tidak dapat terhubung ke RajaOngkir']);
    }
    $hasil = json_decode($jawaban, true);
    // RajaOngkir menjawab 404 jika lokasi atau layanan tidak ditemukan
    if ($status === 404) {
        return [];
    }
    if ($status !== 200) {
        kirim(502, ['message' => 'RajaOngkir: ' . ($hasil['meta']['message'] ?? "HTTP $status")]);
    }
    return $hasil['data'] ?? [];
}
