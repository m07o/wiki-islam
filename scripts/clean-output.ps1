#Requires -Version 5
# Post-build cleanup: remove unused theme static assets that Hugo copies
# unconditionally from themes/hugo-book/static/ into public/.
# Saves ~4.8 MB of dead weight (mermaid.min.js, katex/, asciinema/).
# Run after `hugo --gc --minify` (or call from your build .bat).

param(
    [string]$PublicDir = "$PSScriptRoot\..\public"
)

$ErrorActionPreference = 'Stop'
$PublicDir = (Resolve-Path $PublicDir -ErrorAction SilentlyContinue).Path

if (-not $PublicDir -or -not (Test-Path $PublicDir)) {
    Write-Host "clean-output: public dir not found, skipping." -ForegroundColor Yellow
    exit 0
}

$targets = @(
    'mermaid.min.js',
    'katex',
    'asciinema'
)

$totalSaved = 0
foreach ($t in $targets) {
    $full = Join-Path $PublicDir $t
    if (Test-Path $full) {
        $size = (Get-ChildItem $full -Recurse -File -ErrorAction SilentlyContinue |
                 Measure-Object -Property Length -Sum).Sum
        if (-not $size) { $size = (Get-Item $full).Length }
        Remove-Item -Force -Recurse $full
        $totalSaved += $size
        Write-Host ("clean-output: removed {0} ({1:N0} bytes)" -f $t, $size) -ForegroundColor Green
    }
}

Write-Host ("clean-output: total saved {0:N0} bytes ({1:N2} MB)" -f $totalSaved, ($totalSaved / 1MB)) -ForegroundColor Cyan
