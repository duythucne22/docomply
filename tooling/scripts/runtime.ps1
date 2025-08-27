param(
    [string]$RuntimeHost = "127.0.0.1",
    [int]$Port = 47821,
    [string]$StateRoot = "",
    [string]$Token = ""
)

$ErrorActionPreference = "Stop"

$repoRoot = (Resolve-Path (Join-Path $PSScriptRoot "..\..")).Path
$runtimeRoot = Join-Path $repoRoot "apps\local-runtime"

if ([string]::IsNullOrWhiteSpace($StateRoot)) {
    $StateRoot = Join-Path $repoRoot ".docomply\runtime"
}

Push-Location $runtimeRoot
try {
    $env:PYTHONPATH = "src"
    $env:DOCOMPLY_RUNTIME_HOST = $RuntimeHost
    $env:DOCOMPLY_RUNTIME_PORT = "$Port"
    $env:DOCOMPLY_STATE_ROOT = $StateRoot
    if (-not [string]::IsNullOrWhiteSpace($Token)) {
        $env:DOCOMPLY_RUNTIME_TOKEN = $Token
    }
    python -m docomply_runtime
}
finally {
    Pop-Location
}
