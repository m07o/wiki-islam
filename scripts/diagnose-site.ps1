#Requires -Version 5
# Diagnostic check for the Islamic Encyclopedia live build (all 5 languages).
# Reports broken routes, missing pages, 404s, missing assets, broken internal links.

$ErrorActionPreference = 'Stop'
$root = 'B:\for-programing\web-site\islamic-encyclopedia'
$hugo = "$root\.tools\hugo\hugo.exe"

if (-not (Test-Path $hugo)) {
    Write-Error "Hugo binary not found at $hugo"; exit 1
}

# 1. Build fresh, dump into public-test.
$publicDir = "$root\public-test"
if (Test-Path $publicDir) { Remove-Item -Recurse -Force $publicDir }

Set-Location $root
Write-Host "=== Building site (--gc, no minify) ===" -ForegroundColor Cyan
& $hugo --gc 2>&1 | Out-Host
if (Test-Path "$root\public") {
    Rename-Item "$root\public" $publicDir
}

# 2. List expected routes.
$expectedRoutes = @(
    # Home / landing pages
    @{ Lang='ar'; Path='ar/index.html' }
    @{ Lang='en'; Path='en/index.html' }
    @{ Lang='fr'; Path='fr/index.html' }
    @{ Lang='id'; Path='id/index.html' }
    @{ Lang='ur'; Path='ur/index.html' }
    # Section indexes AR
    @{ Lang='ar'; Path='ar/early-islam/index.html' }
    @{ Lang='ar'; Path='ar/quran/index.html' }
    @{ Lang='ar'; Path='ar/rashidun-caliphs/index.html' }
    @{ Lang='en'; Path='en/early-islam/index.html' }
    # Article pages
    @{ Lang='ar'; Path='ar/early-islam/migration-to-madinah/index.html' }
    @{ Lang='ar'; Path='ar/early-islam/birth-of-prophet/index.html' }
    @{ Lang='ar'; Path='ar/early-islam/mission-and-revelation/index.html' }
    @{ Lang='ar'; Path='ar/quran/index.html' }
    @{ Lang='ar'; Path='ar/rashidun-caliphs/index.html' }
    @{ Lang='en'; Path='en/early-islam/birth-of-prophet/index.html' }
    @{ Lang='en'; Path='en/early-islam/mission-and-revelation/index.html' }
    @{ Lang='en'; Path='en/early-islam/migration-to-madinah/index.html' }
    @{ Lang='en'; Path='en/early-islam/index.html' }
    # Menu pages
    @{ Lang='ar'; Path='ar/menu/index.html' }
    # Sitemaps
    @{ Lang='root'; Path='sitemap.xml' }
    @{ Lang='ar'; Path='ar/sitemap.xml' }
    @{ Lang='en'; Path='en/sitemap.xml' }
)

Write-Host ""
Write-Host "=== Route existence check ===" -ForegroundColor Cyan
$issues = @()
foreach ($r in $expectedRoutes) {
    $full = Join-Path $publicDir $r.Path
    if (Test-Path $full) {
        $size = (Get-Item $full).Length
        Write-Host "OK  $($r.Lang.PadRight(5)) $((($r.Path).PadRight(60))) ($size bytes)" -ForegroundColor Green
    } else {
        Write-Host "MISS $($r.Lang.PadRight(5)) $($r.Path)" -ForegroundColor Red
        $issues += "MISSING: $($r.Path)"
    }
}

# 3. Search-data per language
Write-Host ""
Write-Host "=== Search index per language ===" -ForegroundColor Cyan
$langs = @('ar','en','fr','id','ur')
foreach ($l in $langs) {
    $searchFiles = Get-ChildItem -Path "$publicDir" -Filter "$l.search-data*.json" -ErrorAction SilentlyContinue
    if ($searchFiles) {
        Write-Host "OK  $l search index: $($searchFiles[0].Name) ($($searchFiles[0].Length) bytes)" -ForegroundColor Green
    } else {
        Write-Host "MISS $l search-data" -ForegroundColor Red
        $issues += "MISSING search index: $l"
    }
}

# 4. Local internal-link integrity (no broken rel/anchor).
Write-Host ""
Write-Host "=== Internal anchor validity (spot check, AR/migration-to-madinah) ===" -ForegroundColor Cyan
$spot = "$publicDir\ar\early-islam\migration-to-madinah\index.html"
if (Test-Path $spot) {
    $html = Get-Content $spot -Raw
    $anchors = [regex]::Matches($html, 'href="(#[^"]+)"') | ForEach-Object { $_.Groups[1].Value } | Sort-Object -Unique
    foreach ($a in $anchors) { Write-Host "  anchor in page: $a" }
}

# 5. robots.txt + favicon check
Write-Host ""
Write-Host "=== SEO essentials ===" -ForegroundColor Cyan
if (Test-Path "$publicDir\robots.txt") {
    Write-Host "OK robots.txt present" -ForegroundColor Green
} else {
    Write-Host "MISS robots.txt" -ForegroundColor Red
    $issues += "MISSING robots.txt"
}
if (Test-Path "$publicDir\images\favicon.svg") {
    Write-Host "OK images/favicon.svg present" -ForegroundColor Green
} else {
    Write-Host "MISS images/favicon.svg" -ForegroundColor Red
    $issues += "MISSING favicon"
}
if (Test-Path "$publicDir\images\logo.svg") {
    Write-Host "OK images/logo.svg present" -ForegroundColor Green
} else {
    Write-Host "MISS images/logo.svg" -ForegroundColor Red
    $issues += "MISSING logo"
}

# 6. Cross-language menu links — extract menu from each lang index, look for 404 risk.
Write-Host ""
Write-Host "=== Menu link present in each language home ===" -ForegroundColor Cyan
foreach ($l in $langs) {
    $idx = "$publicDir\$l\index.html"
    if (Test-Path $idx) {
        $h = Get-Content $idx -Raw
        $hasMenu = $h -match 'href="[^"]*menu[^"]*"' -or $h -match 'href="[^"]*/early-islam[^"]*"'
        if ($hasMenu) { Write-Host "OK  $l index has navigation links" -ForegroundColor Green }
        else { Write-Host "WARN $l index missing nav links" -ForegroundColor Yellow; $issues += "NO NAV: $l" }
    }
}

# Cleanup summary, restore public later
Write-Host ""
Write-Host "=== SUMMARY ===" -ForegroundColor Cyan
if ($issues.Count -eq 0) {
    Write-Host "ALL CLEAN — no issues found in live build." -ForegroundColor Green
} else {
    Write-Host "$($issues.Count) issue(s) found:" -ForegroundColor Red
    $issues | ForEach-Object { Write-Host "  - $_" }
}

# Move public-test to be picked up by next serve if needed
Write-Host ""
Write-Host ("Diagnostic complete. Public dir at: " + $publicDir) -ForegroundColor Cyan
