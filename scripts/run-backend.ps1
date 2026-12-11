$ErrorActionPreference = 'Stop'

$backendPath = Join-Path (Split-Path -Parent $PSScriptRoot) 'backend'

if (Get-Command mvn -ErrorAction SilentlyContinue) {
    Set-Location $backendPath
    & mvn spring-boot:run
} else {
    $jarPath = Join-Path $backendPath 'target\smart-task-management-system-1.0.0.jar'
    if (-not (Test-Path $jarPath)) {
        throw 'Maven is not installed and the packaged backend JAR is missing. Install Maven 3.9+ or build the backend first.'
    }
    if (-not (Get-Command java -ErrorAction SilentlyContinue)) {
        throw 'Java 17+ is required to run the packaged backend JAR.'
    }

    Write-Warning 'Maven was not found; running the packaged JAR. Source changes will not be compiled.'
    & java -jar $jarPath
}

if ($LASTEXITCODE -ne 0) {
    exit $LASTEXITCODE
}
