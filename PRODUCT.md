# Product

<!-- impeccable:product-schema 1 -->

## Platform

android

## Users

Pembeli warung ikan bakar yang memesan makanan dan minuman sendiri lewat HP Android, sering dengan satu tangan dan cahaya terang.
Admin warung memeriksa pesanan, produk, konsumen, dan laporan lewat browser di laptop, kadang di HP.

## Product Purpose

Aplikasi Android Warung Kevin untuk melihat menu, menghitung total belanja, memilih kurir, membayar, dan melihat riwayat pesanan.
Berhasil jika pembeli bisa menyelesaikan pesanan tanpa bantuan dan admin bisa memutuskan pembayaran dengan cepat.

## Positioning

Menambah pesanan cukup dengan mengetuk foto makanannya, dan totalnya langsung terlihat di bawah layar.

## Operating Context

- Aplikasi didemokan di HP Android saat presentasi UAS.
- Admin memakai web PHP di server yang sama dengan API aplikasi.
- Pembayaran lewat Midtrans, transfer dengan bukti, atau tunai.

## Capabilities and Constraints

- Ketuk nama produk membuka deskripsi. Ketuk gambar menambah ke total di bawah. Ketuk total membuka pembayaran.
- Menu kanan atas berisi Call Center, SMS Center, Lokasi / Maps, Update User & Password, dan Logout.
- Ongkir memakai jenis paket dan kota tujuan. Nota bisa dicetak setelah lunas.
- Harga ditulis `Rp. 25.000`.
- Bahasa Indonesia di semua halaman.
- Tidak ada diskon, ulasan, rating, atau jumlah terjual, jadi angka seperti itu tidak boleh dikarang.
- Library baru hanya ditambah dengan izin pemilik.

## Brand Commitments

- Nama Warung Kevin dan logo ikan bakar dengan api.
- Warna utama oranye bara.
- Acuan dari pemilik: gambar aplikasi toko modern dengan kartu membulat besar, tombol pil, chip kategori, banner, menu bawah mengambang, dan pelacakan bertahap.

## Evidence on Hand

- Foto delapan produk di `assets/images` dan `server/gambar`.
- Logo di `assets/images/logo.png`.

## Product Principles

- Foto makanan paling menonjol, hiasan mengalah.
- Total belanja selalu terlihat saat memilih menu.
- Status pesanan selalu ditulis dengan kata, tidak hanya warna.
- Satu tindakan utama di setiap layar.

## Accessibility & Inclusion

Area sentuh minimal 48 dp, kontras teks minimal 4,5, muat di layar 360x640 dengan huruf 1,3 kali, dan bisa dibaca pembaca layar.
