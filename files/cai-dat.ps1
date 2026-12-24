# Bộ cài một bấm Shopee Link Finder (chạy qua CAI DAT.bat hoặc "CAI DAT Shopee Link Finder.bat").
# Cài vào %LOCALAPPDATA%\ShopeeLinkFinder, không cần quyền admin, không đụng Python / phần mềm khác của máy:
#   1. Chép code (từ thư mục giải nén bên cạnh, hoặc tải thẳng từ kho phát hành nếu chỉ có 1 file bộ cài)
#   2. Python 3.11 bản nhúng + thư viện trong thu-vien.txt (máy yếu chạy được: không cần card, không tải trình duyệt)
#   3. Lối tắt Desktop + Start Menu, mục gỡ cài đặt trong "Apps & features", lịch tự lấy ảnh 5h sáng
# Chạy lại bất cứ lúc nào: giữ nguyên key, cookie, ảnh đã cào (thư mục data\).
param([string]$Nguon = '')
$ErrorActionPreference = 'Continue'   # PowerShell 5.1 coi stderr của pip là lỗi; lỗi thật kiểm bằng $LASTEXITCODE
$ProgressPreference = 'SilentlyContinue'
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
[Console]::OutputEncoding = [Text.Encoding]::UTF8

$TEN = 'Shopee Link Finder'
$KHO = if ($env:ATL_NGUON_CAP_NHAT) { $env:ATL_NGUON_CAP_NHAT } else { 'https://raw.githubusercontent.com/peachyd351/shopee-link-finder-dist/main' }
$dich = if ($env:ATL_THU_MUC_CAI) { $env:ATL_THU_MUC_CAI } else { Join-Path $env:LOCALAPPDATA 'ShopeeLinkFinder' }
$PY_URL = 'https://www.python.org/ftp/python/3.11.9/python-3.11.9-embed-amd64.zip'
$VC_URL = 'https://aka.ms/vs/17/release/vc_redist.x64.exe'
$tu = if ($Nguon) { $Nguon } else { Split-Path -Parent $MyInvocation.MyCommand.Path }

