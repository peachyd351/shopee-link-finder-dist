@echo off
chcp 65001 >nul
title Shopee Link Finder
rem Moi viec (tu cap nhat khi mo, chay server) nam trong chay.ps1: file .bat bi ghi de khi dang chay se loi.
rem Nhan :chay giu lai cho ban cu (1.0.3) cap nhat xong "goto chay" van tim thay.
:chay
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0chay.ps1"
