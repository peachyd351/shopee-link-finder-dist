# Mở Shopee Link Finder. Lối tắt gọi chay.vbs -> chạy file này ẩn (không cửa sổ đen). Đóng cửa sổ web là server tự tắt.
#   1. Kiểm bản mới, có thì tự cập nhật (mất mạng/lỗi thì bỏ qua, chạy bản đang có)
#   2. Chạy server; bấm "Cập nhật" trong app -> server thoát mã 3 -> cập nhật -> chạy lại
$ErrorActionPreference = 'Continue'
$env:PYTHONUTF8 = '1'
$goc = $PSScriptRoot
Set-Location $goc
$py = 'python'
if (Test-Path 'C:\Users\admin\MuseFashionVideo\moi-truong\py\Scripts\python.exe') { $py = 'C:\Users\admin\MuseFashionVideo\moi-truong\py\Scripts\python.exe' }
if (Test-Path (Join-Path $goc 'py\python.exe')) { $py = Join-Path $goc 'py\python.exe' }
$them = @(); if ($env:MO -or $env:ATL_KHONG_MO) { $them += '--khong-mo' }
$capNhat = Join-Path $goc 'cap-nhat.ps1'
$log = Join-Path $goc 'data\nhat-ky.log'
New-Item -ItemType Directory -Force (Split-Path $log) | Out-Null

if (Test-Path $capNhat) { & powershell -NoProfile -ExecutionPolicy Bypass -File $capNhat -KhoiDong *>> $log }
while ($true) {
    & $py (Join-Path $goc 'server.py') @them *>> $log
    $ma = $LASTEXITCODE
    if ($ma -ne 3) { break }
    & powershell -NoProfile -ExecutionPolicy Bypass -File $capNhat *>> $log
    $them = @('--khong-mo')   # trang web đang mở tự tải lại
}
