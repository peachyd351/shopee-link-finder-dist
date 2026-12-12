# Mở Shopee Link Finder (MO WEB.bat gọi). 12/12/2026 user: "tắt đi mở lại app là tự cập nhật":
#   1. Kiểm bản mới trên kho phát hành, có thì cập nhật luôn (mất mạng / lỗi thì bỏ qua, chạy bản đang có)
#   2. Chạy server; bấm "Cập nhật" trong app → server thoát mã 3 → cập nhật → chạy lại
# Script PowerShell đọc hết một lần khi chạy nên cập nhật ghi đè chính nó cũng không sao (khác file .bat).
$ErrorActionPreference = 'Continue'
[Console]::OutputEncoding = [Text.Encoding]::UTF8
$Host.UI.RawUI.WindowTitle = 'Shopee Link Finder'
$goc = $PSScriptRoot
Set-Location $goc
$env:PYTHONUTF8 = '1'
$py = 'python'
if (Test-Path 'C:\Users\admin\MuseFashionVideo\moi-truong\py\Scripts\python.exe') { $py = 'C:\Users\admin\MuseFashionVideo\moi-truong\py\Scripts\python.exe' }
if (Test-Path (Join-Path $goc 'py\python.exe')) { $py = Join-Path $goc 'py\python.exe' }
$them = @(); if ($env:MO -or $env:ATL_KHONG_MO) { $them += '--khong-mo' }
$capNhat = Join-Path $goc 'cap-nhat.ps1'

if (Test-Path $capNhat) { & powershell -NoProfile -ExecutionPolicy Bypass -File $capNhat -KhoiDong }
while ($true) {
    & $py (Join-Path $goc 'server.py') @them
    $ma = $LASTEXITCODE
    if ($ma -ne 3) { break }
    & powershell -NoProfile -ExecutionPolicy Bypass -File $capNhat
    $them = @('--khong-mo')   # trang web đang mở tự tải lại
}
if ($ma -ne 0) { Read-Host "`nApp đã dừng (mã $ma). Bấm Enter để đóng" | Out-Null }
