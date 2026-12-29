import 'product.dart';

// Model item yang dipesan dalam satu transaksi
class ItemRiwayat {
  final String kode;
  final String nama;
  final int harga;
  final int jumlah;

  const ItemRiwayat({
    this.kode = '',
    required this.nama,
    required this.harga,
    required this.jumlah,
  });

  // Getter subtotal per item (harga x jumlah)
  int get subtotal => harga * jumlah;

  factory ItemRiwayat.fromJson(Map<String, dynamic> json) => ItemRiwayat(
        kode: json['kode'] as String? ?? '',
        nama: json['nama'] as String? ?? '',
        harga: (json['harga'] as num?)?.toInt() ?? 0,
        jumlah: (json['jumlah'] as num?)?.toInt() ?? 0,
      );
}

// Model satu pesanan, isinya sama dengan tabel jual dan detailjual
class Transaksi {
  final String id;
  final DateTime waktu;
  final List<ItemRiwayat> items;
  // Total sudah termasuk ongkir
  final int total;
  final int ongkir;
  final String kurir;
  final String tujuan;
  final int uangDiterima;
  final int kembalian;
  // Sama dengan kolom metode dan status di tabel jual
  final String metode;
  final String status;
  final String linkBayar;

  const Transaksi({
    required this.id,
    required this.waktu,
    required this.items,
    required this.total,
    this.ongkir = 0,
    this.kurir = '',
    this.tujuan = '',
    this.uangDiterima = 0,
    this.kembalian = 0,
    required this.metode,
    required this.status,
    this.linkBayar = '',
  });

  bool get tunai => metode == 'tunai';
  bool get belumSelesai => status != 'lunas' && status != 'gagal';

  String get labelStatus => switch (status) {
        'lunas' => 'Lunas',
        'dicek' => 'Bukti Sedang Dicek',
        'ditolak' => 'Bukti Ditolak',
        'gagal' => 'Pembayaran Gagal',
        _ => 'Menunggu Pembayaran',
      };

  // Salinan transaksi dengan status terbaru dari server
  Transaksi denganStatus(String statusBaru) => Transaksi(
        id: id,
        waktu: waktu,
        items: items,
        total: total,
        ongkir: ongkir,
        kurir: kurir,
        tujuan: tujuan,
        uangDiterima: uangDiterima,
        kembalian: kembalian,
        metode: metode,
        status: statusBaru,
        linkBayar: linkBayar,
      );

  // Membaca satu pesanan dari jawaban riwayat.php
  factory Transaksi.fromJson(Map<String, dynamic> json) => Transaksi(
        id: json['order_id'] as String,
        waktu: DateTime.parse(json['waktu'] as String).toLocal(),
        items: [for (final item in json['items'] as List) ItemRiwayat.fromJson(item)],
        total: (json['total'] as num).toInt(),
        ongkir: (json['ongkir'] as num?)?.toInt() ?? 0,
        kurir: json['kurir'] as String? ?? '',
        tujuan: json['tujuan'] as String? ?? '',
        uangDiterima: (json['dibayar'] as num?)?.toInt() ?? 0,
        kembalian: (json['kembali'] as num?)?.toInt() ?? 0,
        metode: json['metode'] as String,
        status: json['status'] as String,
        linkBayar: json['link'] as String? ?? '',
      );
}

// Format tanggal lokal Indonesia tanpa package intl (contoh: '10 Nov 2026, 14:35')
String formatTanggal(DateTime waktu) {
  const namaBulan = [
    '',
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'Mei',
    'Jun',
    'Jul',
    'Agu',
    'Sep',
    'Okt',
    'Nov',
    'Des',
  ];
  final d = waktu.day.toString().padLeft(2, '0');
  final m = (waktu.month >= 1 && waktu.month <= 12) ? namaBulan[waktu.month] : '';
  final y = waktu.year;
  final h = waktu.hour.toString().padLeft(2, '0');
  final min = waktu.minute.toString().padLeft(2, '0');
  return '$d $m $y, $h:$min';
}

// Logika salin struk: menyusun teks struk pembayaran polos untuk dibagikan / disalin ke clipboard
String buatTeksStruk(Transaksi t) {
  final buffer = StringBuffer();
  buffer.writeln('STRUK PEMBAYARAN');
  buffer.writeln('Warung Kevin');
  buffer.writeln('Bandungrejo, Mranggen, Demak');
  buffer.writeln(formatTanggal(t.waktu));
  buffer.writeln('------------------------');
  for (final item in t.items) {
    buffer.writeln(item.nama);
    buffer.writeln('  ${item.jumlah} x ${formatRupiah(item.harga)} = ${formatRupiah(item.subtotal)}');
  }
  buffer.writeln('------------------------');
  if (t.kurir.isNotEmpty) {
    buffer.writeln('Dikirim ke     : ${t.tujuan}');
    buffer.writeln('Kurir          : ${t.kurir}');
    buffer.writeln('Ongkir         : ${formatRupiah(t.ongkir)}');
  }
  buffer.writeln('Total          : ${formatRupiah(t.total)}');
  if (t.tunai) {
    buffer.writeln('Uang Diterima  : ${formatRupiah(t.uangDiterima)}');
    buffer.writeln('Kembalian      : ${formatRupiah(t.kembalian)}');
  } else {
    buffer.writeln('Metode         : ${t.metode}');
    buffer.writeln('Status         : ${t.labelStatus}');
  }
  buffer.write('Terima kasih!');
  return buffer.toString();
}
