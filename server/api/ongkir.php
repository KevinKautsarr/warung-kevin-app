<?php
require 'rajaongkir.php';

$opsi = ['options' => ['min_range' => 1]];
$tujuan = filter_var($_POST['tujuan'] ?? '', FILTER_VALIDATE_INT, $opsi);
$berat = filter_var($_POST['berat'] ?? '', FILTER_VALIDATE_INT, $opsi);
if (!$tujuan || !$berat) {
    kirim(400, ['message' => 'Tujuan atau berat tidak valid']);
}

kirim(200, hitungOngkir($tujuan, $berat));
