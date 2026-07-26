@echo off
REM ============================================================================
REM start-server.bat
REM
REM Purpose : Slim entry point that starts the Hugo dev server. Same as
REM           launch-site.bat default but a separate script so users can have
REM           both a legacy/general launcher and a dedicated "start" launcher.
REM
REM Behavior:
REM   - Self-discovers project root by climbing up from %~dp0 until it finds
REM     hugo.toml (so this script works regardless of where it is invoked).
REM   - Adds .tools\hugo to PATH so the bundled Hugo binary is used. Honors an
REM     existing PATH first, but only missing-machine case falls through.
REM   - Runs `hugo server --bind 0.0.0.0 --port <port>` plus --noHTTPCache and
REM     --disableFastRender to keep dev iteration cheap.
REM   - Never returns on its own: it stays in the foreground blocking on the
REM     `hugo server` process. Ctrl+C cleanly terminates Hugo because Windows
REM     propagates SIGINT via console cancellation (Hugo traps it).
REM   - --help prints usage and exits 0.
REM
REM Usage:
REM       scripts\start-server.bat                serve on :1313
REM       scripts\start-server.bat 4000            serve on a custom port
REM       scripts\start-server.bat --no-bind       skip --bind 0.0.0.0 (localhost only)
REM       scripts\start-server.bat --help          show this usage and exit
REM ============================================================================

setlocal EnableDelayedExpansion

REM ---------------------------------------------------------------------------
REM :usage — printed when --help/-h is passed or invalid args are detected.
REM ---------------------------------------------------------------------------
:usage
echo.
echo start-server.bat - start the Hugo dev server for the Islamic Encyclopedia
echo.
echo Usage:
echo     start-server.bat                   serve on http://localhost:1313/
echo     start-server.bat ^<port^>            serve on a custom port (1..65535)
echo     start-server.bat --no-bind         skip the --bind 0.0.0.0 (loopback only)
echo     start-server.bat --help            show this help and exit
echo.
echo Output:
echo     Server URL : http://localhost:^<port^>/
echo     Networking : 0.0.0.0:^<port^> (LAN accessible) unless --no-bind
echo.
echo Issues stopping?
echo     Press Ctrl+C - Hugo traps it and shuts down cleanly.
echo.
exit /b 0

REM ---------------------------------------------------------------------------
REM Discover project root by walking upward from %~dp0 until hugo.toml is found.
REM ---------------------------------------------------------------------------
set "SCRIPT_DIR=%~dp0"
set "PROJECT_ROOT="
set "PROBE=%SCRIPT_DIR%"

:find_root
if "%PROBE%"=="%PROBE:~0,3%" goto :root_not_found
if exist "%PROBE%hugo.toml" (
    set "PROJECT_ROOT=%PROBE%"
    goto :root_found
)
set "PROBE=%PROBE:~0,-1%"
if "%PROBE:~-1%"=="\" set "PROBE=%PROBE:~0,-1%"
if "%PROBE:~-1%"==":" goto :root_not_found
goto :find_root

:root_not_found
echo [start-server] Could not locate hugo.toml above %SCRIPT_DIR%
echo [start-server] This script must live inside the project tree.
exit /b 2

:root_found
echo [start-server] Project root: %PROJECT_ROOT%

REM ---------------------------------------------------------------------------
REM Defaults + argument parsing
REM ---------------------------------------------------------------------------
set "PORT=1313"
set "BIND=0.0.0.0"

:argparse
if "%~1"=="" goto :args_done
if /I "%~1"=="--help"    goto :usage
if /I "%~1"=="-h"        goto :usage
if /I "%~1"=="--no-bind" (
    set "BIND="
    shift
    goto :argparse
)
REM first positional = port
set "PORT=%~1"
shift
goto :argparse

:args_done
REM basic port sanity
set "TMP=0%PORT%"
if "%TMP:~1%"=="" (
    echo [start-server] invalid port: %PORT%
    goto :usage
)
if %PORT% LSS 1 (
    echo [start-server] port must be ^>= 1, got %PORT%
    goto :usage
)
if %PORT% GTR 65535 (
    echo [start-server] port must be ^<= 65535, got %PORT%
    goto :usage
)

REM ---------------------------------------------------------------------------
REM Locate Hugo. Prefer the bundled .tools\hugo, fall back to PATH if missing.
REM ---------------------------------------------------------------------------
set "HUGO_BIN=%PROJECT_ROOT%\.tools\hugo\hugo.exe"
if not exist "%HUGO_BIN%" (
    echo [start-server] Bundled Hugo not found at %HUGO_BIN%.
    where hugo >nul 2>nul
    if errorlevel 1 (
        echo [start-server] No hugo on PATH either. Install with:
        echo [start-server]     winget install Hugo.Hugo.Extended
        exit /b 1
    )
    echo [start-server] Using hugo from PATH.
    set "HUGO_CMD=hugo"
) else (
    echo [start-server] Using bundled Hugo: %HUGO_BIN%
    REM Append the bundled bin to PATH so any helpers Hugo invokes resolve.
    set "PATH=%PROJECT_ROOT%\.tools\hugo;%PATH%"
    set "HUGO_CMD=%HUGO_BIN%"
)

REM ---------------------------------------------------------------------------
REM Print where output goes and run the server (foreground, this never exits
REM until the user cancels).
REM ---------------------------------------------------------------------------
echo [start-server] Serving: http://localhost:%PORT%/
if defined BIND (
    echo [start-server] Listening: 0.0.0.0:%PORT%   (LAN devices can reach)
    "%HUGO_CMD%" server --bind %BIND% --port %PORT% --noHTTPCache --disableFastRender --printPathWarnings
) else (
    echo [start-server] Listening: 127.0.0.1:%PORT%  (loopback only)
    "%HUGO_CMD%" server --port %PORT% --noHTTPCache --disableFastRender --printPathWarnings
)

set "RC=%errorlevel%"
if not "%RC%"=="0" (
    echo [start-server] hugo server exited with code %RC%
    echo [start-server] Press any key to close this window...
    pause >nul
)
exit /b %RC%
