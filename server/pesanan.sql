USE penjualan;

-- Data pesanan dari aplikasi, total sudah termasuk ongkir
CREATE TABLE IF NOT EXISTS jual (
  order_id VARCHAR(30) NOT NULL PRIMARY KEY,
  waktu DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  pembeli VARCHAR(50) NOT NULL,
  tujuan VARCHAR(200) NOT NULL,
  kurir VARCHAR(30) NOT NULL,
  ongkir INT NOT NULL,
  total INT NOT NULL,
  metode ENUM('midtrans', 'transfer') NOT NULL,
  status ENUM('menunggu', 'dicek', 'lunas', 'ditolak', 'gagal') NOT NULL DEFAULT 'menunggu',
  bukti VARCHAR(100)
);

CREATE TABLE IF NOT EXISTS detailjual (
  id INT NOT NULL AUTO_INCREMENT PRIMARY KEY,
  order_id VARCHAR(30) NOT NULL,
  kd_brg CHAR(6) NOT NULL,
  nm_brg VARCHAR(30) NOT NULL,
  harga INT NOT NULL,
  jumlah INT NOT NULL,
  FOREIGN KEY (order_id) REFERENCES jual (order_id)
);
