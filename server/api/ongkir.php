<?php
require 'rajaongkir.php';

// ID lokasi asal pengiriman: Bandungrejo, Mranggen, Demak
const ASAL = 66566;
const KURIR = 'jne:sicepat:jnt';

$opsi = ['options' => ['min_range' => 1]];
$tujuan = filter_var($_POST['tujuan'] ?? '', FILTER_VALIDATE_INT, $opsi);
$berat = filter_var($_POST['berat'] ?? '', FILTER_VALIDATE_INT, $opsi);
if (!$tujuan || !$berat) {
    kirim(400, ['message' => 'Tujuan atau berat tidak valid']);
}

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
// Diurutkan dari yang termurah
usort($layanan, fn($a, $b) => $a['cost'] <=> $b['cost']);
kirim(200, array_map(fn($d) => [
    'kurir' => strtoupper($d['code']),
    'layanan' => $d['service'],
    'biaya' => $d['cost'],
    'estimasi' => str_ireplace('day', 'hari', $d['etd'] ?? ''),
], $layanan));
