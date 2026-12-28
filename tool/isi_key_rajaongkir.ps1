# Menyimpan API key RajaOngkir yang sudah di-copy (Ctrl+C) ke XAMPP
param([string]$Teks = (Get-Clipboard -Raw), [string]$File = 'C:\xampp\htdocs\warung_kevin\api\rajaongkir_key.php')
$key = "$Teks".Trim()
if ($key -notmatch '^[A-Za-z0-9_-]{16,128}$') { Write-Host 'GAGAL: isi clipboard bukan API key. Copy lagi API key-nya saja, lalu ulangi.'; exit 1 }
[IO.File]::WriteAllText($File, "<?php`nreturn '$key';`n")
Write-Host 'BERHASIL: API key RajaOngkir sudah tersimpan.'
