@echo off
REM ============================================================================
REM clean-build.bat
REM
REM Purpose : Wipe generated/cached artifacts WITHOUT deleting source. Produces
REM           an audit log of every file it is about to delete, asks for
REM           confirmation, then runs build-site.bat for a fresh baseline.
REM
REM What it removes (after audit + confirm):
REM   - public\                          (rendered site output)
REM   - resources\_gen\                   (Hugo SCSS/JS generated cache)
REM   - .hugo_build.lock                  (Hugo file lock — purged)
REM   - *.cache   under repo root        (hugo_stats.json, *.json.cache, etc.)
REM
REM What it NEVER touches:
REM   - content\, layouts\, themes\, assets\, i18n\, data\
REM   - .tools\, public-resources-images, .git\
REM
REM Usage:
REM       scripts\clean-build.bat                clean + build
REM       scripts\clean-build.bat --no-build     clean only (do not rebuild)
REM       scripts\clean-build.bat --yes          skip the confirmation prompt
REM       scripts\clean-build.bat --help         show help and exit
REM ============================================================================

setlocal EnableDelayedExpansion

:usage
echo.
echo clean-build.bat - audited nuke of public/, resources/_gen/, *.cache.
echo.
echo Usage:
echo     clean-build.bat                audit, prompt confirm, then build
echo     clean-build.bat --no-build     audit + clean only (do not invoke hugo)
echo     clean-build.bat --yes          skip the confirmation prompt (CI mode)
echo     clean-build.bat --help         show this help and exit
echo.
echo NOTE: This script will NEVER delete source - content/, themes/, layouts/,
echo       assets/, static/, i18n/, data/, docs/, .tools/, .git\ are off-limits.
echo.
exit /b 0

REM ---------------------------------------------------------------------------
REM Locate project root by walking up from %~dp0.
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
echo [clean-build] hugo.toml not found above %SCRIPT_DIR%.
exit /b 2

:root_found

REM ---------------------------------------------------------------------------
REM Argument parsing.
REM ---------------------------------------------------------------------------
set "DO_BUILD=1"
set "ASSUME_YES=0"

:argparse
if "%~1"=="" goto :args_done
if /I "%~1"=="--help"     goto :usage
if /I "%~1"=="-h"         goto :usage
if /I "%~1"=="--no-build" (
    set "DO_BUILD=0"
    shift
    goto :argparse
)
if /I "%~1"=="--yes" (
    set "ASSUME_YES=1"
    shift
    goto :argparse
)
echo [clean-build] Unknown argument: %~1
goto :usage

:args_done

pushd "%PROJECT_ROOT%" >nul

REM ---------------------------------------------------------------------------
REM Audit: enumerate everything we are about to delete.
REM ---------------------------------------------------------------------------
set "AUDIT_FILE=%PROJECT_ROOT%\.tools\.clean-audits\clean-build-%date:~-4,4%%date:~-10,2%%date:~-7,2%-%time:~0,2%%time:~3,2%%time:~6,2%.log"
set "AUDIT_FILE=%AUDIT_FILE: =0%"
if not exist "%AUDIT_FILE%\.." mkdir "%AUDIT_FILE%.." 2>nul

echo [clean-build] Project root: %PROJECT_ROOT%
echo [clean-build] Audit log   : %AUDIT_FILE%
echo.

> "%AUDIT_FILE%"
(
    echo Clean-build audit log — %date% %time%
    echo Project root : %PROJECT_ROOT%
    echo ----------------------------------------
) > "%AUDIT_FILE%"

set "HAS_HITS=0"

REM Public/ tree walk.
if exist "public" (
    echo >> "%AUDIT_FILE%"
    echo === public\  (rendered output) === >> "%AUDIT_FILE%"
    for /r "public" %%F in (*) do (
        REM Built paths: prefix with public\ explicitly (strip %CD% for log)
        set "REL=%%F"
        setlocal EnableDelayedExpansion
        set "REL=!REL:%CD%\=!"
        echo   !REL! >> "%AUDIT_FILE%"
        endlocal
    )
    set "HAS_HITS=1"
)

