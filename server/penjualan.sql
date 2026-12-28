CREATE DATABASE IF NOT EXISTS penjualan CHARACTER SET utf8mb4;
USE penjualan;

-- hak_akses: 1 = admin, 2 = user biasa
CREATE TABLE IF NOT EXISTS user (
  id INT(4) NOT NULL AUTO_INCREMENT PRIMARY KEY,
  user_id VARCHAR(10) NOT NULL UNIQUE,
  name VARCHAR(30),
  password VARCHAR(32),
  hak_akses INT(1)
);

-- deskripsi, kategori, dan gambar ditambahkan untuk dashboard Warung Kevin
CREATE TABLE IF NOT EXISTS barang (
  kd_brg CHAR(6) NOT NULL PRIMARY KEY,
  nm_brg VARCHAR(30),
  satuan VARCHAR(10),
  harga DOUBLE,
  harga_beli DOUBLE,
  stok INT(4),
  stok_min INT(4),
  deskripsi VARCHAR(255),
  kategori VARCHAR(20),
  gambar VARCHAR(100)
);

INSERT IGNORE INTO user (user_id, name, password, hak_akses) VALUES
('admin', 'Admin Warung Kevin', MD5('admin123'), 1),
('kevin', 'Muhammad Kevin Kautsar', MD5('kevin123'), 2);

INSERT IGNORE INTO barang VALUES
('B-0001', 'Nila Bakar Kecap', 'Porsi', 25000, 17000, 50, 5, 'Ikan nila segar dibakar dengan bumbu kecap manis gurih khas Warung Kevin.', 'Menu Ikan', 'nila-bakar-kecap.jpg'),
('B-0002', 'Nila Bakar Rica', 'Porsi', 26000, 18000, 50, 5, 'Ikan nila bakar lezat berbalut sambal rica pedas gurih menggugah selera.', 'Menu Ikan', 'ikan-nila-bakar-rica.jpg'),
('B-0003', 'Gurame Bakar', 'Porsi', 35000, 25000, 40, 5, 'Ikan gurame bakar bumbu rempah pilihan dengan cita rasa gurih dan aroma sedap.', 'Menu Ikan', 'ikan-gurame-bakar.jpg'),
('B-0004', 'Gurame Asam Manis', 'Porsi', 38000, 27000, 40, 5, 'Ikan gurame krispi disiram kuah saus asam manis segar bertabur rempah.', 'Menu Ikan', 'ikan-gurame-asam-manis.jpg'),
('B-0005', 'Bawal Bakar Kecap', 'Porsi', 28000, 19000, 40, 5, 'Ikan bawal bakar bumbu kecap manis gurih meresap dengan tekstur daging lembut.', 'Menu Ikan', 'ikan-bawal-bakar-kecap.jpg'),
('B-0006', 'Es Kelapa Muda', 'Gelas', 8000, 5000, 60, 10, 'Es kelapa muda asli yang manis, segar, dan murni pelepas dahaga.', 'Minuman', 'es-kelapa-muda.jpg'),
('B-0007', 'Es Jeruk', 'Gelas', 6000, 3500, 80, 10, 'Perasan jeruk peras asli dingin menyegarkan, cocok setelah makan bakar-bakaran.', 'Minuman', 'es-jeruk.jpg'),
('B-0008', 'Es Teh Manis', 'Gelas', 4000, 1500, 100, 10, 'Es teh manis segar khas warung, wangi melati dan pas dinikmati siang hari.', 'Minuman', 'es-teh.jpg');
