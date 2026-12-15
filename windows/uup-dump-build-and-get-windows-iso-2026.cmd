@echo off
rem Lanzador Windows para About (delega en el .ps1 de esta carpeta)
setlocal
powershell -ExecutionPolicy Bypass -File "%~dp0uup-dump-build-and-get-windows-iso-2026.ps1" %*
exit /b %ERRORLEVEL%
