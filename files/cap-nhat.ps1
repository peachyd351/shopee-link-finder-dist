# Cập nhật Shopee Link Finder từ kho phát hành: đọc ban-moi.json, tải từng file vào thư mục tạm, kiểm SHA-256,
# đủ và đúng hết mới chép đè (server.py chép cuối). Không đụng data\ (key, cookie, ảnh cào) và py\.
# Gọi từ nút "Cập nhật" trong app (MO WEB.bat chạy lại app sau khi xong) hoặc CAP NHAT.bat.
param([switch]$KhoiDong)   # -KhoiDong: gọi lúc mở app — im lặng nếu không có gì, lỗi mạng thì bỏ qua nhanh
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
[Console]::OutputEncoding = [Text.Encoding]::UTF8
$KHO = if ($env:ATL_NGUON_CAP_NHAT) { $env:ATL_NGUON_CAP_NHAT } else { 'https://raw.githubusercontent.com/peachyd351/shopee-link-finder-dist/main' }
$goc = $PSScriptRoot
$tmp = $null
if (Test-Path (Join-Path $goc 'dong-goi.py')) { if (-not $KhoiDong) { Write-Host 'Đây là thư mục mã nguồn (có dong-goi.py): không tự cập nhật.' }; exit 0 }
function Ban([string]$v) { [version]($v -replace '[^\d.]', '') }

try {
    $pbFile = Join-Path $goc 'phien-ban.txt'   # bản biên dịch: server.py là stub, số bản ở phien-ban.txt
    $hien = if (Test-Path $pbFile) { (Get-Content $pbFile -Raw).Trim() }
            else { [regex]::Match((Get-Content (Join-Path $goc 'server.py') -Raw -Encoding UTF8), "PHIEN_BAN = '([\d.]+)'").Groups[1].Value }
    $info = if ($KHO -match '^https?://') { Invoke-RestMethod "$KHO/ban-moi.json?t=$([DateTimeOffset]::Now.ToUnixTimeSeconds())" -UseBasicParsing -TimeoutSec 10 }
            else { Get-Content (Join-Path $KHO 'ban-moi.json') -Raw -Encoding UTF8 | ConvertFrom-Json }
    if ((Ban $info.version) -le (Ban $hien)) { if (-not $KhoiDong) { Write-Host "Đang dùng bản mới nhất ($hien)." -ForegroundColor Green }; exit 0 }
    Write-Host "Có bản mới: $hien → $($info.version), đang cập nhật…" -ForegroundColor Cyan
    if ($info.notes) { Write-Host "`nCó gì mới:`n$($info.notes)`n" }

    $tmp = Join-Path ([IO.Path]::GetTempPath()) ('slf-cap-nhat-' + [guid]::NewGuid())
    New-Item -ItemType Directory $tmp | Out-Null
    $i = 0
    foreach ($f in $info.files) {
        $i++
        if ($f.path -split '/' -contains '..' -or $f.path -match '^(data|py)/') { throw "Đường dẫn lạ trong bản cập nhật: $($f.path)" }
        Write-Host ("Tải {0}/{1}: {2}" -f $i, $info.files.Count, $f.path)
        $ra = Join-Path $tmp ($f.path -replace '/', '\')
        New-Item -ItemType Directory -Force (Split-Path $ra) | Out-Null
        $duong = 'files/' + (($f.path -split '/' | ForEach-Object { [uri]::EscapeDataString($_) }) -join '/')
        if ($KHO -match '^https?://') { Invoke-WebRequest "$KHO/$duong" -OutFile $ra -UseBasicParsing -TimeoutSec 60 }
        else { Copy-Item (Join-Path $KHO ('files\' + ($f.path -replace '/', '\'))) $ra -Force }
        if ((Get-FileHash $ra -Algorithm SHA256).Hash.ToLower() -ne $f.sha256) { throw "File $($f.path) tải về bị lỗi (sai mã kiểm tra), thử lại sau." }
    }
    # chép file đánh dấu phiên bản (phien-ban.txt bản biên dịch / server.py bản .py) sau cùng: lỗi giữa chừng không đổi số bản
    $cuoi = @('server.py', 'phien-ban.txt') | Where-Object { $info.files.path -contains $_ }
    $ds = @($info.files.path | Where-Object { $cuoi -notcontains $_ }) + $cuoi
    foreach ($p in $ds) {
        $to = Join-Path $goc ($p -replace '/', '\')
        New-Item -ItemType Directory -Force (Split-Path $to) | Out-Null
        Copy-Item (Join-Path $tmp ($p -replace '/', '\')) $to -Force
    }
    # thư viện đổi thì cài thêm
    $pyExe = Join-Path $goc 'py\python.exe'
    $dau = Join-Path $goc 'py\thu-vien.sha256'
    $moi = (Get-FileHash (Join-Path $goc 'thu-vien.txt') -Algorithm SHA256).Hash
    if ((Test-Path $pyExe) -and (-not (Test-Path $dau) -or (Get-Content $dau -Raw).Trim() -ne $moi)) {
        Write-Host 'Cài thêm thư viện mới…'
        $ErrorActionPreference = 'Continue'
        & $pyExe -m pip install -q --disable-pip-version-check --no-warn-script-location -r (Join-Path $goc 'thu-vien.txt')
        if ($LASTEXITCODE -eq 0) { Set-Content $dau $moi -Encoding ascii }
    }
    $k = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\ShopeeLinkFinder'
    if (Test-Path $k) { Set-ItemProperty $k -Name DisplayVersion -Value $info.version }
    Write-Host "`nĐã cập nhật lên $($info.version)." -ForegroundColor Green
} catch {
    if ($KhoiDong) { Write-Host "Chưa cập nhật được ($($_.Exception.Message)) — chạy bản đang có." -ForegroundColor Yellow; exit 0 }
    Write-Host "`nLỗi cập nhật: $($_.Exception.Message)" -ForegroundColor Red
    Write-Host 'Bản đang dùng vẫn chạy bình thường. Thử lại sau ít phút.'
    exit 1
} finally {
    if ($tmp -and (Test-Path $tmp)) { Remove-Item $tmp -Recurse -Force -ErrorAction SilentlyContinue }
}
