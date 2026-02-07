@echo off
title WorldLand Status
set "WL=%~dp0worldland.exe"
set "WF=%~dp0wallet-address.txt"
if exist "%WF%" set /p ADDR=<"%WF%"
tasklist /FI "IMAGENAME eq worldland.exe" 2>nul | findstr /I "worldland.exe" >nul
if errorlevel 1 (
    echo.
    echo  worldland.exe is NOT running.
    echo  Use run-miner.bat to start.
    echo.
    pause
    goto :eof
)
echo.
echo  Querying WorldLand node...
echo  Wallet: %ADDR%
echo.
"%WL%" attach http://localhost:8545 --exec "var m=eth.mining;var h=eth.hashrate;var b=eth.blockNumber;var p=net.peerCount;console.log('Mining:   '+(m?'YES':'NO'));console.log('Hashrate: '+h+' H/s');console.log('Block:    #'+b);console.log('Peers:    '+p)"
echo.
pause
