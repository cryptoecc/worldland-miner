@echo off
title WorldLand Stop
taskkill /IM worldland.exe /F >nul 2>&1
if %errorlevel% equ 0 (
    echo  WorldLand Miner stopped.
) else (
    echo  WorldLand Miner is not running.
)
pause
