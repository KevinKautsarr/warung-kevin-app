<?php
// Fungsi laporan penjualan, dipakai halaman laporan, export, dan dashboard admin

// Tanggal yang benar-benar ada di kalender, misalnya 2026-02-31 ditolak
function tanggalBenar($teks)
{
    $tanggal = is_string($teks) ? DateTime::createFromFormat('!Y-m-d', $teks) : false;
    return $tanggal && $tanggal->format('Y-m-d') === $teks;
}

// Memeriksa periode, mengembalikan pesan kesalahan atau teks kosong jika benar
function periksaPeriode($dari, $sampai)
{
    return match (true) {
        !tanggalBenar($dari) || !tanggalBenar($sampai) => 'Tanggal tidak benar, silakan pilih ulang',
        $dari > $sampai => 'Tanggal dari tidak boleh setelah tanggal sampai',
        default => '',
    };
}

// Hanya pesanan lunas yang dihitung. Tanggal null berarti laporan global
function ambilLaporan(mysqli $c, ?string $dari, ?string $sampai): array
{
    $syarat = "j.status = 'lunas'";
    $isian = [];
    if ($dari !== null && $sampai !== null) {
        $syarat .= ' AND j.waktu >= ? AND j.waktu < ? + INTERVAL 1 DAY';
        $isian = [$dari, $sampai];
    }

    $stmt = $c->prepare(
        "SELECT j.waktu, j.order_id, j.pembeli, j.metode, j.total - j.ongkir AS penjualan, j.ongkir, j.total
         FROM jual j WHERE $syarat ORDER BY j.waktu, j.order_id");
    $stmt->execute($isian);
    $pesanan = $stmt->get_result()->fetch_all(MYSQLI_ASSOC);
    foreach ($pesanan as &$p) {
        foreach (['penjualan', 'ongkir', 'total'] as $kolom) {
            $p[$kolom] = (int) $p[$kolom];
        }
    }
    unset($p);

    $stmt = $c->prepare(
        "SELECT d.nm_brg, SUM(d.jumlah) AS jumlah, SUM(d.harga * d.jumlah) AS subtotal
         FROM detailjual d JOIN jual j USING (order_id)
         WHERE $syarat GROUP BY d.nm_brg ORDER BY subtotal DESC, d.nm_brg");
    $stmt->execute($isian);
    $perProduk = array_map(
        fn($d) => ['nm_brg' => $d['nm_brg'], 'jumlah' => (int) $d['jumlah'], 'subtotal' => (int) $d['subtotal']],
        $stmt->get_result()->fetch_all(MYSQLI_ASSOC));

    return [
        'ringkasan' => [
            'jumlah_pesanan' => count($pesanan),
            'penjualan' => array_sum(array_column($pesanan, 'penjualan')),
            'ongkir' => array_sum(array_column($pesanan, 'ongkir')),
        ],
        'per_produk' => $perProduk,
        'pesanan' => $pesanan,
    ];
}
