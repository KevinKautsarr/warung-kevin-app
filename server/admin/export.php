<?php
require 'sesi.php';
require '../laporan.php';
require '../pustaka/SimpleXLSXGen.php';
require '../pustaka/fpdf/fpdf.php';
wajibLogin();

// Tanpa tanggal berarti laporan global
$dari = $_GET['dari'] ?? null;
$sampai = $_GET['sampai'] ?? null;
$global = $dari === null && $sampai === null;
$error = $global ? '' : periksaPeriode($dari, $sampai);
$jenis = $_GET['jenis'] ?? '';
if ($error || !in_array($jenis, ['excel', 'pdf'], true)) {
    http_response_code(400);
    exit(e($error ?: 'Jenis export tidak dikenal'));
}

$laporan = ambilLaporan($connection, $dari, $sampai);
$r = $laporan['ringkasan'];
$periode = $global ? 'Semua waktu' : date('d/m/Y', strtotime($dari)) . ' sampai ' . date('d/m/Y', strtotime($sampai));
$namaFile = 'Laporan_Penjualan_' . ($global ? 'Global_' . date('Y-m-d') : "{$dari}_sd_{$sampai}");

if ($jenis === 'excel') {
    // Teks dari pengguna selalu ditulis sebagai teks, sehingga =1+1 tidak menjadi rumus
    $teks = fn($isi) => Shuchkin\SimpleXLSXGen::raw((string) $isi);
    $tebal = fn($judul) => array_map(fn($j) => "<b>$j</b>", $judul);

    $ringkasan = [
        $tebal(['Laporan Penjualan Warung Kevin']),
        ['Periode', $teks($periode)],
        ['Pesanan lunas', $r['jumlah_pesanan']],
        ['Penjualan tanpa ongkir', $r['penjualan']],
        ['Ongkir', $r['ongkir']],
        [],
        $tebal(['Produk', 'Terjual', 'Subtotal']),
    ];
    foreach ($laporan['per_produk'] as $d) {
        $ringkasan[] = [$teks($d['nm_brg']), $d['jumlah'], $d['subtotal']];
    }
    $daftar = [$tebal(['Waktu', 'No. Pesanan', 'Pembeli', 'Metode', 'Penjualan', 'Ongkir', 'Total'])];
    foreach ($laporan['pesanan'] as $p) {
        $daftar[] = [$p['waktu'], $teks($p['order_id']), $teks($p['pembeli']), $teks(ucfirst($p['metode'])),
            $p['penjualan'], $p['ongkir'], $p['total']];
    }
    $excel = new Shuchkin\SimpleXLSXGen();
    $excel->addSheet($ringkasan, 'Ringkasan');
    $excel->addSheet($daftar, 'Pesanan');
    $excel->downloadAs("$namaFile.xlsx");
    exit;
}

// Laporan PDF ukuran A4 dengan nomor halaman
class LaporanPdf extends FPDF
{
    function Footer()
    {
        $this->SetY(-15);
        $this->SetFont('Helvetica', '', 9);
        $this->Cell(0, 10, 'Halaman ' . $this->PageNo() . ' dari {nb}', 0, 0, 'C');
    }

    // $kolom berisi [judul, lebar, rata], judul diulang di setiap halaman baru
    function Tabel($kolom, $baris)
    {
        $judul = function () use ($kolom) {
            $this->SetFont('Helvetica', 'B', 9);
            foreach ($kolom as [$nama, $lebar, $rata]) {
                $this->Cell($lebar, 7, $nama, 'B', 0, $rata);
            }
            $this->Ln();
            $this->SetFont('Helvetica', '', 9);
        };
        $judul();
        foreach ($baris as $isi) {
            if ($this->GetY() + 6 > $this->PageBreakTrigger) {
                $this->AddPage();
                $judul();
            }
            foreach ($kolom as $i => [, $lebar, $rata]) {
                $this->Cell($lebar, 6, $this->Muat($isi[$i], $lebar), 0, 0, $rata);
            }
            $this->Ln();
        }
        $this->Ln(6);
    }

    // Huruf bawaan PDF hanya mengenal huruf Latin, dan teks yang terlalu panjang dipotong
    function Muat($teks, $lebar)
    {
        $teks = mb_convert_encoding((string) $teks, 'Windows-1252', 'UTF-8');
        if ($this->GetStringWidth($teks) <= $lebar - 2) {
            return $teks;
        }
        while ($teks !== '' && $this->GetStringWidth("$teks...") > $lebar - 2) {
            $teks = substr($teks, 0, -1);
        }
        return "$teks...";
    }
}

$pdf = new LaporanPdf();
$pdf->AliasNbPages();
$pdf->SetTitle('Laporan Penjualan Warung Kevin');
$pdf->AddPage();
$pdf->SetFont('Helvetica', 'B', 16);
$pdf->Cell(0, 9, 'Laporan Penjualan Warung Kevin', 0, 1);
$pdf->SetFont('Helvetica', '', 11);
foreach (['Periode' => $periode, 'Pesanan lunas' => $r['jumlah_pesanan'],
    'Penjualan tanpa ongkir' => rupiah($r['penjualan']), 'Ongkir' => rupiah($r['ongkir'])] as $nama => $isi) {
    $pdf->Cell(50, 6, $nama);
    $pdf->Cell(0, 6, $isi, 0, 1);
}
$pdf->Ln(6);
$pdf->Tabel([['Produk', 110, 'L'], ['Terjual', 30, 'R'], ['Subtotal', 50, 'R']],
    array_map(fn($d) => [$d['nm_brg'], $d['jumlah'], rupiah($d['subtotal'])], $laporan['per_produk']));
$pdf->Tabel([['Waktu', 32, 'L'], ['Pembeli', 48, 'L'], ['Metode', 20, 'L'],
    ['Penjualan', 32, 'R'], ['Ongkir', 26, 'R'], ['Total', 32, 'R']],
    array_map(fn($p) => [date('d/m/Y H:i', strtotime($p['waktu'])), $p['pembeli'], ucfirst($p['metode']),
        rupiah($p['penjualan']), rupiah($p['ongkir']), rupiah($p['total'])], $laporan['pesanan']));
$pdf->Output('D', "$namaFile.pdf");
