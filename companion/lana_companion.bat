@echo off
rem Starts the companion window without a console. Edit the path if your projects live elsewhere.
start "" powershell -NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File "%~dp0lana_companion.ps1"
