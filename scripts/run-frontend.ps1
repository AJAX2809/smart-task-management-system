$ErrorActionPreference = 'Stop'

if (-not (Get-Command node -ErrorAction SilentlyContinue) -or
    -not (Get-Command npm -ErrorAction SilentlyContinue)) {
    throw 'Node.js 18+ and npm are required.'
}

$frontendPath = Join-Path (Split-Path -Parent $PSScriptRoot) 'frontend'
Set-Location $frontendPath

if (-not (Test-Path 'node_modules')) {
    & npm ci
    if ($LASTEXITCODE -ne 0) {
        exit $LASTEXITCODE
    }
}

& npm run dev
if ($LASTEXITCODE -ne 0) {
    exit $LASTEXITCODE
}
