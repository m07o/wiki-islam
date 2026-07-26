@echo off
REM ============================================================================
REM dev-reset.bat
REM
REM Purpose : Hard reset of the dev environment. Deletes ALL Hugo-generated
REM           artifacts (including locks and caches), then runs a fresh build
REM           to establish a clean baseline. Use when switching branches,
REM           after a failed build, or before a release dry-run.
REM
REM What it removes (after audit + confirm):
REM   - public\                  (rendered site output)
REM   - resources\_gen\          (Hugo SCSS/JS generated cache)
REM   - .hugo_build.lock         (Hugo file lock)
REM   - *.cache files repo-wide  (hugo_stats.json, *.json.cache, etc.)
REM     EXCLUDING .tools\ and .git\
REM
REM What it NEVER touches:
REM   - content\, layouts\, themes\, assets\, i18n\, data\, docs\
REM   - .tools\, static\, archetypes\, scripts\, .git\
REM
REM Usage:
REM       scripts\dev-reset.bat                audit, confirm, clean, build
REM       scripts\dev-reset.bat --yes          skip confirmation (CI mode)
REM       scripts\dev-reset.bat --no-build     clean only, do not rebuild
REM       scripts\dev-reset.bat --help         show this help and exit
REM ============================================================================

setlocal EnableDelayedExpansion

:usage
echo.
echo dev-reset.bat - hard reset of Hugo dev environment (clean + fresh build)
echo.
echo Usage:
echo     dev-reset.bat                audit, prompt confirm, clean, then build
echo     dev-reset.bat --yes          skip confirmation prompt (CI/automation)
echo     dev-reset.bat --no-build     clean only (do not invoke hugo build)
echo     dev-reset.bat --help         show this help and exit
echo.
echo WARNING: This deletes generated artifacts only. Source files are SAFE.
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
echo [dev-reset] Could not locate hugo.toml above %SCRIPT_DIR%
echo [dev-reset] This script must live inside the project tree.
exit /b 2

:root_found

REM ---------------------------------------------------------------------------
REM Argument parsing.
REM ---------------------------------------------------------------------------
set "ASSUME_YES=0"
set "DO_BUILD=1"

:argparse
if "%~1"=="" goto :args_done
if /I "%~1"=="--help"     goto :usage
if /I "%~1"=="-h"         goto :usage
if /I "%~1"=="--yes" (
    set "ASSUME_YES=1"
    shift
    goto :argparse
)
if /I "%~1"=="--no-build" (
    set "DO_BUILD=0"
    shift
    goto :argparse
)
echo [dev-reset] Unknown argument: %~1
goto :usage

:args_done

pushd "%PROJECT_ROOT%" >nul

REM ---------------------------------------------------------------------------
REM Audit: enumerate everything we are about to delete.
REM ---------------------------------------------------------------------------
set "AUDIT_DIR=%PROJECT_ROOT%\.tools\.clean-audits"
if not exist "%AUDIT_DIR%" mkdir "%AUDIT_DIR%" 2>nul
set "AUDIT_FILE=%AUDIT_DIR%\dev-reset-%date:~-4,4%%date:~-10,2%%date:~-7,2%-%time:~0,2%%time:~3,2%%time:~6,2%.log"
set "AUDIT_FILE=%AUDIT_FILE: =0%"

echo [dev-reset] Project root: %PROJECT_ROOT%
echo [dev-reset] Audit log   : %AUDIT_FILE%
echo.

> "%AUDIT_FILE%" (
    echo Dev-reset audit log — %date% %time%
    echo Project root : %PROJECT_ROOT%
    echo ----------------------------------------
)

set "HAS_HITS=0"

REM public/
if exist "public" (
    echo === public\ (rendered output) === >> "%AUDIT_FILE%"
    for /r "public" %%F in (*) do (
        set "REL=%%F"
        setlocal EnableDelayedExpansion
        set "REL=!REL:%CD%\=!"
        echo   !REL! >> "%AUDIT_FILE%"
        endlocal
    )
    set "HAS_HITS=1"
)

REM resources\_gen\
if exist "resources\_gen" (
    echo. >> "%AUDIT_FILE%"
    echo === resources\_gen\ === >> "%AUDIT_FILE%"
    for /r "resources\_gen" %%F in (*) do (
        set "REL=%%F"
        setlocal EnableDelayedExpansion
        set "REL=!REL:%CD%\=!"
        echo   !REL! >> "%AUDIT_FILE%"
        endlocal
    )
    set "HAS_HITS=1"
)

