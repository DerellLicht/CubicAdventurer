@echo off
rem Convenience launcher for fetch.ps1, for cmd.exe users.
rem Usage: Components\tb2k\fetch.cmd [-Destination DIR]
setlocal
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0fetch.ps1" %*
exit /b %errorlevel%
