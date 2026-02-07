@echo off
title WorldLand Setup
color 0A

set "INSTALL_DIR=%~dp0"
set "WORLDLAND=%INSTALL_DIR%worldland.exe"
set "PASSWORD_FILE=%INSTALL_DIR%password.txt"
set "WALLET_FILE=%INSTALL_DIR%wallet-address.txt"
set "LOG=%INSTALL_DIR%debug.log"

echo.
echo  WorldLand 1.1.3 - Miner Setup
echo.
echo [START] %date% %time% > "%LOG%"

:: ---- Check binary ----
echo  [1/4] Checking worldland.exe...
if not exist "%WORLDLAND%" (
    echo  ERROR: worldland.exe not found
    echo [ERROR] binary not found >> "%LOG%"
    pause
    goto :eof
)
echo  OK
echo [1] OK >> "%LOG%"
echo.

:: ---- Check existing wallet ----
if exist "%WALLET_FILE%" (
    set /p ADDR=<"%WALLET_FILE%"
    echo  Wallet exists, skipping to mining...
    echo [2] wallet exists >> "%LOG%"
    goto mining
)

:: ---- Wallet choice ----
echo  [2/4] Wallet setup
echo.
echo  1 = Create NEW wallet
echo  2 = Use EXISTING wallet
echo.
set /p CH=Choice: 
echo [2] choice=%CH% >> "%LOG%"

if "%CH%"=="2" goto input_wallet
goto create_wallet

:input_wallet
echo.
echo  Enter your wallet address (0x...):
set /p ADDR="> "
echo.
if not defined ADDR goto create_wallet
if "%ADDR%"=="0x" goto create_wallet
echo %ADDR%>"%WALLET_FILE%"
echo  Wallet saved: %ADDR%
echo [2] user addr=%ADDR% >> "%LOG%"
echo.
goto show_wallet

:create_wallet
echo.
echo  [3/4] Creating wallet...
echo.

:: Generate password
if not exist "%PASSWORD_FILE%" (
    echo PW%RANDOM%%RANDOM%>"%PASSWORD_FILE%"
)

echo  Running worldland.exe account new...
echo [3] account new >> "%LOG%"
"%WORLDLAND%" account new --password "%PASSWORD_FILE%"
echo [3] done >> "%LOG%"

echo.
echo  Getting wallet address...
echo [3] account list >> "%LOG%"
"%WORLDLAND%" account list > "%INSTALL_DIR%_acct.txt" 2>&1
if exist "%INSTALL_DIR%_acct.txt" type "%INSTALL_DIR%_acct.txt"

for /f "tokens=2 delims={}" %%a in ('type "%INSTALL_DIR%_acct.txt" 2^>nul') do (
    if not defined ADDR set "ADDR=0x%%a"
)
if exist "%INSTALL_DIR%_acct.txt" del "%INSTALL_DIR%_acct.txt"

if not defined ADDR (
    echo  ERROR: No wallet address found
    echo [ERROR] no addr >> "%LOG%"
    pause
    goto :eof
)

echo %ADDR%>"%WALLET_FILE%"
echo [3] addr=%ADDR% >> "%LOG%"

:show_wallet
echo.
echo  ========================================
echo  YOUR WALLET: %ADDR%
echo  Save this address!
echo  ========================================
echo.

:mining
if not defined ADDR set /p ADDR=<"%WALLET_FILE%"
echo [4] mining >> "%LOG%"

echo  [4/4] Starting mining...
taskkill /IM worldland.exe /F >nul 2>&1
echo  Waiting 3 seconds...
timeout /t 3 /nobreak >nul

echo  Launching worldland.exe...
echo [4] launch >> "%LOG%"
start "WorldLandMiner" /min "%WORLDLAND%" --mine --miner.threads 1 --miner.etherbase %ADDR% --http --http.api eth,net,web3,personal,miner --allow-insecure-unlock

timeout /t 5 /nobreak >nul
tasklist /FI "IMAGENAME eq worldland.exe" 2>nul | findstr /I "worldland.exe" >nul
if errorlevel 1 (
    echo  [!] worldland.exe may not have started
    echo [4] NOT running >> "%LOG%"
) else (
    echo  [OK] Mining is RUNNING!
    echo [4] running >> "%LOG%"
)

echo.
echo  DONE! Wallet: %ADDR%
echo [DONE] %date% %time% >> "%LOG%"
echo.
pause
goto :eof
