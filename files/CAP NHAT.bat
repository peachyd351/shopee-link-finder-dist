@echo off
chcp 65001 >nul
title Cap nhat Shopee Link Finder
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0cap-nhat.ps1"
echo.
pause
