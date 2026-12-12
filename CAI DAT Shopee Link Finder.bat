@echo off
chcp 65001 >nul
title Cai dat Shopee Link Finder
echo Dang tai bo cai Shopee Link Finder...
set "T=%TEMP%\slf-cai-dat.ps1"
powershell -NoProfile -ExecutionPolicy Bypass -Command "[Net.ServicePointManager]::SecurityProtocol='Tls12'; Invoke-WebRequest 'https://raw.githubusercontent.com/peachyd351/shopee-link-finder-dist/main/files/cai-dat.ps1' -OutFile $env:T -UseBasicParsing"
if errorlevel 1 (echo Khong tai duoc bo cai - kiem tra mang roi bam lai. & pause & exit /b 1)
powershell -NoProfile -ExecutionPolicy Bypass -File "%T%" -Nguon "%TEMP%"
echo.
pause
