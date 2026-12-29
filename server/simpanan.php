<?php
// Mengambil jawaban yang tersimpan, atau memanggil $ambil jika belum ada atau sudah lama.
// Jika $ambil gagal, simpanan lama tetap dipakai
function simpanan($folder, $kunci, $umur, $ambil)
{
    $file = $folder . '/' . sha1($kunci) . '.json';
    $lama = is_file($file) ? json_decode(file_get_contents($file), true) : null;
    if ($lama && filemtime($file) > time() - $umur) {
        return $lama;
    }
    try {
        $baru = $ambil();
    } catch (RuntimeException $e) {
        if ($lama) {
            return $lama;
        }
        throw $e;
    }
    // Jumlah file dibatasi agar hosting tidak penuh
    if ($baru && (is_dir($folder) || @mkdir($folder, 0755, true)) && count(glob("$folder/*.json")) < 2000) {
        @file_put_contents($file, json_encode($baru), LOCK_EX);
    }
    return $baru;
}
