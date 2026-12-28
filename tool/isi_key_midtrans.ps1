# Menyimpan Server Key Sandbox Midtrans yang sudah di-copy (Ctrl+C) ke file .env di XAMPP
param([string]$Teks = (Get-Clipboard -Raw), [string]$File = 'C:\xampp\htdocs\warung_kevin\.env')
$key = "$Teks".Trim()
if ($key -notmatch '^(SB-)?Mid-server-[A-Za-z0-9_~.-]{8,}$') { Write-Host 'GAGAL: isi clipboard bukan Server Key Midtrans. Copy Server Key-nya saja (mengandung tulisan Mid-server), lalu ulangi.'; exit 1 }
[IO.File]::WriteAllText($File, "MIDTRANS_SERVER_KEY=`"$key`"`n")
Write-Host 'BERHASIL: Server Key Midtrans sudah tersimpan.'
