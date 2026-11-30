@echo off
setlocal EnableDelayedExpansion
chcp 65001 >nul
title hw-collector v1.0 | Suporte N1 & Field Service

:: ----------------------------------------------------------------------------
:: Script:    hw-collector.bat
:: Descricao: Automacao de coleta de inventario e triagem tecnica (N1 / RAT)
:: Autor:     Gemerson Simoes (github.com/n1nh0zk)
:: Versao:    1.0.0
:: Licenca:   MIT
:: ----------------------------------------------------------------------------

for /f "tokens=2 delims==" %%I in ('wmic os get localdatetime /value 2^>nul') do set "DT=%%I"
set "TIMESTAMP=%DT:~6,2%/%DT:~4,2%/%DT:~0,4% %DT:~8,2%:%DT:~10,2%:%DT:~12,2%"
set "FILE_STAMP=%DT:~0,4%%DT:~4,2%%DT:~6,2%_%DT:~8,2%%DT:~10,2%"
set "REPORT_FILE=%~dp0RAT_Inventario_%COMPUTERNAME%_%FILE_STAMP%.txt"

call :PRINT_REPORT
echo.
set /p "SAVE_OPT=  [?] Salvar relatorio em .TXT na pasta atual? (S/N): "
if /i "%SAVE_OPT%"=="S" (
    call :PRINT_REPORT > "%REPORT_FILE%"
    echo   [OK] Salvo em: "%REPORT_FILE%"
)

echo.
echo   Pressione qualquer tecla para sair...
pause >nul
exit /b 0

:PRINT_REPORT
echo.
echo   HW-COLLECTOR v1.0  .  Suporte N1 ^& Field Service
echo   Data/Hora : %TIMESTAMP%
echo   Host      : %COMPUTERNAME%  ^|  Usuario: %USERNAME%
echo.
echo   [01] HARDWARE E ATIVO
for /f "tokens=2 delims==" %%A in ('wmic csproduct get vendor /value 2^>nul ^| find "="') do echo     Fabricante   : %%A
for /f "tokens=2 delims==" %%A in ('wmic csproduct get name /value 2^>nul ^| find "="') do echo     Modelo       : %%A
for /f "tokens=2 delims==" %%A in ('wmic bios get serialnumber /value 2^>nul ^| find "="') do echo     Serial BIOS  : %%A
for /f "tokens=2 delims==" %%A in ('wmic baseboard get product /value 2^>nul ^| find "="') do echo     Placa-Mae    : %%A
for /f "tokens=2 delims==" %%A in ('wmic cpu get name /value 2^>nul ^| find "="') do echo     Processador  : %%A
echo.
echo   [02] SISTEMA E MEMORIA
for /f "tokens=2 delims==" %%A in ('wmic os get caption /value 2^>nul ^| find "="') do echo     Sistema      : %%A
for /f "tokens=2 delims==" %%A in ('wmic os get osarchitecture /value 2^>nul ^| find "="') do echo     Arquitetura  : %%A
for /f "tokens=2 delims==" %%A in ('wmic os get lastbootuptime /value 2^>nul ^| find "="') do set "BOOT=%%A"
if defined BOOT echo     Ultimo Boot  : %BOOT:~6,2%/%BOOT:~4,2%/%BOOT:~0,4% %BOOT:~8,2%:%BOOT:~10,2%
for /f "tokens=2 delims=:" %%M in ('systeminfo 2^>nul ^| findstr /C:"Memória física total" /C:"Total Physical Memory"') do (
    for /f "tokens=* delims= " %%N in ("%%M") do echo     Memoria RAM  : %%N
)
echo.
echo   [03] ARMAZENAMENTO
for /f "tokens=1,2,3" %%D in ('wmic logicaldisk where "drivetype=3" get deviceid^,freespace^,size 2^>nul ^| findstr ":"') do (
    echo     Unidade %%D  /  Livre: %%E bytes  /  Total: %%F bytes
)
echo.
echo   [04] REDE E CONECTIVIDADE
for /f "tokens=*" %%I in ('ipconfig ^| findstr /i "Adaptador Adapter IPv4 Gateway"') do echo     %%I
echo     Ping (8.8.8.8):
for /f "tokens=*" %%P in ('ping -n 2 -w 1000 8.8.8.8 ^| findstr /i "TTL= Esgotado Falha"') do echo       %%P
echo.
goto :eof
