# Membuat kunci tanda tangan APK. Password diketik sendiri dan tidak tampil di layar.
# Kunci disimpan di luar folder projek, key.properties sudah diabaikan oleh Git
param(
    [string]$Folder = "$env:USERPROFILE\Developer\UAS-Warung-Kevin\kunci_warung_kevin",
    [string]$Properti = "$PSScriptRoot\..\android\key.properties"
)
$ErrorActionPreference = 'Stop'
$kunci = Join-Path $Folder 'warung_kevin.jks'
$keytool = Join-Path $env:JAVA_HOME 'bin\keytool.exe'

if (Test-Path $kunci) {
    Write-Host "Kunci sudah ada di $kunci, tidak dibuat ulang."
    exit 1
}

function Read-Password($tulisan) {
    $aman = Read-Host $tulisan -AsSecureString
    (New-Object System.Net.NetworkCredential('', $aman)).Password
}

do {
    $password = Read-Password 'Password kunci baru (minimal 8, huruf dan angka saja)'
    $ulang = Read-Password 'Ketik sekali lagi'
    $sah = $password -cmatch '^[A-Za-z0-9]{8,}$' -and $password -ceq $ulang
    if (-not $sah) { Write-Host 'Belum sesuai atau tidak sama, coba lagi.' }
} until ($sah)

New-Item -ItemType Directory -Force $Folder | Out-Null
$env:PW_KUNCI = $password
try {
    # keytool menulis keterangan biasa ke jalur kesalahan, jadi hasilnya dilihat dari kode keluarnya
    $ErrorActionPreference = 'Continue'
    & $keytool -genkeypair -keystore $kunci -storetype PKCS12 -alias warung_kevin `
        -keyalg RSA -keysize 2048 -validity 10000 -dname 'CN=Warung Kevin, C=ID' `
        -storepass:env PW_KUNCI 2>&1 | Out-Null
    if ($LASTEXITCODE -ne 0) { Write-Host 'Kunci gagal dibuat.'; exit 1 }

    $isi = "storeFile=$($kunci -replace '\\', '/')`nkeyAlias=warung_kevin`nstorePassword=$password`nkeyPassword=$password`n"
    [IO.File]::WriteAllText([IO.Path]::GetFullPath($Properti), $isi)

    $rincian = & $keytool -list -v -keystore $kunci -alias warung_kevin -storepass:env PW_KUNCI 2>&1
    $sha1 = [regex]::Match(($rincian -join "`n"), 'SHA1:\s*([0-9A-F:]{59})').Groups[1].Value
    [IO.File]::WriteAllText((Join-Path $Folder 'sha1.txt'), "$sha1`n")
}
finally {
    Remove-Item Env:PW_KUNCI
}
Write-Host ''
Write-Host "Kunci berhasil dibuat: $kunci"
Write-Host "SHA-1: $sha1"
Write-Host 'Simpan salinan folder kunci dan passwordnya di tempat aman.'
