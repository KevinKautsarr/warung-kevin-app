---
name: Warung Kevin
description: Aplikasi pesan ikan bakar untuk Android dan web admin
colors:
  oranye-bara: "#CC3D00"
  oranye-bara-tua: "#A63100"
  oranye-lembut: "#FFEBE1"
  persik: "#FFDECB"
  kuning-pesanan: "#FFC94A"
  latar-abu: "#F6F5F8"
  putih: "#FFFFFF"
  gelap-arang: "#231F2A"
  teks-redup: "#66616F"
  garis: "#DDD9E3"
  bahaya: "#B3261E"
  bahaya-lembut: "#FDE7E4"
typography:
  headline: { fontFamily: "Roboto, sans-serif", fontSize: "28px", fontWeight: 800, lineHeight: 1.2 }
  title: { fontFamily: "Roboto, sans-serif", fontSize: "17px", fontWeight: 700, lineHeight: 1.3 }
  body: { fontFamily: "Roboto, sans-serif", fontSize: "14px", fontWeight: 400, lineHeight: 1.45 }
  label: { fontFamily: "Roboto, sans-serif", fontSize: "12px", fontWeight: 400, lineHeight: 1.4 }
rounded:
  isian: "16px"
  foto: "18px"
  kartu: "24px"
  banner: "32px"
  pil: "999px"
spacing:
  kecil: "8px"
  sedang: "12px"
  kartu: "20px"
components:
  tombol-utama: { backgroundColor: "{colors.oranye-bara}", textColor: "{colors.putih}", rounded: "{rounded.pil}", height: "52px" }
  tombol-garis: { backgroundColor: "{colors.putih}", textColor: "{colors.gelap-arang}", rounded: "{rounded.pil}", height: "52px" }
  kartu: { backgroundColor: "{colors.putih}", rounded: "{rounded.kartu}", padding: "20px" }
  isian: { backgroundColor: "{colors.latar-abu}", textColor: "{colors.gelap-arang}", rounded: "{rounded.isian}" }
  chip-terpilih: { backgroundColor: "{colors.oranye-bara}", textColor: "{colors.putih}", rounded: "{rounded.pil}" }
---

# Design System: Warung Kevin

## Overview

**Creative North Star: "Bara di Meja Terang"**

Meja terang dengan satu titik bara. Latar abu sangat muda dan kartu putih membiarkan foto makanan menonjol, sedangkan oranye dipakai untuk hal yang bisa ditekan atau sedang aktif. Aplikasi dan admin memakai warna, bentuk, dan nama status yang sama.

**Key Characteristics:**
- Foto makanan adalah tombol pesan yang paling besar
- Satu warna aksen, oranye bara
- Bar gelap khusus untuk total belanja
- Gambar ikan dan api dari logo menjadi satu-satunya ilustrasi

## Colors

### Primary
- **Oranye Bara** (#CC3D00): tombol utama, pilihan aktif, ikon aktif. Oranye Bara Tua (#A63100) untuk tautan dan keadaan ditekan.

### Secondary
- **Persik** (#FFDECB): banner, splash, dan bagian atas halaman masuk. Oranye Lembut (#FFEBE1) untuk latar ikon dan menu aktif.
- **Kuning Pesanan** (#FFC94A): pengatur jumlah pada foto yang sudah dipesan.

### Neutral
- **Latar Abu** (#F6F5F8), **Putih** (#FFFFFF), **Gelap Arang** (#231F2A) untuk teks dan bar total, **Teks Redup** (#66616F) untuk keterangan, **Garis** (#DDD9E3).

### Named Rules
**Aturan Kuning.** Kuning hanya berarti "sudah dipesan" atau "menunggu", tidak untuk hiasan.

## Typography

Aplikasi memakai huruf bawaan Android (Roboto), admin memakai huruf sistem. Hierarki dibuat dari ukuran dan ketebalan.

### Hierarchy
- **Headline** (800, 24-28px): judul halaman dan total akhir.
- **Title** (700, 15-20px): judul bagian dan nama produk.
- **Body** (400, 14-16px): isi.
- **Label** (400, 12px): keterangan kecil.

## Layout

Aplikasi dibuat untuk lebar 360 sampai 480, menu dua kolom. Banner hanya tampil di layar setinggi 700 atau lebih agar foto menu tetap terlihat di HP kecil. Admin memakai menu samping 232px; pada lebar 760px ke bawah menu pindah ke bawah dan baris tabel menjadi kartu.

## Elevation & Depth

Kedalaman terutama dari kartu putih di atas latar abu. Bayangan dipakai untuk bagian yang mengambang.

### Shadow Vocabulary
- **mengambang** (`0 8px 24px rgb(35 31 42 / .12)`): menu bawah dan bar aplikasi.
- **kartu-admin** (`0 8px 24px rgb(35 31 42 / .07)`): kartu admin.

## Shapes

Kartu 24, foto di dalam kartu 18, isian 16, banner 32, tombol dan chip berbentuk pil. Tombol kembali berupa kotak putih membulat 14.

## Components

### Buttons
Pil setinggi 52 di aplikasi dan 44 di admin. Utama oranye, kedua putih bergaris, hapus merah muda dengan teks merah.

### Chips
Putih bergaris dengan ikon; yang terpilih berwarna oranye.

### Cards / Containers
Putih tanpa garis tepi, isi berjarak 20. Kartu tidak ditaruh di dalam kartu.

### Inputs / Fields
Garis tipis membulat 16, fokus garis oranye 2px, salah garis merah disertai pesan di bawah isian.

### Navigation
Menu bawah mengambang dengan ikon dan tulisan. Item aktif berlatar oranye lembut.

### Splash, Masuk, dan Daftar
Latar gradasi persik ke jingga dengan garis lengkung putih tipis (`LatarHangat`), lembar putih membulat 36, judul di tengah, isian pil 28, dan tombol gradasi oranye. Gambar ikan di splash berpindah ke tempatnya di halaman Masuk. Gradasi hanya dipakai di tiga halaman ini.

### Bar Total
Bar gelap mengambang berisi total dan tombol Bayar. Mengetuknya membuka pembayaran.

### Langkah Pesanan
Tiga titik mendatar: Dibuat, Dibayar, Lunas. Selalu disertai tulisan status.

## Do's and Don'ts

### Do:
- **Do** pakai warna dari `lib/app_colors.dart` dan `server/admin/style.css`, lalu ubah keduanya bersama.
- **Do** jaga kontras teks minimal 4,5:1 dan area sentuh tombol utama minimal 48.
- **Do** sertakan tulisan pada setiap warna status.

### Don't:
- **Don't** membuat diskon, rating, atau jumlah terjual yang tidak ada datanya.
- **Don't** menulis teks di atas foto makanan.
- **Don't** menambah warna aksen kedua untuk tombol.
