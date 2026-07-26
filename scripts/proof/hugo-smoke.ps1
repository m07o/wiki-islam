# Smoke test: run hugo.exe briefly then kill it, prove it starts without error.
$ErrorActionPreference = 'Stop'
$bin = "B:\for-programing\web-site\islamic-encyclopedia\.tools\hugo\hugo.exe"
if (-not (Test-Path $bin)) { Write-Error "no binary"; exit 1 }

# Start hugo on a non-conflicting port
$port = 13555
$proc = Start-Process -FilePath $bin -ArgumentList "server","--port",$port,"--noHTTPCache","--disableFastRender" -PassThru -NoNewWindow -WorkingDirectory "B:\for-programing\web-site\islamic-encyclopedia"
Start-Sleep -Seconds 22
$running = -not $proc.HasExited
$hurl = "http://localhost:$port/islamic-encyclopedia/"
try {
    $response = Invoke-WebRequest -Uri $hurl -UseBasicParsing -TimeoutSec 4 -ErrorAction Stop
    $status = $response.StatusCode
    $bodyLen = $response.RawContentLength
} catch {
    $status = "ERR: $($_.Exception.Message)"
    $bodyLen = -1
}
if (-not $proc.HasExited) { Stop-Process -Id $proc.Id -Force -ErrorAction SilentlyContinue }

"--- hugo-smoke ---"
"binary  : $bin"
"port    : $port"
"running : $running"
"status  : $status"
"bytes   : $bodyLen"
if ($status -eq 200 -and $running) { exit 0 } else { exit 1 }
