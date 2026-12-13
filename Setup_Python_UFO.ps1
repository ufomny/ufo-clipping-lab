param(
    [Parameter(Mandatory=$true)]
    [string]$Motor
)
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
$uri = 'https://github.com/astral-sh/python-build-standalone/releases/download/20261124/cpython-3.12.16%2B20261124-x86_64-pc-windows-msvc-install_only.tar.gz'
$expected = '8152ff5b6c6c044ddbbaa3531dda59cb9ce5bd6cb670d4c9ac2e3ab91afa8778'
$downloadDir = Join-Path $Motor 'python-download'
$archive = Join-Path $downloadDir 'python.tar.gz'
$pythonDir = Join-Path $Motor 'python'

try {
    [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12
    New-Item -ItemType Directory -Force -Path $downloadDir | Out-Null
    Write-Host '  Downloading Python portable...'
    Invoke-WebRequest -UseBasicParsing -Uri $uri -OutFile $archive
    $actual = (Get-FileHash -Algorithm SHA256 -Path $archive).Hash.ToLowerInvariant()
    if ($actual -ne $expected) { throw 'La comprobacion SHA-256 no coincide. Se cancela la instalacion.' }
    if (Test-Path $pythonDir) { Remove-Item -Recurse -Force $pythonDir }
    Write-Host '  Extrayendo Python...'
    & tar.exe -xzf $archive -C $downloadDir
    if ($LASTEXITCODE -ne 0) { throw 'Could not extraer Python.' }
    $extracted = Join-Path $downloadDir 'python'
    if (-not (Test-Path (Join-Path $extracted 'python.exe'))) { throw 'El paquete descargado no contiene python.exe.' }
    Move-Item -Path $extracted -Destination $pythonDir
    Write-Host '  Python esta preparado.'
    exit 0
}
catch {
    Write-Host ('  ERROR: ' + $_.Exception.Message) -ForegroundColor Red
    exit 1
}
finally {
    if (Test-Path $downloadDir) { Remove-Item -Recurse -Force $downloadDir -ErrorAction SilentlyContinue }
}
