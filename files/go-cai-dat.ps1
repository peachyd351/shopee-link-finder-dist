# Gỡ Shopee Link Finder: tắt app, xoá lịch 5h, lối tắt, mục gỡ cài đặt và thư mục cài.
# Hỏi trước có giữ ảnh cào + key/cookie (thư mục data\) không. Không đụng Chrome cài trên máy.
param([switch]$TuTam, [string]$Goc = '', [switch]$XoaHet, [switch]$GiuData)
$ErrorActionPreference = 'Continue'
[Console]::OutputEncoding = [Text.Encoding]::UTF8
if (-not $TuTam) {   # chạy lại từ bản sao trong TEMP để xoá được chính thư mục chứa script này
    $ban = Join-Path $env:TEMP 'slf-go-cai-dat.ps1'
    Copy-Item $MyInvocation.MyCommand.Path $ban -Force
    $them = @(); if ($XoaHet) { $them += '-XoaHet' }; if ($GiuData) { $them += '-GiuData' }
    & powershell.exe -NoProfile -ExecutionPolicy Bypass -File $ban -TuTam -Goc $PSScriptRoot @them
    exit $LASTEXITCODE
}
$TEN = 'Shopee Link Finder'
Write-Host "Gỡ $TEN ($Goc)" -ForegroundColor Cyan
$giu = [bool]$GiuData
if (-not $XoaHet -and -not $GiuData) {
    $tl = Read-Host 'Giữ lại ảnh đã cào và key/cookie để lần sau cài lại dùng tiếp? (c = giữ, k = xoá hết) [c]'
    $giu = $tl -notmatch '^\s*k'
}
Get-CimInstance Win32_Process -Filter "Name like 'python%.exe'" -ErrorAction SilentlyContinue |
    Where-Object { $_.CommandLine -and $_.CommandLine -like "*$Goc*server.py*" } |
    ForEach-Object { Stop-Process -Id $_.ProcessId -Force -ErrorAction SilentlyContinue }
# Chrome cào của tool (hồ sơ riêng trong data\chrome-cao) — chỉ tắt đúng Chrome đó
Get-CimInstance Win32_Process -Filter "Name = 'chrome.exe'" -ErrorAction SilentlyContinue |
    Where-Object { $_.CommandLine -and $_.CommandLine -like "*$Goc*chrome-cao*" } |
    ForEach-Object { Stop-Process -Id $_.ProcessId -Force -ErrorAction SilentlyContinue }
Start-Sleep -Seconds 1
schtasks /Delete /F /TN 'AnhTimLink\Cao anh 5h' *> $null
foreach ($thu in @([Environment]::GetFolderPath('Desktop'), [Environment]::GetFolderPath('Programs'))) {
    Remove-Item (Join-Path $thu "$TEN.lnk") -Force -ErrorAction SilentlyContinue
}
Remove-Item 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\ShopeeLinkFinder' -Recurse -Force -ErrorAction SilentlyContinue
if ($Goc -and (Test-Path (Join-Path $Goc 'server.py'))) {   # chỉ xoá đúng thư mục có server.py của tool
    Get-ChildItem $Goc -Force | Where-Object { -not ($giu -and $_.Name -eq 'data') } |
        Remove-Item -Recurse -Force -ErrorAction SilentlyContinue
    if (-not $giu) { Remove-Item $Goc -Recurse -Force -ErrorAction SilentlyContinue }
}
if ($giu) { Write-Host "`nĐÃ GỠ. Ảnh cào và key/cookie vẫn ở $Goc\data (cài lại là dùng tiếp)." -ForegroundColor Green }
else { Write-Host "`nĐÃ GỠ HẾT." -ForegroundColor Green }
if (-not $XoaHet -and -not $GiuData) { Read-Host 'Bấm Enter để đóng' | Out-Null }
