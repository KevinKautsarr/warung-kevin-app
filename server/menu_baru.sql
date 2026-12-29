-- Tambahan menu gorengan, pelengkap, lele bakar, dan es cendol nangka. Aman dijalankan ulang, produk yang sudah ada tidak diubah
INSERT IGNORE INTO produk (kd_brg, nm_brg, satuan, harga, harga_beli, stok, stok_min, deskripsi, kategori, gambar) VALUES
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
