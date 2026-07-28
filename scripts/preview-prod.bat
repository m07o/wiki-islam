@echo off
REM ============================================================================
REM preview-prod.bat
REM
REM Purpose : Preview a "production-like" build locally. Runs a full production
REM           build (including future/draft content) and serves it on port 1515
REM           with a fixed baseURL so absolute links resolve correctly.
REM
REM Behavior:
REM   - Self-discovers project root by climbing up from %~dp0 until hugo.toml.
REM   - Uses bundled Hugo (.tools\hugo); falls back to PATH with friendly hint.
REM   - Builds with: --buildFuture --buildDrafts --minify --gc --baseURL
REM     "http://localhost:1515"  (exact origin, no trailing path segment).
REM   - Then starts `hugo server` on :1515 binding 0.0.0.0 so LAN devices can
REM     reach the preview. Server re-uses the just-built public/ directory.
REM   - Stays in foreground; Ctrl+C shuts down cleanly.
REM   - --help prints usage and exits 0.
REM
REM Usage:
REM       scripts\preview-prod.bat                  serve on http://localhost:1515/
REM       scripts\preview-prod.bat --help           show this help and exit
REM ============================================================================

setlocal EnableDelayedExpansion

:usage
echo.
echo preview-prod.bat - preview a production build of the Islamic Encyclopedia
echo.
echo Usage:
echo     preview-prod.bat                build + serve on http://localhost:1515/
echo     preview-prod.bat --help         show this help and exit
echo.
echo Output:
echo     Build dir   : ^<project_root^>\public\
echo     Server URL  : http://localhost:1515/
echo     Networking  : 0.0.0.0:1515 (LAN accessible)
echo.
echo Notes:
echo     * Includes future-dated and draft content (--buildFuture --buildDrafts)
echo     * Uses fixed baseURL so absolute links match production structure
echo     * Press Ctrl+C to stop the server cleanly
echo.
exit /b 0

REM ---------------------------------------------------------------------------
REM Discover project root by walking up from %~dp0 until hugo.toml is found.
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
echo [preview-prod] Could not locate hugo.toml above %SCRIPT_DIR%
echo [preview-prod] This script must live inside the project tree.
exit /b 2

:root_found
echo [preview-prod] Project root: %PROJECT_ROOT%

REM ---------------------------------------------------------------------------
REM Locate Hugo binary. Prefer bundled .tools\hugo; fall back to PATH.
REM ---------------------------------------------------------------------------
set "HUGO_BIN=%PROJECT_ROOT%\.tools\hugo\hugo.exe"
if not exist "%HUGO_BIN%" (
    where hugo >nul 2>nul
    if errorlevel 1 (
        echo [preview-prod] Hugo not found at %HUGO_BIN%
        echo [preview-prod] No hugo on PATH either. Install with:
        echo [preview-prod]     winget install Hugo.Hugo.Extended
        exit /b 1
    )
    echo [preview-prod] Using hugo from PATH.
    set "HUGO_CMD=hugo"
) else (
    echo [preview-prod] Using bundled Hugo: %HUGO_BIN%
    set "PATH=%PROJECT_ROOT%\.tools\hugo;%PATH%"
    set "HUGO_CMD=%HUGO_BIN%"
)

REM ---------------------------------------------------------------------------
REM Build step (production flags) then serve.
REM ---------------------------------------------------------------------------
echo [preview-prod] Building production site...
pushd "%PROJECT_ROOT%" >nul
%HUGO_CMD% --buildFuture --buildDrafts --minify --gc --baseURL "http://localhost:1515" --printPathWarnings
set "BUILD_RC=%errorlevel%"
popd >nul

if not "%BUILD_RC%"=="0" (
    echo.
    echo [preview-prod] Build FAILED with exit code %BUILD_RC%.
    pause
    exit /b %BUILD_RC%
)

REM Post-build cleanup: drop unused theme static assets (saves ~4.5 MB).
powershell -NoProfile -ExecutionPolicy Bypass -File "%PROJECT_ROOT%\scripts\clean-output.ps1" -PublicDir "%PROJECT_ROOT%\public"

echo.
echo [preview-prod] Build OK. Starting preview server on http://localhost:1515/
echo [preview-prod] Press Ctrl+C to stop.
echo.

REM Serve the already-built public/ directory; disable fast render for fidelity.
%HUGO_CMD% server --bind 0.0.0.0 --port 1515 --noHTTPCache --disableFastRender --printPathWarnings --renderToMemory

set "RC=%errorlevel%"
if not "%RC%"=="0" (
    echo [preview-prod] Server exited with code %RC%
    pause
)
exit /b %RC%