@echo off
setlocal EnableExtensions
title Mewtwo Cosmic Chowder - Brawl Online FULL Installer

cd /d "%~dp0"
set "PS1=%~dp0scripts\install_brawl_online_sd.ps1"

if not exist "%PS1%" (
    echo [ERROR] Could not find scripts\install_brawl_online_sd.ps1.
    echo Make sure you extracted the FULL repository ZIP before running this file.
    echo.
    pause
    exit /b 1
)

:menu
cls
echo ====================================================================
echo   Mewtwo Cosmic Chowder - Brawl Online FULL Installer (sd.raw)
echo ====================================================================
echo.
echo   Before continuing, close Brawl Online / WiiCompiled / Dolphin.
echo   Original files are backed up automatically on the first run.
echo.
echo   [1] Install ALL 3 Full skins
echo       Event Horizon (04), Pink Stardust (05), Deep Space (replaces 03)
echo.
echo   [2] Install Event Horizon (04) + Pink Stardust (05) only
echo       Keeps slot 03 untouched
echo.
echo   [3] Restore original Brawl Online files
echo.
echo   [0] Exit
echo.
set "CHOICE="
set /p "CHOICE=Enter a number (0-3) and press Enter: "

if "%CHOICE%"=="1" set "MODE=All3" & goto run
if "%CHOICE%"=="2" set "MODE=EH_PS" & goto run
if "%CHOICE%"=="3" set "MODE=Restore" & goto run
if "%CHOICE%"=="0" exit /b 0

echo.
echo Invalid choice. Please enter 0, 1, 2, or 3.
timeout /t 2 >nul
goto menu

:run
echo.
echo Running installer in mode: %MODE% ...
echo.
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%PS1%" -Mode %MODE%
set "RC=%ERRORLEVEL%"
echo.
if "%RC%"=="0" (
    echo ====================================================================
    echo   Finished! You can now launch Brawl Online.
    echo ====================================================================
) else (
    echo ====================================================================
    echo   Installer stopped with error code %RC%. See the message above.
    echo   Tip: if ImDisk is missing or reports access denied, install
    echo   ImDisk Toolkit or right-click this .bat -> Run as administrator.
    echo ====================================================================
)
echo.
pause
exit /b %RC%
