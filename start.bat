@echo off
cd /d "%~dp0"

rem Порт 8080 часто занят другими программами (Apache/XAMPP, phpMyAdmin),
rem поэтому берём первый свободный порт из списка ниже.
set "PORT="
for %%P in (8081 8082 8083 8084 8085) do (
    if not defined PORT (
        netstat -ano | findstr /c:":%%P " | findstr /i "LISTENING" >nul || set "PORT=%%P"
    )
)

if not defined PORT (
    echo Не удалось найти свободный порт 8081-8085.
    echo Закройте лишние серверы или измените список портов в start.bat.
    pause
    exit /b 1
)

where py >nul 2>nul && set "PY=py"
if not defined PY (
    where python >nul 2>nul && set "PY=python"
)
if not defined PY (
    echo Python не найден. Установите Python 3 и запустите start.bat снова.
    echo Скачать: https://www.python.org/downloads/
    pause
    exit /b 1
)

set "URL=http://127.0.0.1:%PORT%/"

echo Запускаю локальный сервер: %URL%
echo Закройте окно сервера, чтобы остановить его.
echo.

start "Three.js local server" cmd /k "%PY% -m http.server %PORT% --bind 127.0.0.1"

rem Ждём, пока сервер начнёт отвечать, и только потом открываем браузер
for /L %%i in (1,1,30) do (
    curl -s -o nul --max-time 1 "%URL%" 2>nul && goto :open
    ping -n 2 127.0.0.1 >nul
)

echo Сервер не ответил за 30 секунд. Проверьте окно Three.js local server.
pause
exit /b 1

:open
start "" "%URL%"
