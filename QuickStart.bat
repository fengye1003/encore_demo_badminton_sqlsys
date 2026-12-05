@echo off
setlocal EnableExtensions DisableDelayedExpansion

rem ============================================================
rem  QuickStart.bat  badminton court booking system bootstrap
rem
rem  With args:
rem    QuickStart.bat --host 127.0.0.1 --port 3306 --user root --password root
rem  Without args: interactive prompts
rem ============================================================

set "HOST="
set "PORT=3306"
set "DBUSER="
set "PASS="
set "MYSQL_BIN="
set "DOCKER_IMAGE=mysql:8.4"
set "SQL_DIR=%~dp0sql"
set "ORDER=01_tables.sql 02_config.sql 03_seed_data.sql 07_functions.sql 04_views.sql 05_procedures.sql 06_cursor_procedures.sql 08_triggers.sql 09_setup.sql 10_events.sql"

if "%~1"=="" goto parsed

:parse
if "%~1"=="" goto parsed
if /i "%~1"=="--host" goto arg_host
if /i "%~1"=="--port" goto arg_port
if /i "%~1"=="-P" goto arg_port
if /i "%~1"=="--user" goto arg_user
if /i "%~1"=="-u" goto arg_user
if /i "%~1"=="--username" goto arg_user
if /i "%~1"=="--password" goto arg_pass
if /i "%~1"=="--pass" goto arg_pass
if /i "%~1"=="-p" goto arg_pass
if /i "%~1"=="--mysql-bin" goto arg_bin
if /i "%~1"=="--docker-image" goto arg_image
if /i "%~1"=="--help" goto usage
if /i "%~1"=="-h" goto usage
echo Unknown option: %~1
goto usage

:arg_host
set "HOST=%~2"
shift
shift
goto parse

:arg_port
set "PORT=%~2"
shift
shift
goto parse

:arg_user
set "DBUSER=%~2"
shift
shift
goto parse

:arg_pass
set "PASS=%~2"
shift
shift
goto parse

:arg_bin
set "MYSQL_BIN=%~2"
shift
shift
goto parse

:arg_image
set "DOCKER_IMAGE=%~2"
shift
shift
goto parse

:parsed
if not defined HOST set /p HOST=Database host [127.0.0.1]: 
if not defined HOST set "HOST=127.0.0.1"

set "PORT_IN="
set /p PORT_IN=Database port [%PORT%]: 
if defined PORT_IN set "PORT=%PORT_IN%"

if not defined DBUSER set /p DBUSER=Admin user [root]: 
if not defined DBUSER set "DBUSER=root"

if not defined PASS set /p PASS=Admin password: 

if not exist "%SQL_DIR%" (
    echo ERROR: sql folder not found: %SQL_DIR%
    goto failed
)

set "MODE="
if defined MYSQL_BIN goto use_local

where mysql >nul 2>nul
if not errorlevel 1 goto use_local

where docker >nul 2>nul
if not errorlevel 1 goto use_docker

echo ERROR: neither mysql client nor docker is available.
echo Install a MySQL client, or install Docker and retry.
goto failed

:use_local
if not defined MYSQL_BIN set "MYSQL_BIN=mysql"
set "MODE=local"
goto client_ready

:use_docker
set "MODE=docker"
goto client_ready

:client_ready
set "CHOST=%HOST%"
if "%MODE%"=="docker" (
    if "%HOST%"=="127.0.0.1" set "CHOST=host.docker.internal"
    if /i "%HOST%"=="localhost" set "CHOST=host.docker.internal"
)

echo.
echo Target : %CHOST%:%PORT%
echo Account: %DBUSER%
if "%MODE%"=="docker" echo Client : docker image %DOCKER_IMAGE%
if "%MODE%"=="local" echo Client : %MYSQL_BIN%
echo.

for %%f in (%ORDER%) do (
    if not exist "%SQL_DIR%\%%f" (
        echo ERROR: missing script %SQL_DIR%\%%f
        goto failed
    )
)

set "MYSQL_PWD=%PASS%"

for %%f in (%ORDER%) do (
    echo [RUN] %%f
    call :run_one "%SQL_DIR%\%%f"
    if errorlevel 1 (
        echo [FAIL] %%f
        goto failed
    )
)

echo.
echo Verify:
set "VERIFY=SELECT CONCAT('tables=', (SELECT COUNT(*) FROM information_schema.tables WHERE table_schema='db_badminton_mgr' AND table_type='BASE TABLE'), ' views=', (SELECT COUNT(*) FROM information_schema.views WHERE table_schema='db_badminton_mgr'), ' procedures=', (SELECT COUNT(*) FROM information_schema.routines WHERE routine_schema='db_badminton_mgr' AND routine_type='PROCEDURE'), ' functions=', (SELECT COUNT(*) FROM information_schema.routines WHERE routine_schema='db_badminton_mgr' AND routine_type='FUNCTION'), ' triggers=', (SELECT COUNT(*) FROM information_schema.triggers WHERE trigger_schema='db_badminton_mgr'), ' events=', (SELECT COUNT(*) FROM information_schema.events WHERE event_schema='db_badminton_mgr'));"

if "%MODE%"=="docker" (
    docker run --rm -i -e MYSQL_PWD "%DOCKER_IMAGE%" mysql -h %CHOST% -P %PORT% -u %DBUSER% --default-character-set=utf8mb4 -N -e "%VERIFY%"
) else (
    "%MYSQL_BIN%" -h %CHOST% -P %PORT% -u %DBUSER% --default-character-set=utf8mb4 -N -e "%VERIFY%"
)

echo.
echo Done. Reset demo data with: CALL setup_reset_demo(@c, @m);
exit /b 0

:run_one
if "%MODE%"=="docker" (
    docker run --rm -i -e MYSQL_PWD "%DOCKER_IMAGE%" mysql -h %CHOST% -P %PORT% -u %DBUSER% --default-character-set=utf8mb4 < "%~1"
) else (
    "%MYSQL_BIN%" -h %CHOST% -P %PORT% -u %DBUSER% --default-character-set=utf8mb4 < "%~1"
)
exit /b %errorlevel%

:usage
echo.
echo QuickStart.bat - bootstrap db_badminton_mgr
echo.
echo   --host ^<addr^>          database host, default 127.0.0.1
echo   --port ^<port^>          database port, default 3306
echo   --user ^<name^>          admin user
echo   --password ^<pass^>      admin password
echo   --mysql-bin ^<path^>     mysql client path
echo   --docker-image ^<img^>   fallback image, default mysql:8.4
echo.
echo Run without options for interactive prompts.
exit /b 1

:failed
exit /b 1