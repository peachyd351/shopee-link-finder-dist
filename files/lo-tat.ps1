# Doi bieu tuong loi tat Desktop + Start Menu sang icon.ico (may cai tu ban cu dung icon Windows).
# server.py goi an moi lan mo tool; chi sua loi tat tro vao dung thu muc nay, da dung roi thi thoi.
$ErrorActionPreference = 'SilentlyContinue'
$goc = $PSScriptRoot
$ico = Join-Path $goc 'icon.ico'
if (-not (Test-Path $ico)) { exit 0 }
$muon = "$ico,0"
$doi = $false
$ws = New-Object -ComObject WScript.Shell
foreach ($thu in @([Environment]::GetFolderPath('Desktop'), [Environment]::GetFolderPath('Programs'))) {
    $p = Join-Path $thu 'Shopee Link Finder.lnk'
    if (-not (Test-Path -LiteralPath $p)) { continue }
    $l = $ws.CreateShortcut($p)
    if ($l.Arguments -notlike "*$goc\chay.vbs*") { continue }   # loi tat cua ban cai khac: bo qua
    if ($l.IconLocation -eq $muon) { continue }
    $l.IconLocation = $muon
    $l.Save()
    $doi = $true
}
$k = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\ShopeeLinkFinder'
$cai = (Get-ItemProperty $k).InstallLocation
if ($cai -and ($cai.TrimEnd('\') -eq $goc.TrimEnd('\')) -and (Get-ItemProperty $k).DisplayIcon -ne $muon) {
    Set-ItemProperty $k -Name DisplayIcon -Value $muon
}
if ($doi) { & "$env:SystemRoot\System32\ie4uinit.exe" -show }   # lam moi bo dem icon de Desktop hien ngay
