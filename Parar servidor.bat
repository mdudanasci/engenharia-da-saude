@echo off
cd /d "%~dp0"

if not exist ".servidor.pid" (
  echo Nenhum servidor registrado. Se ele estiver aberto em outra janela, feche-a.
  timeout /t 3 >nul
  exit /b
)

set /p SERVER_PID=<.servidor.pid
taskkill /PID %SERVER_PID% /F >nul 2>&1
del ".servidor.pid" >nul 2>&1
echo Servidor encerrado.
timeout /t 2 >nul
