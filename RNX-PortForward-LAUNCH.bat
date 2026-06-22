@echo off
:: Lanzador para RNX-PortForward-3074.ps1
:: Coloca este .bat en la misma carpeta que el .ps1

cd /d "%~dp0"
powershell -ExecutionPolicy Bypass -File "%~dp0RNX-PortForward-3074.ps1"
