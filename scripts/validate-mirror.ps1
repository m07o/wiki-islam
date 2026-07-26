<#
.SYNOPSIS
  Validate that every article in the islamic-encyclopedia Hugo site has
  structurally identical mirrors across all 5 languages (ar, en, fr, id, ur).

.DESCRIPTION
  Enforces the rule in docs/POLICY_PARALLEL_CONTENT.md:
    - Same set of relative paths under each content/<lang>/ tree
    - Same weight on _index.md at the same relative position
    - Same front-matter KEYS (and same key-set) in all mirrors
    - Same heading levels + positional counts
    - Same number of _index files (sections)

  Exits 0 if clean, 1 if any violation is found.
  Pass --lang to validate just one language against the source (ar).

.PARAMETER Root
  Path to the Hugo project root. Defaults to the parent of this script.

.PARAMETER SourceLang
  Language to use as structural ground truth. Default: ar.

.PARAMETER Langs
  All languages to validate. Default: ar en fr id ur.

.PARAMETER Quiet
  Only print summary line; no per-article detail.
#>

param(
    [string] $Root = (Split-Path -Parent $PSScriptRoot),
    [string] $SourceLang = 'ar',
    [string[]] $Langs = @('ar', 'en', 'fr', 'id', 'ur'),
    [switch] $Quiet
)

$ErrorActionPreference = 'Stop'

function Get-RelPath {
    param([string]$Abs, [string]$Ling)
    # Returns relative path under content/<lang>/, with forward slashes
    $prefix = Join-Path $Root "content/$Ling"
    if ($Abs.StartsWith($prefix)) {
        return ($Abs.Substring($prefix.Length)).Replace('\', '/').TrimStart('/')
    }
    return $null
}

function Read-FrontMatter {
    param([string]$Path)
    # Minimal TOML front-matter parser: between the first +++ and second +++
    $content = Get-Content $Path -Raw -Encoding utf8
    if ($content -notmatch '(?s)\A\+{3}\r?\n(.*?)\r?\n\+{3}\s*\r?\n(.*)\z') {
        return @{ Body = $content; HasFM = $false; Keys = @() }
    }
    $fm = $matches[1]
    $body = $matches[2]
    # Keys: lines like `key = value`, naive
    $keys = @()
    foreach ($line in ($fm -split "`r?`n")) {
        if ($line -match '^\s*([A-Za-z_][A-Za-z0-9_\.]*)\s*=') {
            $keys += $matches[1]
        }
    }
    return @{ Body = $body; HasFM = $true; Keys = ($keys | Sort-Object -Unique) }
}

function Get-Headings {
    param([string]$Body)
    $out = @()
    foreach ($line in ($Body -split "`r?`n")) {
        if ($line -match '^(#{1,6})\s+(.+?)\s*(?:\{\s*#.*\})?\s*$') {
            $out += @{ Level = $matches[1].Length; Text = $matches[2] }
        }
    }
    return ,$out
}

# 1. Collect all files in source language
$srcDir = Join-Path $Root "content/$SourceLang"
if (-not (Test-Path $srcDir)) {
    Write-Error "Source language directory not found: $srcDir"
    exit 2
}

$srcFiles = Get-ChildItem -Path $srcDir -Recurse -File -Filter '*.md' | ForEach-Object {
    [PSCustomObject]@{
        Rel  = Get-RelPath $_.FullName $SourceLang
        Abs  = $_.FullName
    }
} | Sort-Object Rel

$srcCount = $srcFiles.Count
if ($srcCount -eq 0) {
    Write-Warning "No markdown files under $srcDir"
    exit 0
}

$violations = 0
$checked = 0

# 2. For each source file, verify mirrors
foreach ($src in $srcFiles) {
    $srcInfo = Read-FrontMatter $src.Abs
    $srcH = Get-Headings $srcInfo.Body

    foreach ($lang in $Langs) {
        if ($lang -eq $SourceLang) { continue }
        $checked++
        $mirrorAbs = Join-Path $Root "content/$lang/$($src.Rel)"
        if (-not (Test-Path $mirrorAbs)) {
            Write-Host "MISSING  lang=$lang  path=$($src.Rel)" -ForegroundColor Red
            $violations++
            continue
        }
        $mInfo = Read-FrontMatter $mirrorAbs
        $mH = Get-Headings $mInfo.Body

        # Front-matter key-set equality
        $diffFM = Compare-Object -ReferenceObject $srcInfo.Keys -DifferenceObject $mInfo.Keys
        if ($diffFM) {
            Write-Host "FM-KEYS  src=$SourceLang dst=$lang  path=$($src.Rel)" -ForegroundColor Yellow
            foreach ($d in $diffFM) {
                Write-Host "         $($d.SideIndicator) $($d.InputObject)"
            }
            $violations++
        }

        # Heading level-sequences equality (ignore translated text)
        $srcLevels = ($srcH | ForEach-Object { $_.Level }) -join ','
        $mLevels   = ($mH   | ForEach-Object { $_.Level }) -join ','
        if ($srcLevels -ne $mLevels) {
            Write-Host "HEADINGS lang=$lang path=$($src.Rel)" -ForegroundColor Yellow
            Write-Host ("  src: " + $srcLevels)
            Write-Host ("  mir: " + $mLevels)
            $violations++
        }

        # Compare weight/section front-matter was handled via FM-KEYS + reading values
        $fmText = Get-Content $src.Abs -Raw -Encoding utf8
        if ($fmText -match '(?m)^\s*weight\s*=\s*(\d+)') {
            $srcWeight = $matches[1]
            $mirrorText = Get-Content $mirrorAbs -Raw -Encoding utf8
            if ($mirrorText -match '(?m)^\s*weight\s*=\s*(\d+)') {
                $mirWeight = $matches[1]
                if ($srcWeight -ne $mirWeight) {
                    Write-Host "WEIGHT   src=$($srcWeight)  mir=$lang, weight=$($mirWeight)  path=$($src.Rel)" -ForegroundColor Yellow
                    $violations++
                }
            }
        }

        if (-not $Quiet) {
            Write-Host "  ok  $lang/$($src.Rel)"
        }
    }
}

# 3. Detect ORPHAN mirrors (files in non-source langs not present in source)
foreach ($lang in $Langs) {
    if ($lang -eq $SourceLang) { continue }
    $dir = Join-Path $Root "content/$lang"
    if (-not (Test-Path $dir)) { continue }
    Get-ChildItem -Path $dir -Recurse -File -Filter '*.md' | ForEach-Object {
        $rel = Get-RelPath $_.FullName $lang
        $srcMirror = Join-Path $Root "content/$SourceLang/$rel"
        if (-not (Test-Path $srcMirror)) {
            Write-Host "ORPHAN   lang=$lang  path=$rel" -ForegroundColor Magenta
            $violations++
        }
    }
}

Write-Host ""
Write-Host "------ validate-mirror summary ------"
Write-Host "source lang     : $SourceLang"
Write-Host "languages       : $($Langs -join ', ')"
Write-Host "source files    : $srcCount"
Write-Host "mirror checks   : $checked"
Write-Host "violations      : $violations"
Write-Host "-------------------------------------"
if ($violations -gt 0) { exit 1 } else { exit 0 }