REM .cache files anywhere under repo root.
powershell -NoProfile -Command ^
  "$root = '%PROJECT_ROOT%';" ^
  "$hits = Get-ChildItem -Path $root -Recurse -File -Force -Filter '*.cache' -ErrorAction SilentlyContinue | Where-Object { $_.FullName -notmatch '\\\\tools\\\\|\\\\.git\\\\' };" ^
  "if ($hits.Count -gt 0) {" ^
  "  Write-Host '';" ^
  "  Add-Content -Path '%AUDIT_FILE%' -Value '';" ^
  "  Add-Content -Path '%AUDIT_FILE%' -Value '=== *.cache files reposide .tools\/.git ===';" ^
  "  foreach ($f in $hits) { Write-Host ('  [cache] ' + $f.FullName); Add-Content -Path '%AUDIT_FILE%' -Value ('  ' + $f.FullName) }" ^
  "}"

REM .hugo_build.lock
if exist ".hugo_build.lock" (
    echo. >> "%AUDIT_FILE%"
    echo === .hugo_build.lock === >> "%AUDIT_FILE%"
    echo   .hugo_build.lock >> "%AUDIT_FILE%"
    set "HAS_HITS=1"
)

REM resources/_gen/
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

REM ---------------------------------------------------------------------------
REM Show preview summary to user.
REM ---------------------------------------------------------------------------
echo [clean-build] Audit preview (first 30 lines):
if "%HAS_HITS%"=="0" (
    powershell -NoProfile -Command "Get-ChildItem '%AUDIT_FILE%' | Out-Null; $c = (Get-Content '%AUDIT_FILE%').Length; if ($c -le 4) { Write-Host '    (project root is already clean)' }"
) else (
    powershell -NoProfile -Command "$lines = Get-Content '%AUDIT_FILE%'; if ($lines.Count -gt 30) { Write-Host ($lines[0..29] -join \"\`n\") } else { Write-Host ($lines -join \"\`n\") }"
)
echo.

REM ---------------------------------------------------------------------------
REM Skip prompt if nothing to do.
REM ---------------------------------------------------------------------------
powershell -NoProfile -Command "$c = (Get-Content '%AUDIT_FILE%').Length; if ($c -le 4) { exit 42 }" >nul 2>&1
if not errorlevel 42 (
    echo [clean-build] Already clean. Nothing to do.
    popd
    exit /b 0
)

REM ---------------------------------------------------------------------------
REM Confirm.
REM ---------------------------------------------------------------------------
if "%ASSUME_YES%"=="1" goto :do_delete

echo [clean-build] Audit (forced) — file is at: %AUDIT_FILE%
echo.
set "ANS="
set /p "ANS=Type 'y' or 'yes' to delete listed artifacts, anything else to abort: "

:do_delete
if /I "%ANS%"=="y" goto :confirmed
if /I "%ANS%"=="yes" goto :confirmed
echo [clean-build] ABORTED by user.
popd
exit /b 1

:confirmed

if /I not "%ANS%"=="y" if /I not "%ANS%"=="yes" (
    echo [clean-build] ABORTED by user.
    popd
    exit /b 1
)

echo [clean-build] Deleting...
if exist "public" rd /s /q "public"
if exist "resources\_gen" rd /s /q "resources\_gen"
if exist ".hugo_build.lock" del /q ".hugo_build.lock"
powershell -NoProfile -Command ^
  "$root = '%PROJECT_ROOT%';" ^
  "Get-ChildItem -Path $root -Recurse -File -Force -Filter '*.cache' -ErrorAction SilentlyContinue | Where-Object { $_.FullName -notmatch '\\\\tools\\\\|\\\\.git\\\\' } | ForEach-Object { Remove-Item -LiteralPath $_.FullName -Force -ErrorAction SilentlyContinue }"

echo [clean-build] Cleanup complete.

REM ---------------------------------------------------------------------------
REM Run build-site.bat unless --no-build was passed.
REM ---------------------------------------------------------------------------
if "%DO_BUILD%"=="1" (
    set "BUILD_SCRIPT=%PROJECT_ROOT%\scripts\build-site.bat"
    if exist "%BUILD_SCRIPT%" (
        echo.
        echo [clean-build] Invoking build-site.bat...
        echo.
        call "%BUILD_SCRIPT%"
        set "RC=%errorlevel%"
        popd
        if not "%RC%"=="0" (
            echo [clean-build] Build exited with code %RC%.
            pause
        )
        exit /b %RC%
    ) else (
        echo [clean-build] WARNING: %BUILD_SCRIPT% not found; skipping build.
    )
)

popd
exit /b 0