function Buoc($s) { Write-Host "`n== $s" -ForegroundColor Cyan }
function Loi($s) { Write-Host "`nLỖI: $s" -ForegroundColor Red; exit 1 }
function Lay($ten, $ra) {   # đọc file từ kho phát hành: URL hoặc thư mục (để thử)
    if ($KHO -match '^https?://') { Invoke-WebRequest "$KHO/$ten" -OutFile $ra -UseBasicParsing -ErrorAction Stop }
    else { Copy-Item (Join-Path $KHO ([uri]::UnescapeDataString($ten) -replace '/', '\')) $ra -Force -ErrorAction Stop }
}
function DungApp {   # tắt Shopee Link Finder đang chạy từ thư mục cài (để chép đè file)
    Get-CimInstance Win32_Process -Filter "Name like 'python%.exe'" -ErrorAction SilentlyContinue |
        Where-Object { $_.CommandLine -and $_.CommandLine -like "*$dich*server.py*" } |
        ForEach-Object { Stop-Process -Id $_.ProcessId -Force -ErrorAction SilentlyContinue }
}

try {
    if (-not [Environment]::Is64BitOperatingSystem) { Loi 'Cần Windows 64-bit.' }
    Write-Host "Cài $TEN vào $dich" -ForegroundColor Green
    New-Item -ItemType Directory -Force $dich | Out-Null
    DungApp

    # ---- 1. code ----
    if ((Test-Path (Join-Path $tu 'server.py')) -and ((Resolve-Path $tu).Path.TrimEnd('\') -ne (Resolve-Path $dich).Path.TrimEnd('\'))) {
        Buoc 'Chép chương trình'
        Get-ChildItem $tu -Force | Where-Object { $_.Name -notin @('data', 'py', '__pycache__') } |
            Copy-Item -Destination $dich -Recurse -Force -ErrorAction Stop
    } elseif (-not (Test-Path (Join-Path $tu 'server.py'))) {
        Buoc 'Tải chương trình'
        $tam = Join-Path $env:TEMP ('slf-' + [guid]::NewGuid())
        New-Item -ItemType Directory $tam | Out-Null
        $info = if ($KHO -match '^https?://') { Invoke-RestMethod "$KHO/ban-moi.json?t=$([DateTimeOffset]::Now.ToUnixTimeSeconds())" -UseBasicParsing }
                else { Get-Content (Join-Path $KHO 'ban-moi.json') -Raw -Encoding UTF8 | ConvertFrom-Json }
        foreach ($f in $info.files) {
            if ($f.path -split '/' -contains '..') { Loi "Đường dẫn lạ: $($f.path)" }
            $ra = Join-Path $tam ($f.path -replace '/', '\')
            New-Item -ItemType Directory -Force (Split-Path $ra) | Out-Null
            Lay ('files/' + (($f.path -split '/' | ForEach-Object { [uri]::EscapeDataString($_) }) -join '/')) $ra
            if ((Get-FileHash $ra -Algorithm SHA256).Hash.ToLower() -ne $f.sha256) { Loi "File $($f.path) tải về bị lỗi, chạy lại bộ cài." }
        }
        Get-ChildItem $tam -Force | Copy-Item -Destination $dich -Recurse -Force -ErrorAction Stop
        Remove-Item $tam -Recurse -Force -ErrorAction SilentlyContinue
        Write-Host "   bản $($info.version)"
    }
    $pbFile = Join-Path $dich 'phien-ban.txt'   # bản biên dịch: số bản ở phien-ban.txt (server.py là stub)
    $ban = if (Test-Path $pbFile) { (Get-Content $pbFile -Raw).Trim() }
           else { [regex]::Match((Get-Content (Join-Path $dich 'server.py') -Raw -Encoding UTF8), "PHIEN_BAN = '([\d.]+)'").Groups[1].Value }

    # ---- 2. Python + thư viện ----
    $py = Join-Path $dich 'py'; $pyExe = Join-Path $py 'python.exe'
    if (-not (Test-Path $pyExe)) {
        Buoc 'Tải Python 3.11 (khoảng 11 MB)'
        $zip = Join-Path $env:TEMP 'slf-python.zip'
        Invoke-WebRequest $PY_URL -OutFile $zip -UseBasicParsing -ErrorAction Stop
        Expand-Archive $zip $py -Force -ErrorAction Stop
        Remove-Item $zip
        $pth = Join-Path $py 'python311._pth'
        (Get-Content $pth) -replace '^#\s*import site', 'import site' | Set-Content $pth -Encoding ascii -ErrorAction Stop
    } else { Buoc 'Python đã có' }
    & $pyExe -m pip --version *> $null
    if ($LASTEXITCODE -ne 0) {
        Buoc 'Cài pip'
        $gp = Join-Path $py 'get-pip.py'
        Invoke-WebRequest 'https://bootstrap.pypa.io/get-pip.py' -OutFile $gp -UseBasicParsing -ErrorAction Stop
        & $pyExe $gp --no-warn-script-location -q
        if ($LASTEXITCODE -ne 0) { Loi 'Cài pip không được (xem dòng lỗi phía trên).' }
    }
    Buoc 'Cài thư viện (lần đầu khoảng 100 MB, máy chậm mất vài phút)'
    & $pyExe -m pip install -q --disable-pip-version-check --no-warn-script-location -r (Join-Path $dich 'thu-vien.txt')
    if ($LASTEXITCODE -ne 0) { Loi 'Cài thư viện không được (mạng chập chờn?). Chạy lại bộ cài.' }
    & $pyExe -c "import numpy, PIL, playwright, httpx, cv2, yt_dlp" *> $null
    if ($LASTEXITCODE -ne 0) {
        Buoc 'Máy thiếu Microsoft Visual C++ Runtime: tải và cài (Windows có thể hỏi quyền, bấm Yes)'
        $vc = Join-Path $env:TEMP 'vc_redist.x64.exe'
        Invoke-WebRequest $VC_URL -OutFile $vc -UseBasicParsing -ErrorAction Stop
        Start-Process $vc -ArgumentList '/install', '/passive', '/norestart' -Wait
        & $pyExe -c "import numpy, PIL, playwright, httpx, cv2, yt_dlp; print('   thư viện OK')"
        if ($LASTEXITCODE -ne 0) { Loi 'Thư viện vẫn chưa chạy. Khởi động lại máy rồi chạy lại bộ cài.' }
    }
    (Get-FileHash (Join-Path $dich 'thu-vien.txt') -Algorithm SHA256).Hash | Set-Content (Join-Path $py 'thu-vien.sha256') -Encoding ascii

    $chrome = @("$env:ProgramFiles\Google\Chrome\Application\chrome.exe", "${env:ProgramFiles(x86)}\Google\Chrome\Application\chrome.exe", "$env:LOCALAPPDATA\Google\Chrome\Application\chrome.exe") | Where-Object { Test-Path $_ }
    if (-not $chrome) { Write-Host "`nLƯU Ý: máy chưa có Google Chrome — phần cào ảnh cần Chrome (https://www.google.com/chrome). Tìm link thì không cần." -ForegroundColor Yellow }

    # ---- 3. lối tắt, gỡ cài đặt, lịch 5h ----
    Buoc 'Tạo lối tắt Desktop + Start Menu'
    $ws = New-Object -ComObject WScript.Shell
    $icon = $(if (Test-Path (Join-Path $dich 'icon.ico')) { (Join-Path $dich 'icon.ico') + ',0' } else { "$env:SystemRoot\System32\imageres.dll,72" })   # logo riêng (1.0.7); thiếu thì icon Windows
    foreach ($thu in @([Environment]::GetFolderPath('Desktop'), [Environment]::GetFolderPath('Programs'))) {
        $tam = Join-Path $thu 'ShopeeLinkFinder-tam.lnk'   # WScript.Shell lưu tên lạ hay lỗi: lưu tạm rồi đổi tên
        $lnk = $ws.CreateShortcut($tam)
        $lnk.TargetPath = 'wscript.exe'
        $lnk.Arguments = '"' + (Join-Path $dich 'chay.vbs') + '"'   # chạy ẩn, không cửa sổ đen
        $lnk.WorkingDirectory = $dich
        $lnk.WindowStyle = 1
        $lnk.IconLocation = $icon
        $lnk.Save()
        Move-Item -Force -LiteralPath $tam -Destination (Join-Path $thu "$TEN.lnk")
    }
    $k = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\ShopeeLinkFinder'
    New-Item -Force $k | Out-Null
    $go = "powershell.exe -NoProfile -ExecutionPolicy Bypass -File `"$(Join-Path $dich 'go-cai-dat.ps1')`""
    @{ DisplayName = $TEN; DisplayVersion = $ban; Publisher = 'PeachyD'; InstallLocation = $dich; UninstallString = $go;
       DisplayIcon = $icon }.GetEnumerator() |
        ForEach-Object { New-ItemProperty $k -Name $_.Key -Value $_.Value -Force | Out-Null }
    New-ItemProperty $k -Name NoModify -Value 1 -PropertyType DWord -Force | Out-Null
    New-ItemProperty $k -Name NoRepair -Value 1 -PropertyType DWord -Force | Out-Null
    & $pyExe (Join-Path $dich 'server.py') --dat-lich *> $null   # lịch tự lấy ảnh 5h (mặc định bật, tắt trong app)

    if ($env:ATL_KHONG_LOI_TAT) {   # chỉ khi kiểm thử
        foreach ($thu in @([Environment]::GetFolderPath('Desktop'), [Environment]::GetFolderPath('Programs'))) { Remove-Item (Join-Path $thu "$TEN.lnk") -ErrorAction SilentlyContinue }
    }
    Write-Host "`nCÀI XONG bản $ban. Mở '$TEN' trên Desktop." -ForegroundColor Green
    if (-not $env:ATL_KHONG_MO) { Start-Process (Join-Path $dich 'MO WEB.bat') -WorkingDirectory $dich -WindowStyle Minimized }
} catch {
    Loi $_.Exception.Message
}
