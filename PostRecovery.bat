@echo off
title Post-Recovery Checklist
set "SELF=%~f0"
set "DIR=%~dp0"
if "%DIR:~-1%"=="\" set "DIR=%DIR:~0,-1%"
net session >nul 2>&1
if %errorlevel%==0 goto run
echo Requesting Administrator permission...
powershell -NoProfile -Command "Start-Process -FilePath '%SELF%' -Verb RunAs"
exit /b

:run
cd /d "%SystemDrive%\"
powershell -NoProfile -ExecutionPolicy Bypass -File "%DIR%\PostRecovery.ps1" -FromBat
set "RC=%errorlevel%"
if "%RC%"=="10" goto restart
if "%RC%"=="41" goto delfiles
if "%RC%"=="42" goto delfolder
if "%RC%"=="51" goto delfiles_r
if "%RC%"=="52" goto delfolder_r
echo.
pause
exit /b

:restart
echo Restarting in 10 seconds...
shutdown /r /t 10
exit /b

:delfiles
(goto) 2>nul & del /f /q "%DIR%\PostRecovery.ps1" "%DIR%\README.md" "%SELF%" & powershell -NoProfile -Command "Clear-RecycleBin -Force -ErrorAction SilentlyContinue"

:delfolder
(goto) 2>nul & cd /d "%SystemDrive%\" & rd /s /q "%DIR%" & powershell -NoProfile -Command "Clear-RecycleBin -Force -ErrorAction SilentlyContinue"

:delfiles_r
(goto) 2>nul & del /f /q "%DIR%\PostRecovery.ps1" "%DIR%\README.md" "%SELF%" & powershell -NoProfile -Command "Clear-RecycleBin -Force -ErrorAction SilentlyContinue" & shutdown /r /t 10

:delfolder_r
(goto) 2>nul & cd /d "%SystemDrive%\" & rd /s /q "%DIR%" & powershell -NoProfile -Command "Clear-RecycleBin -Force -ErrorAction SilentlyContinue" & shutdown /r /t 10
