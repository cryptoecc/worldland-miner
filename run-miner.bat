@echo off
title WorldLand Miner
color 0A

set "INSTALL_DIR=%~dp0"
set "WORLDLAND=%INSTALL_DIR%worldland.exe"
set "WALLET_FILE=%INSTALL_DIR%wallet-address.txt"

if not exist "%WALLET_FILE%" (
    echo  No wallet found. Running setup first...
    call "%INSTALL_DIR%setup.bat"
    goto :eof
)

set /p ADDR=<"%WALLET_FILE%"

tasklist /FI "IMAGENAME eq worldland.exe" 2>nul | findstr /I "worldland.exe" >nul
if not errorlevel 1 (
    echo.
    echo  WorldLand Miner is already running.
    echo  Wallet: %ADDR%
    echo.
    pause
    goto :eof
)

echo.
echo  Starting WorldLand Miner...
echo  Wallet: %ADDR%
echo.
set "BOOTNODES=enode://551bb6345ee3ffac9ea202f01043de80d1481bc56e717ce521452f98b26d6aa00a817518c33ceea8b0b07deef9752acae4fcd284599cfbba73d80e94ba8d0278@3.39.197.118:30303,enode://a8ddef19f8acd62e22e26f2a0b79afa8704a750fd415bfc0b5352a173ef392a9b043983296ee57862fe5091822584484b7ce2e8d7179280297a9d3e2236665e1@34.47.103.170:30303,enode://29edb4c62ce2d3f9f6adf403835a64311e1d28b355e10166c95677acb685a2a1673abc798dc0a3ac3d93f506c29810be706b33a7969a69f59e7f0c81144f7d42@34.22.66.127:30303,enode://89d5457f55c596253c8c5679ba3fa8b15109073cf9b25de0fb5630a1c8eaee8b3fecf0adfc79ba0f7cb8dd9c59706d33cc7688598e9c324b163b8494b781506d@18.141.201.245:30303,enode://4f83cbe244e3af619f1001e9190f45d7c251f5811a18ce6fd66be9dd5d6213e5977b7d69497b6fdef0181c87a6830198faef238d3510ce5187d6bd4bdaa8261a@13.200.114.1:30303,enode://21da5ff755a2413870ae4f81cc50fbc7d7dbaefe1d7ca76f8e365f3f214bfad02cd51d77e21759956ea8ea55156ee92ce60224b0fc763fa0412e68adc2e6dd49@13.209.255.10:30303"

start "WorldLandMiner" /min "%WORLDLAND%" --mine --miner.threads 1 --miner.etherbase %ADDR% --http --http.api eth,net,web3,personal,miner --allow-insecure-unlock --bootnodes %BOOTNODES%
echo  Mining started in minimized window.
echo.
pause
