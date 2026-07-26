$ErrorActionPreference = 'Continue'
$results = @()
# Common Hugo install locations
$roots = @(
    'C:\Program Files\Hugo',
    'C:\Program Files\Hugo\bin',
    'C:\Hugo',
    'C:\Tools\Hugo',
    "$env:ProgramFiles\Hugo",
    "$env:LOCALAPPDATA\Hugo",
    "$env:LOCALAPPDATA\Programs\Hugo",
    "$env:LOCALAPPDATA\Microsoft\WinGet\Packages",
    "$env:USERPROFILE\scoop\apps\hugo",
    "$env:USERPROFILE\scoop\apps\hugo-extended",
    'C:\ProgramData\chocolatey\lib\hugo\tools\hugo.exe'
)
foreach ($r in $roots) {
    if (Test-Path $r) {
        $results += [PSCustomObject]@{ Path = $r; Exists = 'yes' }
        Get-ChildItem $r -Recurse -Filter 'hugo.exe' -ErrorAction SilentlyContinue | ForEach-Object {
            $results += [PSCustomObject]@{ Path = $_.FullName; Exists = 'binary' }
        }
    }
}
# Also: WinGet lifted packages directory
$wgRoot = "$env:LOCALAPPDATA\Microsoft\WinGet\Packages"
if (Test-Path $wgRoot) {
    Get-ChildItem $wgRoot -Directory -Filter '*Hugo*' -ErrorAction SilentlyContinue | ForEach-Object {
        Get-ChildItem $_.FullName -Recurse -Filter 'hugo.exe' -ErrorAction SilentlyContinue | ForEach-Object {
            $results += [PSCustomObject]@{ Path = $_.FullName; Exists = 'winget-binary' }
        }
    }
}
$results | Format-Table -AutoSize -Wrap
