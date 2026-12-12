@echo off
chcp 65001 >nul
title Cai dat Shopee Link Finder
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0cai-dat.ps1"
echo.
pause