REM .hugo_build.lock
if exist ".hugo_build.lock" (
    echo. >> "%AUDIT_FILE%"
    echo === .hugo_build.lock === >> "%AUDIT_FILE%"
    echo   .hugo_build.lock >> "%AUDIT_FILE%"
    set "HAS_HITS=1"
)

REM *.cache files repo-wide (excluding .tools and .git)
powershell -NoProfile -Command ^
  "$root = '%PROJECT_ROOT%';" ^
  "$hits = Get-ChildItem -Path $root -Recurse -File -Force -Filter '*.cache' -ErrorAction SilentlyContinue | Where-Object { $_.FullName -notmatch '\\\\tools\\\\|\\\\.git\\\\' };" ^
  "if ($hits.Count -gt 0) {" ^
  "  Add-Content -Path '%AUDIT_FILE%' -Value '';" ^
  "  Add-Content -Path '%AUDIT_FILE%' -Value '=== *.cache files reposide (excl .tools/.git) ===';" ^
  "  foreach ($f in $hits) { Write-Host ('  [cache] ' + $f.FullName); Add-Content -Path '%AUDIT_FILE%' -Value ('  ' + $f.FullName) }" ^
  "  exit 0" ^
  "} else { exit 1 }"
if not errorlevel 1 set "HAS_HITS=1"

REM ---------------------------------------------------------------------------
REM Show preview summary.
REM ---------------------------------------------------------------------------
echo [dev-reset] Audit preview (first 30 lines):
if "%HAS_HITS%"=="0" (
    powershell -NoProfile -Command "$c = (Get-Content '%AUDIT_FILE%').Length; if ($c -le 4) { Write-Host '    (project root is already clean)' }"
) else (
    powershell -NoProfile -Command "$lines = Get-Content '%AUDIT_FILE%'; if ($lines.Count -gt 30) { Write-Host ($lines[0..29] -join \"`n\") } else { Write-Host ($lines -join \"`n\") }"
)
echo.

REM ---------------------------------------------------------------------------
REM If nothing to do, exit cleanly.
REM ---------------------------------------------------------------------------
powershell -NoProfile -Command "$c = (Get-Content '%AUDIT_FILE%').Length; if ($c -le 4) { exit 42 }" >nul 2>&1
if not errorlevel 42 (
    echo [dev-reset] Already clean. Nothing to do.
    popd
    exit /b 0
)

REM ---------------------------------------------------------------------------
REM Confirmation (unless --yes).
REM ---------------------------------------------------------------------------
if "%ASSUME_YES%"=="1" goto :do_delete

echo [dev-reset] Full audit saved to: %AUDIT_FILE%
echo.
set "ANS="
set /p "ANS=Type 'y' or 'yes' to delete listed artifacts, anything else to abort: "

if /I "%ANS%"=="y" goto :confirmed
if /I "%ANS%"=="yes" goto :confirmed
echo [dev-reset] ABORTED by user.
popd
exit /b 1

:confirmed

REM ---------------------------------------------------------------------------
REM Delete everything audited.
REM ---------------------------------------------------------------------------
echo [dev-reset] Deleting...
if exist "public" rd /s /q "public"
if exist "resources\_gen" rd /s /q "resources\_gen"
if exist ".hugo_build.lock" del /q ".hugo_build.lock"

powershell -NoProfile -Command ^
  "$root = '%PROJECT_ROOT%';" ^
  "Get-ChildItem -Path $root -Recurse -File -Force -Filter '*.cache' -ErrorAction SilentlyContinue |" ^
  "Where-Object { $_.FullName -notmatch '\\\\tools\\\\|\\\\.git\\\\' } |" ^
  "ForEach-Object { Remove-Item -LiteralPath $_.FullName -Force -ErrorAction SilentlyContinue }"

echo [dev-reset] Cleanup complete.

REM ---------------------------------------------------------------------------
REM Fresh build (unless --no-build).
REM ---------------------------------------------------------------------------
if "%DO_BUILD%"=="1" (
    set "BUILD_SCRIPT=%PROJECT_ROOT%\scripts\build-site.bat"
    if exist "%BUILD_SCRIPT%" (
        echo.
        echo [dev-reset] Invoking build-site.bat for fresh baseline...
        echo.
        call "%BUILD_SCRIPT%"
        set "RC=%errorlevel%"
        popd
        if not "%RC%"=="0" (
            echo [dev-reset] Build exited with code %RC%.
            pause
        )
        exit /b %RC%
    ) else (
        echo [dev-reset] WARNING: %BUILD_SCRIPT% not found; skipping build.
    )
)

popd
exit /b 0