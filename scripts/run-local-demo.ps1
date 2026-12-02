param(
    [string]$EnvironmentFile = (Join-Path $PSScriptRoot '../.env')
)
$ErrorActionPreference = 'Stop'
$script:original = @{}

function Set-ProcessSetting([string]$Name, [string]$Value) {
    if (-not $script:original.ContainsKey($Name)) {
        $script:original[$Name] = [Environment]::GetEnvironmentVariable($Name, 'Process')
    }
    [Environment]::SetEnvironmentVariable($Name, $Value, 'Process')
}

function Invoke-CheckedCommand([string]$File, [string[]]$Arguments) {
    & $File @Arguments
    if ($LASTEXITCODE -ne 0) { throw "$File failed with exit code $LASTEXITCODE." }
}

function Wait-ForStorageInit {
    $containerId = $null
    for ($attempt = 0; $attempt -lt 30 -and [string]::IsNullOrWhiteSpace($containerId); $attempt++) {
        try {
            $containerIds = & docker compose ps -aq storage-init 2>$null
            $inspectExitCode = $LASTEXITCODE
            if ($inspectExitCode -eq 0) { $containerId = $containerIds | Select-Object -First 1 }
        }
        catch { $containerId = $null }
        if ([string]::IsNullOrWhiteSpace($containerId)) { Start-Sleep -Seconds 1 }
    }
    if ([string]::IsNullOrWhiteSpace($containerId)) { throw 'The storage-init container was not created within 30 seconds.' }
    for ($attempt = 0; $attempt -lt 60; $attempt++) {
        $state = (& docker inspect --format '{{.State.Status}}|{{.State.ExitCode}}' $containerId).Trim()
        if ($state -eq 'exited|0') { return }
        if ($state -like 'exited|*') { throw "S3 bucket initialization failed ($state). Check docker compose logs storage-init." }
        Start-Sleep -Seconds 2
    }
    throw 'S3 bucket initialization did not finish within two minutes.'
}

function Wait-ForHttp([string]$Url) {
    for ($attempt = 0; $attempt -lt 30; $attempt++) {
        try {
            $response = Invoke-WebRequest -UseBasicParsing -Uri $Url -TimeoutSec 5
            if ($response.StatusCode -eq 200) { return }
        }
        catch { }
        Start-Sleep -Seconds 2
    }
    throw "Service did not return HTTP 200 at $Url. Check docker compose ps -a and docker compose logs --tail 80 api web."
}

$environmentPath = [System.IO.Path]::GetFullPath($EnvironmentFile)
if (-not (Test-Path -LiteralPath $environmentPath -PathType Leaf)) {
    throw 'Missing .env. Copy .env.example to .env and configure local service passwords first.'
}

try {
    foreach ($line in Get-Content -LiteralPath $environmentPath) {
        $line = $line.Trim()
        if (-not $line -or $line.StartsWith('#')) { continue }
        if ($line -notmatch '^([A-Za-z_][A-Za-z0-9_]*)=(.*)$') { throw 'Invalid .env line; expected an unquoted KEY=VALUE pair.' }
        Set-ProcessSetting $Matches[1] $Matches[2]
    }
    $composeFiles = @(
        [System.IO.Path]::GetFullPath((Join-Path $PSScriptRoot '../compose.yaml'))
        [System.IO.Path]::GetFullPath((Join-Path $PSScriptRoot '../compose.demo.yaml'))
    )
    Set-ProcessSetting 'COMPOSE_FILE' ($composeFiles -join [System.IO.Path]::PathSeparator)
    if ([string]::IsNullOrWhiteSpace($env:DEV_CERT_PASSWORD)) { throw 'DEV_CERT_PASSWORD is missing from .env.' }

    Invoke-CheckedCommand 'docker' @('info')
    $httpsDirectory = $env:DEV_HTTPS_DIR
    if ([string]::IsNullOrWhiteSpace($httpsDirectory)) { $httpsDirectory = Join-Path $PSScriptRoot '../.local/https' }
    $httpsDirectory = [System.IO.Path]::GetFullPath($httpsDirectory)
    New-Item -ItemType Directory -Force -Path $httpsDirectory | Out-Null
    $pfxPath = Join-Path $httpsDirectory 'dev.pfx'
    $pemPath = Join-Path $httpsDirectory 'dev.crt'
    Invoke-CheckedCommand 'dotnet' @('dev-certs', 'https', '-ep', $pfxPath, '-p', $env:DEV_CERT_PASSWORD)
    Invoke-CheckedCommand 'dotnet' @('dev-certs', 'https', '-ep', $pemPath, '--format', 'PEM', '--no-password')
    Invoke-CheckedCommand 'dotnet' @('dev-certs', 'https', '--trust')
    $certificate = New-Object -TypeName System.Security.Cryptography.X509Certificates.X509Certificate2 -ArgumentList @($pfxPath, $env:DEV_CERT_PASSWORD)
    $certificate.Dispose()
    if (-not (Test-Path -LiteralPath $pemPath) -or -not (Test-Path -LiteralPath (Join-Path $httpsDirectory 'dev.key'))) {
        throw 'HTTPS certificate export is incomplete; expected dev.crt and dev.key beside dev.pfx.'
    }

    Invoke-CheckedCommand 'docker' @('compose', 'up', '-d', '--wait', 'postgres', 'mailpit')
    Invoke-CheckedCommand 'docker' @('compose', 'up', '-d', 'storage', 'storage-init')
    Wait-ForStorageInit

    Write-Output 'Applying PostgreSQL migrations...'
    & (Join-Path $PSScriptRoot 'run-api.ps1') -EnvironmentFile $environmentPath -Migrate
    if ($LASTEXITCODE -ne 0) { throw 'Database migration failed; seeding and app startup were stopped.' }

    Write-Output 'Seeding the local demo coordinator...'
    & (Join-Path $PSScriptRoot 'seed-demo-coordinator.ps1') -EnvironmentFile $environmentPath
    if ($LASTEXITCODE -ne 0) { throw 'Demo account seeding failed; app startup was stopped.' }

    Invoke-CheckedCommand 'docker' @('compose', 'up', '-d', '--build', 'api', 'web')
    Wait-ForHttp 'https://localhost:8443/health'
    Wait-ForHttp 'https://localhost:8443/ready'
    Wait-ForHttp 'https://localhost:8444/'

    $credentialPath = Join-Path $PSScriptRoot '../.local/demo-coordinator-credentials.txt'
    $passwordLine = Get-Content -LiteralPath $credentialPath | Where-Object { $_ -like 'Password: *' } | Select-Object -First 1
    if (-not $passwordLine) { throw "Seed succeeded but coordinator password was not found in $credentialPath." }
    Write-Output ''
    Write-Output 'Local fictional-data demo is running.'
    Write-Output 'Web: https://localhost:8444'
    Write-Output 'API health/readiness: https://localhost:8443/health and /ready'
    Write-Output 'Mailpit: http://localhost:8025'
    Write-Output 'Coordinator email: coordinator@example.test'
    Write-Output $passwordLine
    Write-Output "Credentials are also saved in $credentialPath"
}
catch {
    Write-Error $_
    throw 'Local demo setup stopped at the failed step. Existing Docker volumes were preserved.'
}
finally {
    foreach ($key in $script:original.Keys) {
        [Environment]::SetEnvironmentVariable($key, $script:original[$key], 'Process')
    }
}
