USE penjualan;

-- Perubahan database dari praktikum 14 ke UAS, dijalankan satu kali saja
RENAME TABLE barang TO produk;

-- password kosong berarti akun hanya bisa masuk lewat Google
ALTER TABLE user
  MODIFY user_id VARCHAR(30) NOT NULL,
  MODIFY name VARCHAR(50),
  MODIFY password VARCHAR(255) NULL,
  ADD google_sub VARCHAR(255) NULL UNIQUE;

-- Data pembeli, satu user punya satu data konsumen
CREATE TABLE konsumen (
  id INT NOT NULL AUTO_INCREMENT PRIMARY KEY,
  id_user INT NOT NULL UNIQUE,
  nama VARCHAR(50) NOT NULL,
  no_hp VARCHAR(15) NOT NULL DEFAULT '',
  alamat VARCHAR(200) NOT NULL DEFAULT '',
  email VARCHAR(100) NOT NULL DEFAULT '',
  FOREIGN KEY (id_user) REFERENCES user (id)
);

-- Tanda login aplikasi, yang disimpan hanya hash dari token
CREATE TABLE token_login (
  token_hash CHAR(64) NOT NULL PRIMARY KEY,
  id_user INT NOT NULL,
  kedaluwarsa DATETIME NOT NULL,
  FOREIGN KEY (id_user) REFERENCES user (id) ON DELETE CASCADE
);

-- Catatan salah password untuk membatasi percobaan login
CREATE TABLE gagal_masuk (
  id INT NOT NULL AUTO_INCREMENT PRIMARY KEY,
  user_id VARCHAR(30) NOT NULL,
  waktu DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  INDEX (user_id, waktu)
);

-- kunci mencegah pesanan ganda saat tombol ditekan dua kali
ALTER TABLE jual
  MODIFY metode ENUM('midtrans', 'transfer', 'tunai') NOT NULL,
  ADD id_konsumen INT NULL,
  ADD kunci CHAR(32) NULL UNIQUE,
  ADD link VARCHAR(255) NOT NULL DEFAULT '',
  ADD dibayar INT NOT NULL DEFAULT 0,
  ADD kembali INT NOT NULL DEFAULT 0,
  ADD FOREIGN KEY (id_konsumen) REFERENCES konsumen (id);

INSERT INTO konsumen (id_user, nama)
  SELECT id, COALESCE(name, user_id) FROM user WHERE hak_akses = 2;
