// Model data produk restoran ikan bakar "Warung Kevin"
class Product {
  final int? id;
  final String nama;
  final String deskripsi;
  final int harga;
  final String gambar;
  final String kategori;

  const Product({
    this.id,
    required this.nama,
    required this.deskripsi,
    required this.harga,
    required this.gambar,
    this.kategori = 'Menu Ikan',
  });

  // Mengubah object Product menjadi Map untuk disimpan ke SQLite
  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'nama': nama,
      'deskripsi': deskripsi,
      'harga': harga,
      'gambar': gambar,
      'kategori': kategori,
    };
  }

  // Membuat object Product dari data SQLite
  factory Product.fromMap(Map<String, dynamic> map) {
    return Product(
      id: map['id'] as int,
      nama: map['nama'] as String,
      deskripsi: map['deskripsi'] as String,
      harga: map['harga'] as int,
      gambar: map['gambar'] as String,
      kategori: map['kategori'] as String,
    );
  }
}

// Fungsi pembantu untuk memformat angka menjadi format Rupiah
String formatRupiah(num angka) {
  return 'Rp. ${angka.toStringAsFixed(0).replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (m) => '.')}';
}

// Konstanta daftar kategori menu di Warung Kevin
const List<String> daftarKategori = ['Semua', 'Menu Ikan', 'Minuman'];

// Menu awal Warung Kevin, hanya dipakai sekali untuk mengisi tabel produk saat database dibuat
const List<Product> produkAwal = [
  Product(
    nama: 'Nila Bakar Kecap',
    deskripsi: 'Ikan nila segar dibakar dengan bumbu kecap manis gurih khas Warung Kevin.',
    harga: 25000,
    gambar: 'assets/images/nila-bakar-kecap.jpg',
    kategori: 'Menu Ikan',
  ),
  Product(
    nama: 'Nila Bakar Rica',
    deskripsi: 'Ikan nila bakar lezat berbalut sambal rica pedas gurih menggugah selera.',
    harga: 26000,
    gambar: 'assets/images/ikan-nila-bakar-rica.jpg',
    kategori: 'Menu Ikan',
  ),
  Product(
    nama: 'Gurame Bakar',
    deskripsi: 'Ikan gurame bakar bumbu rempah pilihan dengan cita rasa gurih dan aroma sedap.',
    harga: 35000,
    gambar: 'assets/images/ikan-gurame-bakar.jpg',
    kategori: 'Menu Ikan',
  ),
  Product(
    nama: 'Gurame Asam Manis',
    deskripsi: 'Ikan gurame krispi disiram kuah saus asam manis segar bertabur rempah.',
    harga: 38000,
    gambar: 'assets/images/ikan-gurame-asam-manis.jpg',
    kategori: 'Menu Ikan',
  ),
  Product(
    nama: 'Bawal Bakar Kecap',
    deskripsi: 'Ikan bawal bakar bumbu kecap manis gurih meresap dengan tekstur daging lembut.',
    harga: 28000,
    gambar: 'assets/images/ikan-bawal-bakar-kecap.jpg',
    kategori: 'Menu Ikan',
  ),
  Product(
    nama: 'Es Kelapa Muda',
    deskripsi: 'Es kelapa muda asli yang manis, segar, dan murni pelepas dahaga.',
    harga: 8000,
    gambar: 'assets/images/es-kelapa-muda.jpg',
    kategori: 'Minuman',
  ),
  Product(
    nama: 'Es Jeruk',
    deskripsi: 'Perasan jeruk peras asli dingin menyegarkan, cocok setelah makan bakar-bakaran.',
    harga: 6000,
    gambar: 'assets/images/es-jeruk.jpg',
    kategori: 'Minuman',
  ),
  Product(
    nama: 'Es Teh Manis',
    deskripsi: 'Es teh manis segar khas warung, wangi melati dan pas dinikmati siang hari.',
    harga: 4000,
    gambar: 'assets/images/es-teh.jpg',
    kategori: 'Minuman',
  ),
];
