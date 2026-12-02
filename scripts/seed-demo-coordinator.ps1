param(
    [string]$EnvironmentFile = (Join-Path $PSScriptRoot "../.env")
)
$ErrorActionPreference = 'Stop'

function Set-ProcessSetting([string]$Name, [string]$Value) {
    if (-not $script:original.ContainsKey($Name)) {
        $script:original[$Name] = [Environment]::GetEnvironmentVariable($Name, 'Process')
    }
    [Environment]::SetEnvironmentVariable($Name, $Value, 'Process')
}

function New-DemoPassword {
    $alphabet = 'abcdefghijkmnopqrstuvwxyzABCDEFGHJKLMNPQRSTUVWXYZ23456789!@$%*-_'
    $generator = [System.Security.Cryptography.RandomNumberGenerator]::Create()
    try {
        $bytes = New-Object byte[] 28
        $generator.GetBytes($bytes)
        $characters = foreach ($byte in $bytes) { $alphabet[[int]($byte % $alphabet.Length)] }
        return "Aa1!-$(-join $characters)"
    }
    finally { $generator.Dispose() }
}

$environmentPath = [System.IO.Path]::GetFullPath($EnvironmentFile)
if (-not (Test-Path -LiteralPath $environmentPath -PathType Leaf)) {
    throw 'Missing .env file. Copy .env.example to .env and edit the local service credentials first.'
}

$original = @{}
try {
    foreach ($line in Get-Content -LiteralPath $environmentPath) {
        $line = $line.Trim()
        if (-not $line -or $line.StartsWith('#')) { continue }
        if ($line -notmatch '^([A-Za-z_][A-Za-z0-9_]*)=(.*)$') {
            throw 'Invalid .env line; expected an unquoted KEY=VALUE pair.'
        }
        Set-ProcessSetting $Matches[1] $Matches[2]
    }

    Set-ProcessSetting 'ASPNETCORE_ENVIRONMENT' 'Development'
    Set-ProcessSetting 'DemoSeed__CoordinatorEmail' 'coordinator@example.test'
    $coordinatorPassword = [Environment]::GetEnvironmentVariable('DemoSeed__CoordinatorPassword', 'Process')
    if ([string]::IsNullOrWhiteSpace($coordinatorPassword)) {
        $credentialFile = Join-Path $PSScriptRoot '../.local/demo-coordinator-credentials.txt'
        if (Test-Path -LiteralPath $credentialFile) {
            $savedPassword = Get-Content -LiteralPath $credentialFile | Where-Object { $_ -like 'Password: *' } | Select-Object -First 1
            if ($savedPassword) { $coordinatorPassword = $savedPassword.Substring('Password: '.Length) }
        }
        if ([string]::IsNullOrWhiteSpace($coordinatorPassword)) { $coordinatorPassword = New-DemoPassword }
        Set-ProcessSetting 'DemoSeed__CoordinatorPassword' $coordinatorPassword
    }

    if ([string]::IsNullOrWhiteSpace([Environment]::GetEnvironmentVariable('DemoSeed__AdminEmail', 'Process'))) {
        Set-ProcessSetting 'DemoSeed__AdminEmail' 'demo-admin@example.test'
    }
    if ([string]::IsNullOrWhiteSpace([Environment]::GetEnvironmentVariable('DemoSeed__AdminPassword', 'Process'))) {
        Set-ProcessSetting 'DemoSeed__AdminPassword' (New-DemoPassword)
    }
    $project = Join-Path $PSScriptRoot '../src/HelpingHands.Api/HelpingHands.Api.csproj'
    & dotnet run --project $project --no-launch-profile -- --seed-demo
    if ($LASTEXITCODE -ne 0) { throw "Demo account seeding failed with exit code $LASTEXITCODE." }

    $credentialDirectory = Join-Path $PSScriptRoot '../.local'
    New-Item -ItemType Directory -Force -Path $credentialDirectory | Out-Null
    $credentialFile = Join-Path $credentialDirectory 'demo-coordinator-credentials.txt'
    @('Development demo coordinator', 'Email: coordinator@example.test', "Password: $coordinatorPassword", '', 'Local fictional-data use only.') |
        Set-Content -LiteralPath $credentialFile -Encoding utf8
    Write-Output 'Seeded the Development demo coordinator.'
    Write-Output 'Email: coordinator@example.test'
    Write-Output "Credentials saved to $credentialFile"
}
finally {
    foreach ($key in $original.Keys) {
        [Environment]::SetEnvironmentVariable($key, $original[$key], 'Process')
    }
}
