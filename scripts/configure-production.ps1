param(
    [string]$Administrator = 'hhadmin',
    [string]$HostName = 'hh-live.belgiumcentral.cloudapp.azure.com',
    [string]$IdentityFile = (Join-Path $PSScriptRoot '../.local/hh-operator-ed25519')
)
$ErrorActionPreference = 'Stop'

function New-ProductionSecret {
    $bytes = New-Object byte[] 32
    $generator = [Security.Cryptography.RandomNumberGenerator]::Create()
    try { $generator.GetBytes($bytes) } finally { $generator.Dispose() }
    return ([BitConverter]::ToString($bytes)).Replace('-', '').ToLowerInvariant()
}

$smtpUser = Read-Host 'Brevo SMTP login'
$sender = Read-Host 'Approved Brevo sender email'
$secureKey = Read-Host 'Brevo SMTP key' -AsSecureString
$smtpKey = [Net.NetworkCredential]::new('', $secureKey).Password
if ($smtpUser -notmatch '^[A-Za-z0-9._+@-]+$' -or
    $sender -notmatch '^[A-Za-z0-9._+@-]+$' -or $smtpKey -notmatch '^[A-Za-z0-9_-]+$') {
    throw 'Enter valid SMTP values using the characters shown by Brevo.'
}

$raw = & az vm run-command invoke -g hh-demo-rg -n hh-demo-vm --command-id RunShellScript `
    --scripts 'cat /etc/ssh/ssh_host_ed25519_key.pub' --only-show-errors -o json
if ($LASTEXITCODE -ne 0) { throw 'Unable to verify the VM host key through Azure.' }
$message = (($raw | ConvertFrom-Json).value.message -join "`n")
$match = [regex]::Match($message, 'ssh-ed25519 [A-Za-z0-9+/=]+')
if (-not $match.Success) { throw 'Azure did not return the VM host key.' }
$knownHosts = [IO.Path]::GetTempFileName()
try {
    [IO.File]::WriteAllText($knownHosts, "$HostName $($match.Value)`n")
    $configuration = @(
        "PUBLIC_HOST=$HostName"
        'API_IMAGE=ghcr.io/placeholder/api:initial'
        'WEB_IMAGE=ghcr.io/placeholder/web:initial'
        'MIGRATOR_IMAGE=ghcr.io/placeholder/migrate:initial'
        "POSTGRES_PASSWORD=$(New-ProductionSecret)"
        "S3_ACCESS_KEY=$(New-ProductionSecret)"
        "S3_SECRET_KEY=$(New-ProductionSecret)"
        'SMTP_HOST=smtp-relay.brevo.com'
        "SMTP_USER=$smtpUser"
        "SMTP_PASSWORD=$smtpKey"
        "SMTP_FROM_ADDRESS=$sender"
    ) -join "`n"
    $remoteCommand = "sudo -n sh -c 'set -C; umask 077; cat > /opt/helping-hands/shared/production.env && chown hhdeploy:hhdeploy /opt/helping-hands/shared/production.env'"
    $configuration | & ssh -i $IdentityFile -o IdentitiesOnly=yes -o BatchMode=yes -o StrictHostKeyChecking=yes `
        -o "UserKnownHostsFile=$knownHosts" "$Administrator@$HostName" $remoteCommand *> $null
    if ($LASTEXITCODE -ne 0) { throw 'Configuration upload failed. Check SSH access and whether the file already exists.' }
    Write-Output 'Production configuration installed with restricted permissions.'
} finally {
    Remove-Item -LiteralPath $knownHosts -ErrorAction SilentlyContinue
    $smtpKey = $null
    $configuration = $null
    $secureKey.Dispose()
}
