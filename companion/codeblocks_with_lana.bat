@echo off
rem Starts Code::Blocks together with the Lana companion window.
rem If Code::Blocks is installed elsewhere, change the path on the last line.
start "" powershell -NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File "%~dp0lana_companion.ps1"
start "" "C:\Program Files\CodeBlocks\codeblocks.exe"
