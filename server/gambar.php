<?php
// Memeriksa gambar yang diupload, mengembalikan ekstensi file jika benar
function cekGambar($file)
{
    $jenis = ['image/jpeg' => 'jpg', 'image/png' => 'png', 'image/webp' => 'webp'];
    if ($file['error'] !== UPLOAD_ERR_OK || $file['size'] > 2 * 1024 * 1024) {
        return null;
    }
    $info = @getimagesize($file['tmp_name']);
    return $info ? ($jenis[$info['mime']] ?? null) : null;
}
