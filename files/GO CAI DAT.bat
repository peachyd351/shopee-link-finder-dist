@echo off
chcp 65001 >nul
title Go cai dat Shopee Link Finder
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0go-cai-dat.ps1"
