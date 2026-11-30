@echo off
setlocal EnableDelayedExpansion
chcp 65001 >nul
title HW-COLLECTOR v1.0 | Suporte N1 & Field Service

:: ============================================================================
:: Script:      hw-collector.bat
:: Descricao:   Inventário de Ativos de TI, SO e rede para N1
:: Autor:       Gemerson Simoes (github.com/n1nh0zk)
:: Versao:      1.0.0
:: Licenca:     MIT
:: ============================================================================

for /f "tokens=2 delims==" %%I in ('wmic os get localdatetime /value 2^>nul') do set "DT=%%I"
set "TIMESTAMP=%DT:~6,2%/%DT:~4,2%/%DT:~0,4% %DT:~8,2%:%DT:~10,2%:%DT:~12,2%"
set "FILE_STAMP=%DT:~0,4%%DT:~4,2%%DT:~6,2%_%DT:~8,2%%DT:~10,2%"
set "REPORT_FILE=%~dp0RAT_Inventario_%COMPUTERNAME%_%FILE_STAMP%.txt"

call :PRINT_REPORT
echo.
set /p "SAVE_OPT=[?] Deseja salvar este relatorio em arquivo .TXT na pasta atual? (S/N): "
if /i "%SAVE_OPT%"=="S" (
    call :PRINT_REPORT > "%REPORT_FILE%"
    echo [OK] Relatorio salvo em: "%REPORT_FILE%"
)

echo.
echo Pressione qualquer tecla para encerrar...
pause >nul
exit /b 0

:PRINT_REPORT
echo ============================================================================
echo   HW-COLLECTOR v1.0 - INVENTARIO E TRIAGEM TECNICA (SUPORTE N1)
echo ============================================================================
echo   Data/Hora : %TIMESTAMP%
echo   Hostname  : %COMPUTERNAME%
echo   Usuario   : %USERNAME%
echo ============================================================================
echo.
echo [1] HARDWARE E IDENTIFICACAO DO ATIVO
echo ----------------------------------------------------------------------------
for /f "tokens=2 delims==" %%A in ('wmic csproduct get vendor /value 2^>nul ^| find "="') do echo   Fabricante      : %%A
for /f "tokens=2 delims==" %%A in ('wmic csproduct get name /value 2^>nul ^| find "="') do echo   Modelo          : %%A
for /f "tokens=2 delims==" %%A in ('wmic bios get serialnumber /value 2^>nul ^| find "="') do echo   Serial (BIOS)   : %%A
for /f "tokens=2 delims==" %%A in ('wmic baseboard get product /value 2^>nul ^| find "="') do echo   Placa-Mae       : %%A
for /f "tokens=2 delims==" %%A in ('wmic cpu get name /value 2^>nul ^| find "="') do echo   Processador     : %%A
echo.
echo [2] SISTEMA OPERACIONAL E MEMORIA
echo ----------------------------------------------------------------------------
for /f "tokens=2 delims==" %%A in ('wmic os get caption /value 2^>nul ^| find "="') do echo   Sistema         : %%A
for /f "tokens=2 delims==" %%A in ('wmic os get osarchitecture /value 2^>nul ^| find "="') do echo   Arquitetura     : %%A
for /f "tokens=2 delims==" %%A in ('wmic os get lastbootuptime /value 2^>nul ^| find "="') do set "BOOT=%%A"
if defined BOOT echo   Ultimo Boot     : %BOOT:~6,2%/%BOOT:~4,2%/%BOOT:~0,4% %BOOT:~8,2%:%BOOT:~10,2%
systeminfo 2>nul | findstr /C:"Memória física total" /C:"Total Physical Memory"
echo.
echo [3] ARMAZENAMENTO LOCAL (UNIDADES FIXAS)
echo ----------------------------------------------------------------------------
for /f "tokens=1,2,3" %%D in ('wmic logicaldisk where "drivetype=3" get deviceid^,freespace^,size 2^>
