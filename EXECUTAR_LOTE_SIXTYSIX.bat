@echo off
chcp 65001 >nul
setlocal EnableDelayedExpansion
cd /d "%~dp0"
title USINA SIXTYSIX 4G - PAINEL DE EXECUCAO

:: Usa o Python da .venv automaticamente
if exist ".venv\Scripts\python.exe" (
    set "PY_CMD=.venv\Scripts\python.exe"
) else (
    where py >nul 2>&1
    if !errorlevel! equ 0 (
        set "PY_CMD=py -3"
    ) else (
        set "PY_CMD=python"
    )
)

set "USE_PROXY_4G=1"

:MENU
cls
echo ==================================================================
echo   USINA SIXTYSIX 4G - CRIACAO AUTOMATICA DE CONTAS E PONTES
echo   Dominios Catch-All: @sixpay.store / @entatlas.com.br (50/50)
echo   Receptor IMAP: alysontrx@gmail.com ^| Proxy: 4G Every Proxy (ADB)
echo ==================================================================
echo.
echo   [1] Criar X contas (voce escolhe a quantidade)
echo   [2] Rodar continuo ate parar (Ctrl+C para encerrar)
echo   [3] Testar conexao 4G + rotacionar IP agora
echo   [4] Ver dominios ativos e ultimas pontes criadas
echo   [0] Sair
echo.
set /p "OPCAO=Escolha uma opcao [1/2/3/4/0]: "

if "%OPCAO%"=="1" goto CRIAR_X
if "%OPCAO%"=="2" goto CONTINUO
if "%OPCAO%"=="3" goto TESTAR_4G
if "%OPCAO%"=="4" goto VER_STATUS
if "%OPCAO%"=="0" exit /b 0

echo.
echo Opcao invalida. Tente novamente.
timeout /t 2 >nul
goto MENU

:CRIAR_X
echo.
set /p "QTD=Quantas contas deseja criar? (ex: 5): "
if "%QTD%"=="" goto MENU
echo.
echo Iniciando criacao de %QTD% conta(s) com rotacao de IP e dominio...
echo ==================================================================
"%PY_CMD%" -u fluxo_lote_sixtysix.py %QTD%
echo.
echo ==================================================================
echo Lote finalizado! Pressione qualquer tecla para voltar ao menu...
pause >nul
goto MENU

:CONTINUO
echo.
echo Iniciando modo continuo 24/7 (pressione Ctrl+C a qualquer momento para parar)...
echo ==================================================================
"%PY_CMD%" -u fluxo_lote_sixtysix.py 0
echo.
echo ==================================================================
echo Execucao encerrada! Pressione qualquer tecla para voltar ao menu...
pause >nul
goto MENU

:TESTAR_4G
echo.
echo Testando Proxy 4G (Every Proxy + ADB) e rotacionando IP...
"%PY_CMD%" -c "import logging; logging.basicConfig(level=logging.INFO, format='%%(message)s'); from core.proxy_4g import garantir_adb_forward, obter_ip_atual, rotacionar_ip_4g; garantir_adb_forward(); obter_ip_atual(); rotacionar_ip_4g()"
echo.
pause
goto MENU

:VER_STATUS
echo.
echo --- Dominios ativos (config\dominios_catchall.txt) ---
for /f "usebackq tokens=* delims=" %%L in ("config\dominios_catchall.txt") do (
    set "LINE=%%L"
    if not "!LINE:~0,1!"=="#" echo   * !LINE!
)
echo.
echo --- Ultimas contas criadas (accounts\contas_criadas.txt) ---
if exist "accounts\contas_criadas.txt" (
    powershell -NoProfile -Command "Get-Content 'accounts\contas_criadas.txt' -Tail 8"
) else (
    echo   Nenhuma conta registrada ainda neste arquivo.
)
echo.
pause
goto MENU
