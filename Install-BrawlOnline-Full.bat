@echo off
setlocal EnableExtensions
title Project+ & Brawl Online Custom Skins - Installer (sd.raw)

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
echo   Project+ ^& Brawl Online - Custom Skins Installer (sd.raw)
echo ====================================================================
echo.
echo   Before continuing, close Brawl Online / WiiCompiled / Dolphin.
echo   Original files are backed up automatically on the first run.
echo.
echo   [1] Install ALL 4 Mewtwo skins (Recommended)
echo       Rainbow Rare GX (21 + HD), Event Horizon (04),
echo       Pink Stardust (05), Deep Space (replaces 03)
echo.
echo   [2] Install Rainbow Rare GX (21) only
echo       Standalone + Wii ^& HD portraits (keeps all other slots intact)
echo.
echo   [3] Install Cosmic Chowder Trio only
echo       Event Horizon (04), Pink Stardust (05), Deep Space (replaces 03)
echo.
echo   [4] Install Event Horizon (04) + Pink Stardust (05) only
echo       Keeps slots 03 and 21 untouched
echo.
echo   [5] Restore original Brawl Online files (+ remove HD overrides)
echo.
echo   [0] Exit
echo.
set "CHOICE="
set /p "CHOICE=Enter a number (0-5) and press Enter: "

if "%CHOICE%"=="1" set "MODE=All4" & goto run
if "%CHOICE%"=="2" set "MODE=RainbowGX" & goto run
if "%CHOICE%"=="3" set "MODE=All3" & goto run
if "%CHOICE%"=="4" set "MODE=EH_PS" & goto run
if "%CHOICE%"=="5" set "MODE=Restore" & goto run
if "%CHOICE%"=="0" exit /b 0

echo.
echo Invalid choice. Please enter 0-5.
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
