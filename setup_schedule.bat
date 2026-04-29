@echo off
chcp 65001 > nul
echo ================================================
echo   ARMETEO - Task Scheduler орнату
echo   Уакыт: 08:10 / 11:10 / 14:10 / 17:10
echo          20:10 / 23:10 / 02:10 / 05:10
echo ================================================
echo.

REM AutoHotkey exe жолын анықтау
set AHK_EXE=%~dp0AutoHotkey.exe
if not exist "%AHK_EXE%" (
    echo ҚАТЕ: AutoHotkey.exe табылмады!
    echo.
    echo 1. Осы сайтқа кіріңіз: https://www.autohotkey.com/download/ahk-v1.zip
    echo 2. Жүктеп алып, AutoHotkey.exe файлын осы қалтаға қойыңыз:
    echo    %~dp0
    echo.
    pause
    exit /b 1
)

set SCRIPT=%~dp0armeteo_send.ahk

echo Ескі тапсырмаларды жою...
for %%H in (08 11 14 17 20 23 02 05) do (
    schtasks /delete /tn "ARMETEO_Send_%%H" /f > nul 2>&1
)

echo Жаңа тапсырмалар жасалуда (+10 минут)...

for %%H in (08 11 14 17 20 23 02 05) do (
    schtasks /create /tn "ARMETEO_Send_%%H" /tr "\"%AHK_EXE%\" \"%SCRIPT%\"" /sc daily /st %%H:50 /f > nul
    if errorlevel 1 (
        echo ҚАТЕ: %%H:10 тапсырмасын жасау сатсіз аякталды
    ) else (
        echo OK: %%H:10 тапсырмасы жасалды
    )
)

echo.
echo ================================================
echo   Барлык тапсырмалар жасалды!
echo   Кесте: 08:10 / 11:10 / 14:10 / 17:10
echo          20:10 / 23:10 / 02:10 / 05:10
echo ================================================
echo.
echo МАҢЫЗДЫ:
echo  - Скрипт іске косылар алдында Mozilla Firefox
echo    ашылып, хат дайындалып тұруы керек!
echo  - Компьютер ұйқы режимінде болмауы керек!
echo.
pause
