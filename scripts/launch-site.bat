@echo off
REM ----------------------------------------------------------
REM launch-site.bat — starts the Islamic Encyclopedia locally
REM
REM Usage:
REM   double-click, or from cmd/bash:
REM       .\scripts\launch-site.bat           (default 1313 port)
REM       .\scripts\launch-site.bat 4000      (custom port)
REM       .\scripts\launch-site.bat --build   (render once + exit, no server)
REM       .\scripts\launch-site.bat --bust    (clear cache + serve)
REM
REM What it does:
REM   1) cd into the project root
REM   2) Adds the project's .tools\hugo to PATH so `hugo` works
REM   3) Runs `hugo server` (with --noHTTPCache, --disableFastRender)
REM   4) Opens http://localhost:1313/ in your default browser
REM ----------------------------------------------------------

setlocal EnableDelayedExpansion

REM ----- resolve project root from this script's location -----
set "SCRIPT_DIR=%~dp0"
pushd "%SCRIPT_DIR%\.."  >nul
set "PROJECT_ROOT=%CD%"
popd >nul

set "HUGO_BIN=%PROJECT_ROOT%\.tools\hugo\hugo.exe"
if not exist "%HUGO_BIN%" (
    echo [launch-site] Hugo binary not found at %HUGO_BIN%
    echo [launch-site] See docs\TODO.md P0 Step 1 if missing.
    exit /b 1
)

REM ----- defaults -----
set "PORT=1313"
set "MODE=server"
set "CLEAN_CACHE=0"

REM ----- argument parsing -----
:argparse
if "%~1"=="" goto args_done
if /I "%~1"=="--build"   set "MODE=build" & shift & goto argparse
if /I "%~1"=="--serve"   set "MODE=server" & shift & goto argparse
if /I "%~1"=="--bust"    set "CLEAN_CACHE=1" & shift & goto argparse
if /I "%~1"=="--clean"   set "MODE=clean" & shift & goto argparse
if /I "%~1"=="--help"    goto :show_help
if /I "%~1"=="-h"        goto :show_help
REM first positional = port
set "PORT=%~1"
shift
goto argparse

:args_done
REM ----- run -----
cd /d "%PROJECT_ROOT%"
echo [launch-site] Project root: %PROJECT_ROOT%
echo [launch-site] Hugo binary : %HUGO_BIN%
echo [launch-site] Mode        : %MODE%   Port: %PORT%

if /I "%MODE%"=="clean" (
    echo [launch-site] Removing public\ and resources\_gen\
    if exist public     rmdir /s /q public
    if exist "resources\_gen" rmdir /s /q "resources\_gen"
    echo [launch-site] Cleaned.
    exit /b 0
)

if %CLEAN_CACHE%==1 (
    if exist "resources\_gen" rmdir /s /q "resources\_gen"
)

if /I "%MODE%"=="build" (
    echo [launch-site] hugo --minify --printPathWarnings
    "%HUGO_BIN%" --minify --printPathWarnings || exit /b %errorlevel%
    echo [launch-site] Build done -> public\
    exit /b 0
)

REM default = server
echo [launch-site] hugo server --port %PORT% --noHTTPCache --disableFastRender --printPathWarnings
start "" http://localhost:%PORT%/
"%HUGO_BIN%" server --port %PORT% --noHTTPCache --disableFastRender --printPathWarnings
exit /b %errorlevel%

:show_help
echo.
echo launch-site.bat - launch the Islamic Encyclopedia locally
echo.
echo Usage:
echo     launch-site.bat                  serve on http://localhost:1313/
echo     launch-site.bat ^<port^>           serve on a custom port
echo     launch-site.bat --build          build once ^(--minify) and exit
echo     launch-site.bat --bust           clear cache then serve
echo     launch-site.bat --clean          remove public\ and resources\_gen\
echo     launch-site.bat --help           this help
echo.
exit /b 0
