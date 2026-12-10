@echo off
title Engenharia de Saude - servidor local
cd /d "%~dp0"

start "" powershell -WindowStyle Hidden -NoProfile -ExecutionPolicy Bypass -File "%~dp0servidor.ps1"
timeout /t 2 >nul
start "" http://localhost:8765/

echo.
echo   Site local aberto em http://localhost:8765/
echo   Para encerrar o servidor, use "Parar servidor.bat".
echo.
timeout /t 5 >nul
