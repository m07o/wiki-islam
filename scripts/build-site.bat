@echo off
REM ============================================================================
REM build-site.bat
REM
REM Purpose : Render the site to ./public/ with --minify + garbage collection,
REM           print where output went, and show the size + first-level tree of
REM           ./public/ for a quick smoke confirmation.
REM
REM Behavior:
REM   - Self-discovers project root.
REM   - Locates bundled Hugo (.tools\hugo\hugo.exe); if missing, prints a
REM     friendly message and exits 1.
REM   - Runs:    hugo --minify --gc
REM            + --printPathWarnings so any path errors surface.
REM            + --printMemoryUsage for free at the end.
REM   - After a successful build:
REM       * Du size of public/ summarized by PowerShell (one line).
REM       * First-level tree of public/ (top dirs + files).
REM
REM Usage:
REM       scripts\build-site.bat                standard build
REM       scripts\build-site.bat --no-minify    skip --minify (faster, larger)
REM       scripts\build-site.bat --help         show this help and exit
REM ============================================================================

setlocal EnableDelayedExpansion

:usage
echo.
echo build-site.bat - render the Islamic Encyclopedia into ./public/
echo.
echo Usage:
echo     build-site.bat                standard Hugo build (--minify --gc)
echo     build-site.bat --no-minify    skip minification (faster on iter dev)
echo     build-site.bat --help         show this help and exit
echo.
echo Output goes to: ^<project_root^>\public\
echo.
exit /b 0

REM ---------------------------------------------------------------------------
REM Discover project root.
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
echo [build-site] Could not locate hugo.toml above %SCRIPT_DIR%
exit /b 2

:root_found

REM ---------------------------------------------------------------------------
REM Argument parsing.
REM ---------------------------------------------------------------------------
set "MINIFY=--minify"
set "ARGS="

:argparse
if "%~1"=="" goto :args_done
if /I "%~1"=="--help"     goto :usage
if /I "%~1"=="-h"         goto :usage
if /I "%~1"=="--no-minify" (
    set "MINIFY="
    shift
    goto :argparse
)
set "ARGS=!ARGS! %~1"
shift
goto :argparse

:args_done

REM ---------------------------------------------------------------------------
REM Locate Hugo. Skip with a friendly message if neither bundled nor PATH.
REM ---------------------------------------------------------------------------
set "HUGO_BIN=%PROJECT_ROOT%\.tools\hugo\hugo.exe"
if not exist "%HUGO_BIN%" (
    where hugo >nul 2>nul
    if errorlevel 1 (
        echo [build-site] Hugo not found. Either:
        echo [build-site]   - put Hugo at  %HUGO_BIN%
        echo [build-site]   - or run:    winget install Hugo.Hugo.Extended
        exit /b 1
    )
    set "HUGO_CMD=hugo"
) else (
    set "PATH=%PROJECT_ROOT%\.tools\hugo;%PATH%"
    set "HUGO_CMD=%HUGO_BIN%"
)

REM ---------------------------------------------------------------------------
REM Run the build.
REM ---------------------------------------------------------------------------
echo [build-site] Project root : %PROJECT_ROOT%
echo [build-site] Output       : %PROJECT_ROOT%\public\
echo.
pushd "%PROJECT_ROOT%" >nul
%HUGO_CMD% %MINIFY% --gc --printPathWarnings %ARGS%
set "RC=%errorlevel%"
popd >nul

if not "%RC%"=="0" (
    echo.
    echo [build-site] Build FAILED with exit code %RC%.
    pause
    exit /b %RC%
)

REM ---------------------------------------------------------------------------
REM Post-build cleanup: drop unused theme static assets (mermaid/katex/asciinema)
REM that Hugo copies unconditionally. Saves ~4.5 MB.
REM ---------------------------------------------------------------------------
powershell -NoProfile -ExecutionPolicy Bypass -File "%PROJECT_ROOT%\scripts\clean-output.ps1" -PublicDir "%PROJECT_ROOT%\public"

REM ---------------------------------------------------------------------------
REM Smoke summary: size + top-level tree of public/.
REM ---------------------------------------------------------------------------
echo.
echo [build-site] Build OK. Output summary:
echo.

REM Size summary, via PowerShell (always present on Windows since Win7).
powershell -NoProfile -Command ^
  "$p = Join-Path '%PROJECT_ROOT%' 'public';" ^
  "if (Test-Path $p) {" ^
  "  $s = (Get-ChildItem -Recurse -Force $p | Measure-Object -Property Length -Sum).Sum;" ^
  "  if ($null -eq $s) { $s = 0 };" ^
  "  Write-Host ('    total size: {0:N1} KB ({1:N1} MB)' -f ($s/1KB), ($s/1MB))" ^
  "} else { Write-Host '    public\ not on disk.' }"

echo.
echo [build-site] Top-level tree of public\:
echo.
pushd "%PROJECT_ROOT%" >nul
if exist public (
    REM One-level enumeration with size (or just dir marker).
    for /d %%D in (public\*) do (
        REM Use PowerShell to get line count per top-level dir for a fast
        REM indicator without recursion.
        for /f "usebackq delims=" %%L in (`powershell -NoProfile -Command "Write-Output ((Get-ChildItem -Recurse -Path '%%D' -Force | Measure-Object).Count)"`) do (
            echo    %%D   ^(%%L items^)
        )
    )
    for %%F in (public\*) do (
        if not "%%~xF"=="" (
            REM Catch files at this depth; if dot-output below, ok.
        )
    )
    REM Files directly under public\
    for %%F in (public\*.*) do echo    %%F
) else (
    echo    ^(public\ does not exist^)
)
popd >nul
echo.
exit /b 0
