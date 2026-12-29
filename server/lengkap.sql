-- Database lengkap Warung Kevin untuk hosting baru.
-- Pilih dulu databasenya di phpMyAdmin, lalu impor file ini satu kali saja.
-- Isinya struktur tabel, 8 produk, dan satu admin tanpa password (lihat ADMIN_PASSWORD di .env.example)
SET NAMES utf8mb4;

CREATE TABLE `user` (
  `id` int(4) NOT NULL AUTO_INCREMENT,
  `user_id` varchar(30) NOT NULL,
  `name` varchar(50) DEFAULT NULL,
  `password` varchar(255) DEFAULT NULL,
  `hak_akses` int(1) DEFAULT NULL,
  `google_sub` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `user_id` (`user_id`),
  UNIQUE KEY `google_sub` (`google_sub`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE `konsumen` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `id_user` int(11) NOT NULL,
  `nama` varchar(50) NOT NULL,
  `no_hp` varchar(15) NOT NULL DEFAULT '',
  `alamat` varchar(200) NOT NULL DEFAULT '',
  `email` varchar(100) NOT NULL DEFAULT '',
  PRIMARY KEY (`id`),
  UNIQUE KEY `id_user` (`id_user`),
  CONSTRAINT `konsumen_ibfk_1` FOREIGN KEY (`id_user`) REFERENCES `user` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE `token_login` (
  `token_hash` char(64) NOT NULL,
  `id_user` int(11) NOT NULL,
  `kedaluwarsa` datetime NOT NULL,
  PRIMARY KEY (`token_hash`),
  KEY `id_user` (`id_user`),
  CONSTRAINT `token_login_ibfk_1` FOREIGN KEY (`id_user`) REFERENCES `user` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE `gagal_masuk` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `user_id` varchar(30) NOT NULL,
  `waktu` datetime NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `user_id` (`user_id`,`waktu`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE `produk` (
  `kd_brg` char(6) NOT NULL,
  `nm_brg` varchar(30) DEFAULT NULL,
  `satuan` varchar(10) DEFAULT NULL,
  `harga` double DEFAULT NULL,
  `harga_beli` double DEFAULT NULL,
  `stok` int(4) DEFAULT NULL,
  `stok_min` int(4) DEFAULT NULL,
  `deskripsi` varchar(255) DEFAULT NULL,
  `kategori` varchar(20) DEFAULT NULL,
  `gambar` varchar(100) DEFAULT NULL,
  PRIMARY KEY (`kd_brg`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE `jual` (
  `order_id` varchar(30) NOT NULL,
  `waktu` datetime NOT NULL DEFAULT current_timestamp(),
  `pembeli` varchar(50) NOT NULL,
  `tujuan` varchar(200) NOT NULL,
  `kurir` varchar(30) NOT NULL,
  `ongkir` int(11) NOT NULL,
  `total` int(11) NOT NULL,
  `metode` enum('midtrans','transfer','tunai') NOT NULL,
  `status` enum('menunggu','dicek','lunas','ditolak','gagal') NOT NULL DEFAULT 'menunggu',
  `bukti` varchar(100) DEFAULT NULL,
  `id_konsumen` int(11) DEFAULT NULL,
  `kunci` char(32) DEFAULT NULL,
  `link` varchar(255) NOT NULL DEFAULT '',
  `dibayar` int(11) NOT NULL DEFAULT 0,
  `kembali` int(11) NOT NULL DEFAULT 0,
  PRIMARY KEY (`order_id`),
  UNIQUE KEY `kunci` (`kunci`),
  KEY `id_konsumen` (`id_konsumen`),
  CONSTRAINT `jual_ibfk_1` FOREIGN KEY (`id_konsumen`) REFERENCES `konsumen` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE `detailjual` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `order_id` varchar(30) NOT NULL,
  `kd_brg` char(6) NOT NULL,
  `nm_brg` varchar(30) NOT NULL,
  `harga` int(11) NOT NULL,
  `jumlah` int(11) NOT NULL,
  PRIMARY KEY (`id`),
  KEY `order_id` (`order_id`),
  CONSTRAINT `detailjual_ibfk_1` FOREIGN KEY (`order_id`) REFERENCES `jual` (`order_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

INSERT INTO `produk` (`kd_brg`, `nm_brg`, `satuan`, `harga`, `harga_beli`, `stok`, `stok_min`, `deskripsi`, `kategori`, `gambar`) VALUES ('B-0001','Nila Bakar Kecap','Porsi',25000,17000,50,5,'Ikan nila segar dibakar dengan bumbu kecap manis gurih khas Warung Kevin.','Menu Ikan','nila-bakar-kecap.jpg');
INSERT INTO `produk` (`kd_brg`, `nm_brg`, `satuan`, `harga`, `harga_beli`, `stok`, `stok_min`, `deskripsi`, `kategori`, `gambar`) VALUES ('B-0002','Nila Bakar Rica','Porsi',26000,18000,50,5,'Ikan nila bakar lezat berbalut sambal rica pedas gurih menggugah selera.','Menu Ikan','ikan-nila-bakar-rica.jpg');
INSERT INTO `produk` (`kd_brg`, `nm_brg`, `satuan`, `harga`, `harga_beli`, `stok`, `stok_min`, `deskripsi`, `kategori`, `gambar`) VALUES ('B-0003','Gurame Bakar','Porsi',35000,25000,40,5,'Ikan gurame bakar bumbu rempah pilihan dengan cita rasa gurih dan aroma sedap.','Menu Ikan','ikan-gurame-bakar.jpg');
INSERT INTO `produk` (`kd_brg`, `nm_brg`, `satuan`, `harga`, `harga_beli`, `stok`, `stok_min`, `deskripsi`, `kategori`, `gambar`) VALUES ('B-0004','Gurame Asam Manis','Porsi',38000,27000,40,5,'Ikan gurame krispi disiram kuah saus asam manis segar bertabur rempah.','Menu Ikan','ikan-gurame-asam-manis.jpg');
INSERT INTO `produk` (`kd_brg`, `nm_brg`, `satuan`, `harga`, `harga_beli`, `stok`, `stok_min`, `deskripsi`, `kategori`, `gambar`) VALUES ('B-0005','Bawal Bakar Kecap','Porsi',28000,19000,40,5,'Ikan bawal bakar bumbu kecap manis gurih meresap dengan tekstur daging lembut.','Menu Ikan','ikan-bawal-bakar-kecap.jpg');
INSERT INTO `produk` (`kd_brg`, `nm_brg`, `satuan`, `harga`, `harga_beli`, `stok`, `stok_min`, `deskripsi`, `kategori`, `gambar`) VALUES ('B-0006','Es Kelapa Muda','Gelas',8000,5000,60,10,'Es kelapa muda asli yang manis, segar, dan murni pelepas dahaga.','Minuman','es-kelapa-muda.jpg');
INSERT INTO `produk` (`kd_brg`, `nm_brg`, `satuan`, `harga`, `harga_beli`, `stok`, `stok_min`, `deskripsi`, `kategori`, `gambar`) VALUES ('B-0007','Es Jeruk','Gelas',6000,3500,80,10,'Perasan jeruk peras asli dingin menyegarkan, cocok setelah makan bakar-bakaran.','Minuman','es-jeruk.jpg');
INSERT INTO `produk` (`kd_brg`, `nm_brg`, `satuan`, `harga`, `harga_beli`, `stok`, `stok_min`, `deskripsi`, `kategori`, `gambar`) VALUES ('B-0008','Es Teh Manis','Gelas',4000,1500,100,10,'Es teh manis segar khas warung, wangi melati dan pas dinikmati siang hari.','Minuman','es-teh.jpg');
INSERT INTO produk (kd_brg, nm_brg, satuan, harga, harga_beli, stok, stok_min, deskripsi, kategori, gambar) VALUES
('B-0009', 'Bakwan Sayur', 'Porsi', 10000, 6000, 50, 10, 'Bakwan kol, wortel, dan tauge yang digoreng renyah. Satu porsi isi lima, disajikan dengan cabai rawit.', 'Gorengan', 'bakwan-sayur.jpg'),
('B-0010', 'Tempe Mendoan', 'Porsi', 10000, 6000, 50, 10, 'Tempe tipis berbalut tepung dan daun bawang, digoreng setengah matang. Satu porsi isi lima dengan sambal kecap.', 'Gorengan', 'tempe-mendoan.jpg'),
('B-0011', 'Tahu Isi', 'Porsi', 10000, 6000, 50, 10, 'Tahu goreng berisi sayuran berbumbu dengan lapisan tepung renyah. Satu porsi isi lima.', 'Gorengan', 'tahu-isi.jpg'),
('B-0012', 'Pisang Goreng', 'Porsi', 12000, 7000, 40, 10, 'Pisang matang berbalut tepung renyah, manis alami. Satu porsi isi lima.', 'Gorengan', 'pisang-goreng.jpg'),
('B-0013', 'Nasi Putih', 'Porsi', 5000, 2500, 100, 20, 'Nasi putih pulen yang hangat, teman makan ikan bakar.', 'Pelengkap', 'nasi-putih.jpg'),
('B-0014', 'Sambal Terasi', 'Porsi', 4000, 2000, 60, 10, 'Sambal cabai dan tomat ulek dengan terasi bakar. Pedas dan gurih.', 'Pelengkap', 'sambal-terasi.jpg'),
('B-0015', 'Lalapan Segar', 'Porsi', 5000, 2500, 50, 10, 'Timun, tomat, selada, dan kemangi segar.', 'Pelengkap', 'lalapan-segar.jpg'),
('B-0016', 'Kerupuk', 'Bungkus', 3000, 1500, 80, 10, 'Kerupuk renyah untuk pelengkap makan.', 'Pelengkap', 'kerupuk.jpg'),
('B-0017', 'Lele Bakar', 'Porsi', 20000, 13000, 40, 5, 'Ikan lele dibakar dengan bumbu rempah pedas manis sampai kulitnya kecokelatan.', 'Menu Ikan', 'lele-bakar.jpg'),
('B-0018', 'Es Cendol Nangka', 'Gelas', 10000, 6000, 50, 10, 'Cendol hijau dengan santan, gula merah cair, dan potongan nangka. Disajikan dingin.', 'Minuman', 'es-cendol-nangka.jpg');

INSERT INTO `user` (`user_id`, `name`, `password`, `hak_akses`) VALUES ('admin', 'Admin Warung Kevin', NULL, 1);
