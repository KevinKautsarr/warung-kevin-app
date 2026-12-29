# Memasang server Warung Kevin di hosting

Syarat hosting: PHP 8.1 ke atas dengan mysqli, curl, mbstring, gd, dan zip, MySQL atau MariaDB, serta HTTPS.

1. Buat database, lalu impor `lengkap.sql` lewat phpMyAdmin.
2. Unggah semua isi folder ini ke folder web, termasuk file `.htaccess`.
3. Salin `.env.example` menjadi `.env`, lalu isi data database dan semua kuncinya.
4. Salin `api/rajaongkir_key.contoh.php` menjadi `api/rajaongkir_key.php`, lalu isi API key RajaOngkir.
5. Pastikan folder `gambar` dan `bukti` bisa ditulisi PHP.
6. Buka `/admin/login.php`, masuk sebagai `admin` dengan password dari `ADMIN_PASSWORD`,
   lalu hapus baris itu dari `.env`.
7. Dari laptop, jalankan `php tool/uji_api.php https://DOMAIN/api/`.
